extends Control
## The hub: the room between runs. Up to three bosses you have met stand here,
## and a button starts the next run. Talk to a boss to raise your bond with them
## (once per boss per visit). A complete bond unlocks a permanent perk.
##
## main.gd builds the boss pictures and hands them over with start(). This script
## only moves the cursor, plays the talks and draws the panel.
##
## The bosses are drawn big and huddled together; the panel draws over their feet.
## Keys: A / D (or Left / Right) move, Enter or Space select.
## Emits changed() when a talk ends (main.gd autosaves) and start_run() at the button.
## SFX (optional files): select, talk, special_clear

const Pal = preload("res://scripts/palette.gd")
const Art = preload("res://scripts/ui_art.gd")
const Sfx = preload("res://scripts/sfx.gd")
const UiPanel = preload("res://scripts/ui_panel.gd")
const Data = preload("res://scripts/hub_data.gd")
const Goals = preload("res://scripts/bond_goals.gd")
const Ring = preload("res://scripts/ring_menu.gd")
const Save = preload("res://scripts/save.gd")

signal changed
signal start_run

enum Mode { WALK, TALK, RESULT, BONDS }

const CHARS_PER_SEC := 38.0
const BOND_ROWS := 7                # bosses visible at once in the bonds list
const PORTRAIT_SIZE := Vector2(250.0, 300.0)   # the picture inside the ring
const RING_CENTER := Vector2(360.0, 370.0)     # the bonds screen's ring (ring_menu.gd), left of the card
const RING_RADIUS := 140.0
const RING_LABEL_R := 195.0
const RING_START := -PI * 0.25                  # the four names sit on the diagonals

var entries: Array = []     # [{"art": int, "rect": Control, ...}], left to right
var index := 0              # 0 .. entries.size() - 1 = a boss, entries.size() = the button
var mode: Mode = Mode.WALK
var open := false
var grace := 0.0
var scene_lines: Array = []   # the whole scene being played: [{"action", "say"}]
var line_i := 0
var lines: Array = []         # the current line split into typed rows: [{"text", "dim"}]
var shown := 0.0
var _last_ticked := 0
var talk_art := 0
var talk_gain := false      # this talk raised the bond
var talk_perk := false      # ...and finished it
var layer = null            # the UiLayer drawn on top of the boss pictures
var all_arts: Array = []    # the four hub characters (set by main.gd), for the bonds screen
var portrait_factory: Callable   # (art: int, size: Vector2) -> Control, set by main.gd
var portraits := {}         # art -> portrait picture, built the first time it is shown
var bond_index := 0         # the boss selected on the bonds screen
var bond_scroll := 0
var bond_needle := RING_START   # angle of the red bar on the bonds ring
var wants_esc := false      # true on the bonds screen and in a talk: Esc goes back instead of pausing
var trans                   # the screen wipe (wipe.gd), set by main.gd
var busy := false           # true during a wipe: keys are ignored

# The single boss shown while you talk: where he stands (the middle slot of the hub).
const SOLO_CX := 640.0
const SOLO_TOP := 20.0
const SOLO_SIZE := Vector2(740.0, 680.0)


class UiLayer extends Control:
	# Sits above the boss pictures, so the panel overlaps them like a dialogue box.
	var hub
	func _draw() -> void:
		hub.draw_ui(self)


