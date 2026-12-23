extends Control
## The negotiation screen, opened from the focus pick screen (Space).
## The fight stays frozen behind it. All the words live in negotiate_data.gd.
##
## Flow: pick an opener to learn about the opponent -> clue -> three questions,
## each answered with A / S / D (any player's keys work) -> his reaction after
## each -> result. Enter or Space moves through the text.
##
## Emits finished("WIN" | "PARTIAL" | "FAIL") when the player dismisses the
## last line. main.gd decides what each result does.
## SFX (optional files): select, talk, special_clear, special_fail

const Pal = preload("res://scripts/palette.gd")
const Art = preload("res://scripts/ui_art.gd")
const Sfx = preload("res://scripts/sfx.gd")
const UiPanel = preload("res://scripts/ui_panel.gd")
const Data = preload("res://scripts/negotiate_data.gd")

signal finished(result: String)

enum Phase { OPENER, LINES, ASK }

const QUESTION_COUNT := 3
const CHARS_PER_SEC := 38.0
const CLARITY_PER_STAGE := 3   # clues get one step vaguer every this many fights

var sets: Array = [[KEY_A], [KEY_S], [KEY_D]]   # keys that pick answer 0, 1, 2
var phase: Phase = Phase.OPENER
var active := false
var grace := 0.0          # ignore presses right after something appears, so mashing can't skip it
var shown := 0.0
var _last_ticked := 0
var lines: Array = []     # [{"text": String, "dim": bool}] being typed out
var next_step := ""       # what happens when the lines are dismissed: "ask", "result" or "done"
var trait_data: Dictionary = {}
var fight := 1
var gender := "m"         # the opponent: "f" turns he/him into she/her in what is shown
var questions: Array = []
var q_index := 0
var right := 0
var result := ""


func start(key_sets: Array, fight_number: int, force_trait: String = "") -> void:
	sets = key_sets
	fight = fight_number

	# A random trait this fight (some can wait until later fights).
	var pool: Array = []
	for t in Data.TRAITS:
		var td: Dictionary = t
		if force_trait != "":
			if td["id"] == force_trait:
				pool.append(td)
		elif int(td["min_fight"]) <= fight:
			pool.append(td)
	if pool.is_empty():
		pool.append(Data.TRAITS[0])
	trait_data = pool[randi() % pool.size()]

	# Three random questions, with the answers in a random order.
	var qs: Array = []
	for cand in Data.QUESTIONS:
		var cd: Dictionary = cand
		if cd.has("only"):
			var only: Array = cd["only"]
			if not (str(trait_data["id"]) in only):
				continue   # a question for other kinds of opponents
		qs.append(cd)
	qs.shuffle()
	questions = []
	for i in mini(QUESTION_COUNT, qs.size()):
		var q: Dictionary = qs[i]
		var tones: Array = Data.TONES.duplicate()
		tones.shuffle()
		var answers: Array = []
		for tone in tones:
			answers.append({"tone": tone, "text": q["answers"][tone]})
		questions.append({"ask": q["ask"], "answers": answers})

	q_index = 0
	right = 0
	result = ""
	phase = Phase.OPENER
	active = true
	grace = 0.4
	visible = true
	queue_redraw()


func _stage() -> int:
	return mini(2, int(floor((fight - 1) / float(CLARITY_PER_STAGE))))


func _total_chars() -> int:
	var n := 0
	for ln in lines:
		var d: Dictionary = ln
		var t: String = d["text"]
		n += t.length()
	return n


func _show_lines(line: Dictionary, then: String) -> void:
	lines = []
	var action: String = line["action"]
	var say: String = line["say"]
	if action != "":
		lines.append({"text": Data.pron(action, gender), "dim": true})
	if say != "":
		lines.append({"text": "\"%s\"" % say, "dim": false})
	next_step = then
	phase = Phase.LINES
	shown = 0.0
	_last_ticked = 0
	grace = 0.25


func _choose(i: int) -> void:
	Sfx.play("select")
	if phase == Phase.OPENER:
		var opener: Dictionary = Data.OPENERS[i]
		var clarity := clampi(int(opener["base"]) + _stage(), 0, 2)
		var clue_set: Array = trait_data["clues"][i]
		var clue: Dictionary = clue_set[clarity]
		_show_lines(clue, "ask")
	elif phase == Phase.ASK:
		var q: Dictionary = questions[q_index]
		var answers: Array = q["answers"]
		var picked: Dictionary = answers[i]
		var tone: String = picked["tone"]
		var rank: Array = trait_data["rank"]
		var tier: int = rank.find(tone)   # 0 = best, 1 = near miss, 2 = cold
		if tier == 0:
			right += 1
		var tier_names: Array = ["best", "near", "cold"]
		var tier_name: String = tier_names[tier]
		var react: Dictionary = trait_data["react"]
		var options: Array = react[tier_name]
		var line: Dictionary = options[randi() % options.size()]
		q_index += 1
		_show_lines(line, "ask" if q_index < questions.size() else "result")


func _advance() -> void:
	match next_step:
		"ask":
			phase = Phase.ASK
			grace = 0.2
		"result":
			var key := "partial"
			if right == questions.size():
				result = "WIN"
				key = "win"
				Sfx.play("special_clear")
			elif right == 0:
				result = "FAIL"
				key = "fail"
				Sfx.play("special_fail")
			else:
				result = "PARTIAL"
			var final_line: Dictionary = trait_data[key]
			_show_lines(final_line, "done")
		"done":
			active = false
			visible = false
			finished.emit(result)


