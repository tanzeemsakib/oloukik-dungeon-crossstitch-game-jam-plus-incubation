extends Control
## Start screen. Step 1: how many players (press 1, 2 or 3).
## Step 2 (2 or 3 players): each player in turn picks a role with their own keys.
##   - With 2 players the role nobody picked is SHARED: either player can play it.
##   - With 3 players the last player gets the one role left.
## Emits started(player_count, roles). roles[p] = ring index (0 Attack, 1 Defend,
## 2 Focus) chosen by player p. For 1 player roles is empty (solo plays all rings).

const Pal = preload("res://scripts/palette.gd")
const Sfx = preload("res://scripts/sfx.gd")
const UiPanel = preload("res://scripts/ui_panel.gd")
const Save = preload("res://scripts/save.gd")
const Ring = preload("res://scripts/ring_menu.gd")

signal started(player_count: int, roles: Array)
signal continued   # "Continue" was picked: main.gd loads the save
signal settings_requested   # "Settings" was picked: main.gd opens the settings screen

const ROLES := [
	{"name": "Archer", "ring": "Attack", "color": Pal.RED},
	{"name": "Paladin", "ring": "Defend", "color": Pal.GREEN},
	{"name": "Bard", "ring": "Focus", "color": Pal.BLUE},
]
const COUNT_KEYS := [[KEY_1, KEY_KP_1], [KEY_2, KEY_KP_2], [KEY_3, KEY_KP_3]]
const MENU_ITEMS := ["Tutorial", "1 player", "2 players", "3 players", "Settings"]
const PLAYER_ITEMS := ["1 player", "2 players", "3 players"]   # these start a NEW game
const TITLE_LINES := ["OLOUKIK", "DUNGEON"]   # the game name, one entry per line
const BOX_W := 260.0
const BOX_H := 170.0
const GAP := 40.0

var player_keys: Array = []   # player_keys[p][ring] = keycode, set by start()
var stage := 0                # -1 = title, 0 = player count, 1 = roles
var count := 1
var menu_index := 0           # highlighted row of the main menu
var items: Array = MENU_ITEMS.duplicate()   # MENU_ITEMS, with "Continue" on top when a save exists
var picking := 0              # which player is choosing a role
var chosen: Array = []        # chosen[p] = ring index
var open := false
var has_save := false
var grace := 0.0
var needle := -PI * 0.5   # angle of the red bar on the ring
var lit := 0.0            # 0 = title (ring dim), 1 = menu live; eased
var trans    # the screen wipe (wipe.gd), set by main.gd


func start(keys: Array, with_title: bool = false) -> void:
	player_keys = keys
	items = MENU_ITEMS.duplicate()
	items.push_front("Continue")   # always listed; greyed out and skipped when there is no save
	has_save = Save.exists()
	menu_index = 0 if has_save else 1
	stage = -1 if with_title else 0
	lit = 0.0 if with_title else 1.0
	needle = -PI * 0.5 if with_title else Ring.angle(menu_index, items.size())
	count = 1
	picking = 0
	chosen = []
	open = true
	grace = 0.3
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	grace = maxf(0.0, grace - delta)
	if stage == -1:
		needle = wrapf(needle + delta * 0.9, -PI, PI)   # the bar sweeps round the ring on the title
	elif stage == 0:
		lit = minf(1.0, lit + delta * 2.0)
		needle = Ring.ease_needle(needle, Ring.angle(menu_index, items.size()), delta)
	queue_redraw()


func _finish() -> void:
	open = false
	if trans:
		await trans.cover()
	visible = false
	started.emit(count, chosen.duplicate())   # main swaps to the fight while covered
	if trans:
		await trans.uncover()


func _go(mid: Callable) -> void:
	# Runs `mid` while the screen is covered by the wipe.
	if trans == null:
		mid.call()
		return
	await trans.cover()
	mid.call()
	await trans.uncover()


func _enter_menu() -> void:
	stage = 0
	grace = 0.25


func _enter_roles() -> void:
	stage = 1
	picking = 0
	chosen = []
	grace = 0.25


func _pick_menu(index: int) -> void:
	Sfx.play("select")
	var label: String = items[index]
	if label == "Settings":
		settings_requested.emit()
		return
	if label == "Continue":
		if not has_save:
			return
		open = false
		continued.emit()
		return
	if label == "Tutorial":
		count = 0           # 0 players = the tutorial
		_finish()
		return
	count = PLAYER_ITEMS.find(label) + 1
	if count == 1:
		_finish()
	else:
		_go(_enter_roles)


func _choose_role(ring: int) -> void:
	chosen.append(ring)
	Sfx.play("select")
	picking += 1
	grace = 0.2
	if count == 3 and chosen.size() == 2:
		# The last player gets the remaining role automatically.
		for r in 3:
			if not (r in chosen):
				chosen.append(r)
		_finish()
	elif picking >= count:
		_finish()