static func layout(n: int) -> Array:
	# Where the bosses stand, left to right: big and huddled together, overlapping.
	# Each slot: {"cx": centre x, "top": y of the top edge, "size": picture box}.
	var out: Array = []
	if n == 1:
		out.append({"cx": 640.0, "top": 10.0, "size": Vector2(840.0, 710.0)})
	elif n == 2:
		out.append({"cx": 400.0, "top": 40.0, "size": Vector2(720.0, 680.0)})
		out.append({"cx": 880.0, "top": 20.0, "size": Vector2(720.0, 700.0)})
	elif n == 3:
		out.append({"cx": 230.0, "top": 40.0, "size": Vector2(640.0, 640.0)})
		out.append({"cx": 640.0, "top": 20.0, "size": Vector2(740.0, 680.0)})   # the middle one stands in front
		out.append({"cx": 1050.0, "top": 40.0, "size": Vector2(640.0, 640.0)})
	elif n == 4:
		out.append({"cx": 175.0, "top": 70.0, "size": Vector2(560.0, 620.0)})
		out.append({"cx": 475.0, "top": 25.0, "size": Vector2(620.0, 665.0)})   # the middle two stand in front
		out.append({"cx": 805.0, "top": 25.0, "size": Vector2(620.0, 665.0)})
		out.append({"cx": 1105.0, "top": 70.0, "size": Vector2(560.0, 620.0)})
	else:
		for i in n:
			var f := float(i) / float(maxi(1, n - 1))
			out.append({"cx": lerpf(260.0, 1020.0, f), "top": 60.0, "size": Vector2(560.0, 640.0)})
	return out


func start(boss_entries: Array) -> void:
	entries = boss_entries
	var slots: Array = layout(entries.size())
	for i in entries.size():
		var d: Dictionary = entries[i]
		var r: Control = d["rect"]
		var slot: Dictionary = slots[i]
		var sz: Vector2 = slot["size"]
		r.position = Vector2(float(slot["cx"]) - sz.x * 0.5, float(slot["top"]))
		d["base"] = r.position
		d["lift"] = 0.0
		add_child(r)
	if entries.size() == 3:
		var mid: Dictionary = entries[1]
		var mid_rect: Control = mid["rect"]
		move_child(mid_rect, -1)   # the middle one is drawn in front of the other two
	elif entries.size() == 4:
		for m in [1, 2]:
			var md: Dictionary = entries[m]
			var mr: Control = md["rect"]
			move_child(mr, -1)   # the middle two are drawn in front of the outer two
	if layer == null:
		layer = UiLayer.new()
		layer.hub = self
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(layer)
	layer.size = size
	move_child(layer, -1)
	index = 0
	mode = Mode.WALK
	wants_esc = false
	open = true
	grace = 0.4
	visible = true
	_refresh_dim()


func _refresh_dim() -> void:
	# The boss under the cursor is bright, the others are dimmed.
	for i in entries.size():
		var d: Dictionary = entries[i]
		var r: Control = d["rect"]
		r.modulate = Color.WHITE if i == index else Color(0.7, 0.7, 0.76)


func _total_chars() -> int:
	var n := 0
	for ln in lines:
		var d: Dictionary = ln
		var t: String = d["text"]
		n += t.length()
	return n


func _show_line() -> void:
	var line: Dictionary = scene_lines[line_i]
	lines = []
	var action: String = line["action"]
	var say: String = line["say"]
	if action != "":
		lines.append({"text": action, "dim": true})
	if say != "":
		lines.append({"text": "\"%s\"" % say, "dim": false})
	shown = 0.0
	_last_ticked = 0
	grace = 0.2


func _begin_talk(art: int) -> void:
	# Works out what this talk is. The bond only grows once the whole scene was seen
	# (see _apply_gain), so leaving early with Esc loses nothing.
	talk_art = art
	var rank := Save.bond(art)
	talk_gain = rank < Data.MAX_RANK and Goals.is_ready(art)   # the scene is earned by meeting the bond goal
	talk_perk = talk_gain and rank + 1 >= Data.MAX_RANK
	if talk_gain:
		scene_lines = Data.scene(art, rank)
	elif rank < Data.MAX_RANK:
		scene_lines = Data.waiting(art)
	else:
		scene_lines = Data.idle(art)
	line_i = 0
	mode = Mode.TALK
	_show_line()


func _apply_gain() -> void:
	var rank := Save.bond(talk_art)
	Save.set_bond(talk_art, rank + 1)
	Goals.scene_seen(talk_art)   # the next goal is revealed
	if talk_perk:
		var perks: Array = Save.data["perks"]
		if not (talk_art in perks):
			perks.append(talk_art)