func _process(delta: float) -> void:
	if not visible:
		return
	grace = maxf(0.0, grace - delta)
	if phase == Phase.LINES:
		shown = minf(shown + CHARS_PER_SEC * delta, float(_total_chars()))
		var n := int(shown)
		if n >= _last_ticked + 2:
			_last_ticked = n
			Sfx.play("talk")
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible or not active:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var k: int = event.keycode
	if k == KEY_ESCAPE:
		return   # lets the pause menu open
	get_viewport().set_input_as_handled()   # nothing behind the talk reacts
	if grace > 0.0:
		return
	if phase == Phase.LINES:
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			if shown < float(_total_chars()):
				shown = float(_total_chars())   # first press: show the whole line
			else:
				_advance()
	else:
		for i in 3:
			if k in sets[i]:
				_choose(i)
				return


func _keys_text(i: int) -> String:
	var parts: Array = []
	for k in sets[i]:
		parts.append(OS.get_keycode_string(k))
	return "/".join(parts)


func _draw() -> void:
	var cx := size.x * 0.5
	var rect := Rect2(cx - 520.0, 375.0, 1040.0, 320.0)
	UiPanel.tilt(self, rect.get_center())
	UiPanel.panel(self, rect, Pal.RED)
	UiPanel.tag(self, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), "Negotiate", 32)
	var font := get_theme_default_font()
	var left := rect.position.x + 60.0
	var dim := Color(Pal.PAPER, 0.6)
	var dfont := Pal.dialogue(font)   # the dialogue-only font, if one is in assets/

	if phase == Phase.OPENER:
		draw_string(font, Vector2(left, rect.position.y + 66.0), "Ask the opponent:",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Pal.PAPER)
		for i in Data.OPENERS.size():
			var o: Dictionary = Data.OPENERS[i]
			_choice_row(font, rect, i, Data.pron(o["label"], gender), rect.position.y + 116.0 + i * 58.0)
		draw_string(dfont, Vector2(left, rect.end.y - 34.0), Data.pron("Learn about him first. This one is not scored.", gender),
				HORIZONTAL_ALIGNMENT_LEFT, -1, Pal.dsize(34), dim)
	elif phase == Phase.ASK:
		var q: Dictionary = questions[q_index]
		draw_string(dfont, Vector2(rect.end.x - 360.0, rect.position.y + 40.0),
				"Question %d of %d" % [q_index + 1, questions.size()],
				HORIZONTAL_ALIGNMENT_RIGHT, 300.0, Pal.dsize(34), dim)
		draw_multiline_string(dfont, Vector2(left, rect.position.y + 76.0), "\"%s\"" % q["ask"],
				HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 120.0, Pal.dsize(38), -1, Pal.PAPER)
		var answers: Array = q["answers"]
		for i in answers.size():
			var a: Dictionary = answers[i]
			_choice_row(font, rect, i, a["text"], rect.position.y + 140.0 + i * 62.0)
	else:
		var limit := int(shown)
		var y := rect.position.y + 76.0
		if not lines.is_empty():
			var first: Dictionary = lines[0]
			if not first["dim"]:
				y = rect.position.y + 120.0
		for ln in lines:
			var d: Dictionary = ln
			var t: String = d["text"]
			var part := t.substr(0, clampi(limit, 0, t.length()))
			limit -= t.length()
			var is_dim: bool = d["dim"]
			draw_multiline_string(dfont, Vector2(left, y), part, HORIZONTAL_ALIGNMENT_LEFT,
					rect.size.x - 120.0, Pal.dsize(30 if is_dim else 40), -1, dim if is_dim else Pal.PAPER)
			y += 100.0
		if shown >= float(_total_chars()) and fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.5:
			draw_string(dfont, Vector2(rect.end.x - 360.0, rect.end.y - 42.0), "Enter",
					HORIZONTAL_ALIGNMENT_RIGHT, 300.0, Pal.dsize(44), Pal.PAPER)


func _choice_row(font: Font, rect: Rect2, i: int, text: String, y: float) -> void:
	# A key chip on the left, the choice on the right.
	var chip := Rect2(rect.position.x + 60.0, y - 28.0, 170.0, 54.0)
	if not Art.box_shape(self, chip, Pal.RED, false):
		draw_rect(chip, Pal.RED, false, 4.0)
	var key_text := _keys_text(i)
	var key_fs := 30
	if key_text.length() > 4:
		key_fs = 22
	var kb := chip.get_center().y + (font.get_ascent(key_fs) - font.get_descent(key_fs)) * 0.5
	draw_string(font, Vector2(chip.position.x, kb), key_text, HORIZONTAL_ALIGNMENT_CENTER, chip.size.x, key_fs, Pal.PAPER)
	var fs := 30
	var tfont := Pal.dialogue(font)   # the choice itself is dialogue; the key chip is not
	var tfs := Pal.dsize(fs)
	var tb2 := y + (tfont.get_ascent(tfs) - tfont.get_descent(tfs)) * 0.5
	draw_string(tfont, Vector2(chip.end.x + 30.0, tb2), text, HORIZONTAL_ALIGNMENT_LEFT,
			rect.size.x - 330.0, tfs, Pal.PAPER)