func _unhandled_input(event: InputEvent) -> void:
	if not open or grace > 0.0:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	get_viewport().set_input_as_handled()

	if stage == -1:
		Sfx.play("select")   # any key opens the ring
		_enter_menu()
		return

	if stage == 0:
		var k: int = event.keycode
		if k == KEY_ESCAPE:
			if not OS.has_feature("web"):
				get_tree().quit()   # for testing on desktop: Esc on the main menu quits (a browser tab just stays)
		elif k == KEY_UP or k == KEY_W or k == KEY_LEFT or k == KEY_A:
			menu_index = (menu_index + items.size() - 1) % items.size()
			if not has_save and items[menu_index] == "Continue":
				menu_index = items.size() - 1
			Sfx.play("move")
		elif k == KEY_DOWN or k == KEY_S or k == KEY_RIGHT or k == KEY_D:
			menu_index = (menu_index + 1) % items.size()
			if not has_save and items[menu_index] == "Continue":
				menu_index = 1
			Sfx.play("move")
		elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			_pick_menu(menu_index)
		else:
			for i in COUNT_KEYS.size():   # 1 / 2 / 3 jump straight to that player count
				if k in COUNT_KEYS[i]:
					menu_index = items.find(PLAYER_ITEMS[i])
					_pick_menu(menu_index)
		return

	# Stage 1: the current player picks a free role with their own key.
	for ring in 3:
		if event.keycode == player_keys[picking][ring] and not (ring in chosen):
			_choose_role(ring)
			return


func _draw() -> void:
	var cx := size.x * 0.5
	var red := Pal.RED

	if stage <= 0:
		# The ring menu (ring_menu.gd): the title in the middle, the options round the ring.
		Ring.draw_ring(self, needle, lit)
		Ring.draw_title(self, TITLE_LINES, 60, 298.0, 58.0, lerpf(1.0, 0.16, lit))
		if stage == -1:
			if fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.0:
				Ring.draw_small(self, Vector2(Ring.CENTER.x - 200.0, 462.0), "Press any key", 44, Pal.PAPER, HORIZONTAL_ALIGNMENT_CENTER, 400.0)
		for i in items.size():
			var off: bool = items[i] == "Continue" and not has_save
			Ring.draw_label(self, i, items.size(), items[i], stage == 0 and i == menu_index, off, lit)
		if stage == 0:
			Ring.draw_small(self, Vector2(70.0, 700.0), "Up / Down  or  Left / Right    Enter", 34, Color(Pal.PAPER, 0.55), HORIZONTAL_ALIGNMENT_LEFT, 600.0)
			if has_save and items[menu_index] in PLAYER_ITEMS:
				Ring.draw_small(self, Vector2(size.x - 70.0 - 700.0, 700.0), "Starting a new game erases your save", 38, Pal.RED, HORIZONTAL_ALIGNMENT_RIGHT, 700.0)
		return

	var pr1 := Rect2(cx - 480.0, 130.0, 960.0, 400.0)
	UiPanel.tilt(self, pr1.get_center())
	UiPanel.panel(self, pr1, red)
	UiPanel.tag(self, Vector2(pr1.position.x + 24.0, pr1.position.y - 34.0), "Player %d: pick a role" % (picking + 1), 34)
	var x1 := cx - (3.0 * BOX_W + 2.0 * GAP) * 0.5
	for ring in 3:
		var rect := Rect2(x1 + ring * (BOX_W + GAP), 180.0, BOX_W, BOX_H)
		var role: Dictionary = ROLES[ring]
		var col: Color = role["color"]
		var taken_by := chosen.find(ring)
		if taken_by >= 0:
			draw_rect(rect, Color(col, 0.25), true)
			draw_rect(rect, Color(col, 0.5), false, 3.0)
			_text(rect.get_center(), "Player %d" % (taken_by + 1), 34, Color(Pal.PAPER, 0.8), BOX_W)
			continue
		draw_rect(rect, col, false, 5.0)
		var key_text := OS.get_keycode_string(player_keys[picking][ring])
		_text(Vector2(rect.get_center().x, rect.position.y + 45.0), key_text, 56, Pal.PAPER, BOX_W)
		_text(Vector2(rect.get_center().x, rect.position.y + 105.0), role["name"], 34, col, BOX_W)
		_dtext(Vector2(rect.get_center().x, rect.position.y + 142.0), role["ring"], 34, Color(Pal.PAPER, 0.75), BOX_W)

	if count == 2:
		_dtext(Vector2(cx, 440.0), "The role left over is shared: either player can play it", 40, Color(Pal.PAPER, 0.8), 900.0)
	elif count == 3:
		_dtext(Vector2(cx, 440.0), "The last player gets the role left", 40, Color(Pal.PAPER, 0.8), 900.0)


func _outlined(center: Vector2, text: String, fs: int, col: Color, width: float) -> void:
	var font := get_theme_default_font()
	var baseline := center.y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
	var origin := Vector2(center.x - width * 0.5, baseline)
	draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_CENTER, width, fs, 12, Pal.INK)
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_CENTER, width, fs, col)


func _dtext(center: Vector2, text: String, fs: int, col: Color, width: float) -> void:
	# Small instructions in the dialogue font (easier to read than the collage lettering).
	var font := Pal.dialogue(get_theme_default_font())
	var px := Pal.dsize(fs)
	var baseline := center.y + (font.get_ascent(px) - font.get_descent(px)) * 0.5
	draw_string(font, Vector2(center.x - width * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, width, px, col)


func _text(center: Vector2, text: String, fs: int, col: Color, width: float, gap: int = 0) -> void:
	var font := get_theme_default_font()
	if gap > 0:
		font = Pal.spaced(font, gap)
	var baseline := center.y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
	draw_string(font, Vector2(center.x - width * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, width, fs, col)