func _enter_scene(i: int) -> void:
	# The boss you picked, alone in the middle of the hub. The wipe covers the change.
	busy = true
	wants_esc = true   # Esc backs out of the talk instead of opening the pause menu
	if trans:
		await trans.cover()
	for j in entries.size():
		var d: Dictionary = entries[j]
		var r: Control = d["rect"]
		if j == i:
			d["home"] = d["base"]
			var s := minf(SOLO_SIZE.x / r.size.x, SOLO_SIZE.y / r.size.y)
			r.pivot_offset = r.size * 0.5
			r.scale = Vector2(s, s)
			var base := Vector2(SOLO_CX - r.size.x * 0.5, SOLO_TOP + SOLO_SIZE.y * 0.5 - r.size.y * 0.5)
			d["base"] = base
			r.position = base
			r.modulate = Color.WHITE
		else:
			r.visible = false
	var chosen: Dictionary = entries[i]
	_begin_talk(int(chosen["art"]))
	if trans:
		await trans.uncover()
	busy = false


func _leave_scene(gained: bool) -> void:
	# Back to the three bosses. `gained` = the talk finished (the hub autosaves).
	busy = true
	if trans:
		await trans.cover()
	for j in entries.size():
		var d: Dictionary = entries[j]
		var r: Control = d["rect"]
		r.visible = true
		if d.has("home"):
			d["base"] = d["home"]
			d.erase("home")
			r.scale = Vector2.ONE
	mode = Mode.WALK
	wants_esc = false
	_refresh_dim()
	if trans:
		await trans.uncover()
	busy = false
	if gained:
		changed.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	grace = maxf(0.0, grace - delta)
	if mode == Mode.TALK:
		shown = minf(shown + CHARS_PER_SEC * delta, float(_total_chars()))
		var n := int(shown)
		if n >= _last_ticked + 2:
			_last_ticked = n
			Sfx.play("talk")
	if mode == Mode.BONDS:
		bond_needle = Ring.ease_needle(bond_needle, Ring.angle(bond_index, maxi(1, all_arts.size()), RING_START), delta)
		queue_redraw()
		if layer != null:
			layer.queue_redraw()
		return
	# They idle: a slow bob, and the one you are on steps forward a little.
	var t := Time.get_ticks_msec() / 1000.0
	for i in entries.size():
		var d: Dictionary = entries[i]
		var r: Control = d["rect"]
		var target := 1.0 if i == index else 0.0
		var lift := lerpf(float(d["lift"]), target, minf(1.0, delta * 10.0))
		d["lift"] = lift
		var base: Vector2 = d["base"]
		r.position = base + Vector2(0.0, sin(t * 1.7 + i * 2.1) * 4.0 - lift * 18.0)
	if layer != null:
		layer.queue_redraw()


func _bond_total() -> int:
	var done := 0
	for a in all_arts:
		if Save.bond(int(a)) >= Data.MAX_RANK:
			done += 1
	return done


func _set_npcs_visible(on: bool) -> void:
	for e in entries:
		var d: Dictionary = e
		var r: Control = d["rect"]
		r.visible = on


func _open_bonds() -> void:
	mode = Mode.BONDS
	wants_esc = true
	bond_index = 0
	bond_scroll = 0
	bond_needle = RING_START
	grace = 0.2
	_set_npcs_visible(false)
	_show_portrait()
	queue_redraw()


func _close_bonds() -> void:
	mode = Mode.WALK
	wants_esc = false
	grace = 0.2
	for k in portraits:
		var p: Control = portraits[k]
		p.visible = false
	_set_npcs_visible(true)
	queue_redraw()


func _show_portrait() -> void:
	# The big picture of the selected boss, built the first time it is needed.
	for k in portraits:
		var p: Control = portraits[k]
		p.visible = false
	if all_arts.is_empty():
		return
	var art := int(all_arts[bond_index])
	if not portraits.has(art):
		var made: Control = portrait_factory.call(art, PORTRAIT_SIZE)
		made.position = RING_CENTER - PORTRAIT_SIZE * 0.5   # in the middle of the ring
		add_child(made)
		if layer != null:
			move_child(layer, -1)   # the text stays on top of the pictures
		portraits[art] = made
	var pr: Control = portraits[art]
	pr.visible = true
	pr.modulate = Color.WHITE


func _move_bond(step: int) -> void:
	if all_arts.is_empty():
		return
	bond_index = (bond_index + step + all_arts.size()) % all_arts.size()
	if bond_index < bond_scroll:
		bond_scroll = bond_index
	elif bond_index >= bond_scroll + BOND_ROWS:
		bond_scroll = bond_index - BOND_ROWS + 1
	Sfx.play("move")
	_show_portrait()


func _unhandled_input(event: InputEvent) -> void:
	if not open or not visible or grace > 0.0:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var k: int = event.keycode
	if busy:
		if wants_esc or k != KEY_ESCAPE:
			get_viewport().set_input_as_handled()   # a wipe is running
		return
	if k == KEY_ESCAPE:
		if mode == Mode.BONDS:
			get_viewport().set_input_as_handled()
			Sfx.play("select")
			_close_bonds()
		elif mode == Mode.TALK:
			get_viewport().set_input_as_handled()
			_leave_scene(false)   # leaving early: nothing is lost, the scene can be seen later
		elif mode == Mode.RESULT:
			get_viewport().set_input_as_handled()
			_leave_scene(true)
		return   # elsewhere, main.gd's pause menu handles it
	get_viewport().set_input_as_handled()
	var confirm := k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE

	if mode == Mode.WALK:
		var count := entries.size() + 2   # the bosses, then the Start a run and Bonds buttons
		if k == KEY_LEFT or k == KEY_A:
			index = (index + count - 1) % count
			Sfx.play("move")
			_refresh_dim()
		elif k == KEY_RIGHT or k == KEY_D:
			index = (index + 1) % count
			Sfx.play("move")
			_refresh_dim()
		elif confirm:
			Sfx.play("select")
			if index == entries.size():
				open = false
				start_run.emit()
			elif index == entries.size() + 1:
				_open_bonds()
			else:
				_enter_scene(index)
	elif mode == Mode.BONDS:
		if k == KEY_UP or k == KEY_W or k == KEY_LEFT or k == KEY_A:
			_move_bond(-1)
		elif k == KEY_DOWN or k == KEY_S or k == KEY_RIGHT or k == KEY_D:
			_move_bond(1)
		elif confirm or k == KEY_BACKSPACE:
			Sfx.play("select")
			_close_bonds()
	elif mode == Mode.TALK:
		if confirm:
			if shown < float(_total_chars()):
				shown = float(_total_chars())   # first press: show the whole line
			else:
				line_i += 1
				if line_i < scene_lines.size():
					_show_line()
				elif talk_gain:
					_apply_gain()
					Sfx.play("perk_unlock" if talk_perk else "bond_up")
					mode = Mode.RESULT
					grace = 0.25
				else:
					_leave_scene(false)
	else:
		if confirm:
			_leave_scene(true)


func _draw() -> void:
	# The bonds screen's backdrop (drawn under the boss pictures): the dark disc of the ring.
	if mode != Mode.BONDS:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Pal.DEEP, true)
	Ring.draw_disc(self, RING_CENTER, RING_RADIUS)   # the picture of the selected character sits on this


func _draw_bonds(c: Control, font: Font) -> void:
	var dim := Color(Pal.PAPER, 0.6)
	UiPanel.tag(c, Vector2(48.0, 52.0), "Bonds", 40)
	if all_arts.is_empty():
		c.draw_string(font, Vector2(60.0, 220.0), "No bosses yet", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Pal.PAPER)
		return

	# The four names round the ring: the selected one is red, with the red bar and white needle on the ring.
	Ring.draw_ring(c, bond_needle, 1.0, RING_CENTER, RING_RADIUS, false)
	for i in all_arts.size():
		var a: int = int(all_arts[i])
		var label := Data.boss_name(a)
		if Goals.is_ready(a):
			label += " !"
		Ring.draw_label(c, i, all_arts.size(), label, i == bond_index, false, 1.0, {
			"center": RING_CENTER, "label_r": RING_LABEL_R, "fs": 34, "start": RING_START,
			"value": "%d/%d" % [Save.bond(a), Data.MAX_RANK]})
	c.draw_string(Pal.dialogue(font), Vector2(70.0, 700.0), "Up / Down  choose     Enter  back", HORIZONTAL_ALIGNMENT_LEFT, -1, Pal.dsize(34), dim)

	# The card on the right, like a Persona confidant card.
	var art: int = int(all_arts[bond_index])
	var r2 := Save.bond(art)
	var card := Rect2(700.0, 40.0, 540.0, 590.0)
	UiPanel.tilt(c, card.get_center())
	UiPanel.panel(c, card, Pal.RED)
	var title := Data.boss_name(art)
	c.draw_string(font, Vector2(card.position.x + 40.0, card.position.y + 78.0), title, HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 80.0, 46, Pal.PAPER)
	c.draw_string(Pal.dialogue(font), Vector2(card.position.x + 40.0, card.position.y + 112.0), "Bond", HORIZONTAL_ALIGNMENT_LEFT, -1, Pal.dsize(38), dim)
	for i in Data.MAX_RANK:
		_star(c, Vector2(card.position.x + 60.0 + i * 50.0, card.position.y + 152.0), 20.0, i < r2)
	var rank_text := "Max" if r2 >= Data.MAX_RANK else "Rank %d" % r2
	c.draw_string(Pal.dialogue(font), Vector2(card.end.x - 210.0, card.position.y + 164.0), rank_text, HORIZONTAL_ALIGNMENT_RIGHT, 170.0, Pal.dsize(52), Pal.RED)
	var dfont := Pal.dialogue(font)
	c.draw_multiline_string(dfont, Vector2(card.position.x + 40.0, card.position.y + 222.0), Data.blurb(art, r2),
			HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 80.0, Pal.dsize(30), -1, Pal.PAPER)
	# What to do next to earn the next scene (hidden once the bond is complete).
	var goal: Dictionary = Goals.current(art)
	if not goal.is_empty():
		var gy := card.position.y + 340.0
		var met := Goals.is_ready(art)
		c.draw_string(Pal.dialogue(font), Vector2(card.position.x + 40.0, gy), "Next goal", HORIZONTAL_ALIGNMENT_LEFT, -1, Pal.dsize(38), dim)
		var goal_text := "Done. Go and talk to them." if met else str(goal["text"])
		c.draw_multiline_string(dfont, Vector2(card.position.x + 40.0, gy + 38.0), goal_text,
				HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 80.0, Pal.dsize(32), 2, Pal.RED if met else Pal.PAPER)
		c.draw_string(Pal.dialogue(font), Vector2(card.position.x + 40.0, gy + 112.0), Goals.progress_text(art), HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 80.0, Pal.dsize(40), Pal.RED if met else dim)
	var py := card.position.y + 500.0
	if r2 >= Data.MAX_RANK:
		var pk: Dictionary = Data.perk(art)
		c.draw_string(Pal.dialogue(font), Vector2(card.position.x + 40.0, py - 90.0), "Perk: %s" % pk["name"], HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 80.0, Pal.dsize(44), Pal.RED)
		c.draw_string(Pal.dialogue(font), Vector2(card.position.x + 40.0, py - 56.0), str(pk["desc"]), HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 80.0, Pal.dsize(34), dim)
	else:
		c.draw_string(Pal.dialogue(font), Vector2(card.position.x + 40.0, py + 40.0), "Perk: ???", HORIZONTAL_ALIGNMENT_LEFT, -1, Pal.dsize(44), dim)


func _star(c: Control, center: Vector2, r: float, filled: bool, col: Color = Pal.RED) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var ang := -PI * 0.5 + i * PI / 5.0
		var rad := r if i % 2 == 0 else r * 0.45
		pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
	if Art.star(c, center, r, col if filled else Color(Pal.PAPER, 0.25)):
		return
	if filled:
		c.draw_colored_polygon(pts, col)
	else:
		var loop := PackedVector2Array(pts)
		loop.append(pts[0])
		c.draw_polyline(loop, Color(Pal.PAPER, 0.5), 2.0)


func draw_ui(c: Control) -> void:
	var font := c.get_theme_default_font()
	if mode == Mode.BONDS:
		_draw_bonds(c, font)
		return
	var cx := size.x * 0.5
	var dim := Color(Pal.PAPER, 0.6)
	var n := entries.size()
	var start_selected := index == n and mode == Mode.WALK
	var bonds_selected := index == n + 1 and mode == Mode.WALK

	# The panel at the bottom, over the bosses' feet like a dialogue box.
	var rect := Rect2(cx - 520.0, 450.0, 1040.0, 240.0)
	UiPanel.tilt(c, rect.get_center())
	UiPanel.panel(c, rect, Pal.RED)   # same red as Oloukik's panel
	var left := rect.position.x + 60.0

	if mode == Mode.WALK:
		if start_selected:
			UiPanel.tag(c, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), "Ready?", 32)
			c.draw_string(font, Vector2(left, rect.position.y + 95.0), "Start a run", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 54, Pal.PAPER)
			var run_no := int(Save.data["runs"]) + 1
			c.draw_string(Pal.dialogue(font), Vector2(left, rect.position.y + 150.0), "Run %d" % run_no, HORIZONTAL_ALIGNMENT_LEFT, -1, Pal.dsize(48), dim)
		elif bonds_selected:
			UiPanel.tag(c, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), "Your bonds", 32)
			c.draw_string(font, Vector2(left, rect.position.y + 95.0), "Bonds", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 54, Pal.PAPER)
			c.draw_string(Pal.dialogue(font), Vector2(left, rect.position.y + 150.0), "%d of %d complete" % [_bond_total(), all_arts.size()],
					HORIZONTAL_ALIGNMENT_LEFT, 300.0, Pal.dsize(44), dim)
		else:
			var d: Dictionary = entries[index]
			var art: int = int(d["art"])
			UiPanel.tag(c, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), "Between runs", 32)
			c.draw_string(font, Vector2(left, rect.position.y + 95.0), Data.boss_name(art), HORIZONTAL_ALIGNMENT_LEFT, 280.0, 54, Pal.PAPER)
			var status := "Talk"
			var status_col := dim
			if Save.bond(art) >= Data.MAX_RANK:
				status = "Bond complete"
			elif Goals.is_ready(art):
				status = "Scene waiting"
				status_col = Pal.RED
			c.draw_string(Pal.dialogue(font), Vector2(left, rect.position.y + 150.0), status, HORIZONTAL_ALIGNMENT_LEFT, 280.0, Pal.dsize(48), status_col)
		for e in entries:   # a star over anyone with a scene waiting
			var ed: Dictionary = e
			var er: Control = ed["rect"]
			if er.visible and Goals.is_ready(int(ed["art"])):
				_star(c, er.position + Vector2(er.size.x * 0.5, 40.0 + sin(Time.get_ticks_msec() / 300.0) * 4.0), 26.0, true, Pal.PAPER)
		_run_button(c, font, Rect2(rect.end.x - 680.0, rect.position.y + 55.0, 300.0, 84.0), start_selected, "Start a run")
		_run_button(c, font, Rect2(rect.end.x - 360.0, rect.position.y + 55.0, 300.0, 84.0), bonds_selected, "Bonds")
		c.draw_string(Pal.dialogue(font), Vector2(rect.end.x - 560.0, rect.end.y - 42.0), "A / D move    Enter select",
				HORIZONTAL_ALIGNMENT_RIGHT, 500.0, Pal.dsize(34), dim)
	elif mode == Mode.TALK:
		UiPanel.tag(c, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), Data.boss_name(talk_art), 32)
		var dfont := Pal.dialogue(font)   # the dialogue-only font, if one is in assets/
		var limit := int(shown)
		var y := rect.position.y + 66.0
		if not lines.is_empty():
			var first: Dictionary = lines[0]
			if not first["dim"]:
				y = rect.position.y + 100.0
		for ln in lines:
			var d2: Dictionary = ln
			var t: String = d2["text"]
			var part := t.substr(0, clampi(limit, 0, t.length()))
			limit -= t.length()
			var is_dim: bool = d2["dim"]
			c.draw_multiline_string(dfont, Vector2(left, y), part, HORIZONTAL_ALIGNMENT_LEFT,
					rect.size.x - 120.0, Pal.dsize(28 if is_dim else 38), -1, dim if is_dim else Pal.PAPER)
			y += 80.0
		if shown >= float(_total_chars()) and fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.5:
			c.draw_string(Pal.dialogue(font), Vector2(rect.end.x - 360.0, rect.end.y - 42.0), "Enter",
					HORIZONTAL_ALIGNMENT_RIGHT, 300.0, Pal.dsize(44), Pal.PAPER)
	else:
		UiPanel.tag(c, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), Data.boss_name(talk_art), 32)
		c.draw_string(font, Vector2(left, rect.position.y + 90.0), "Bond grew", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Pal.PAPER)
		_pips(c, Vector2(left, rect.position.y + 112.0), Save.bond(talk_art))
		if talk_perk:
			var pk2: Dictionary = Data.perk(talk_art)
			c.draw_string(Pal.dialogue(font), Vector2(left, rect.position.y + 180.0), "Perk unlocked: %s" % pk2["name"],
					HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 120.0, Pal.dsize(48), Pal.RED)
			c.draw_string(Pal.dialogue(font), Vector2(left, rect.position.y + 214.0), str(pk2["desc"]),
					HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 120.0, Pal.dsize(38), dim)
		if fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.5:
			c.draw_string(Pal.dialogue(font), Vector2(rect.end.x - 360.0, rect.end.y - 42.0), "Enter",
					HORIZONTAL_ALIGNMENT_RIGHT, 300.0, Pal.dsize(44), Pal.PAPER)


func _run_button(c: Control, font: Font, r: Rect2, selected: bool, label: String) -> void:
	# A slanted bar like the main menu's. Swap it for the door picture later.
	var pts := PackedVector2Array([
		Vector2(r.position.x, r.position.y + 6.0), Vector2(r.end.x, r.position.y),
		Vector2(r.end.x - 14.0, r.end.y), Vector2(r.position.x - 8.0, r.end.y - 6.0)])
	var ink := Pal.PAPER
	if selected:
		ink = Pal.INK
	if Art.slant_button(c, r, Pal.PAPER, selected):
		pass
	elif selected:
		c.draw_colored_polygon(pts, Pal.PAPER)
	else:
		var loop := PackedVector2Array(pts)
		loop.append(pts[0])
		c.draw_polyline(loop, Pal.PAPER, 4.0)
	var fs := 40
	var base := r.get_center().y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
	c.draw_string(font, Vector2(r.position.x, base), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, ink)


func _pips(c: Control, at: Vector2, rank: int) -> void:
	# One small box per rank, filled for the ranks you have reached.
	for i in Data.MAX_RANK:
		var r := Rect2(at.x + i * 40.0, at.y, 30.0, 18.0)
		var col := Pal.RED if i < rank else Color(Pal.PAPER, 0.5)
		if not Art.pip(c, r.position, col):
			if i < rank:
				c.draw_rect(r, Pal.RED, true)
			else:
				c.draw_rect(r, Color(Pal.PAPER, 0.5), false, 2.0)
		elif i < rank:
			c.draw_rect(r.grow(-4.0), Pal.RED, true)
