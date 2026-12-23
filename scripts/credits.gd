extends Control
## The credits screen, shown once after the ending. Enter, Space or Esc closes it.
## Edit the names and roles in CREDITS below.

const Pal = preload("res://scripts/palette.gd")
const Sfx = preload("res://scripts/sfx.gd")
const UiPanel = preload("res://scripts/ui_panel.gd")

signal finished

const TITLE := "Oloukik Dungeon"
const STUDIO := "A game by CrossStitch"
const CREDITS := [
	{"name": "Tanzeem Ahmed", "role": "Game Director"},
	{"name": "Fatima Mahzabin", "role": "Art Director"},
]
const THANKS := "Thank you for playing"

var grace := 0.0
var _t := 0.0


func show_credits() -> void:
	grace = 0.6
	_t = 0.0
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	grace = maxf(0.0, grace - delta)
	_t += delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if grace > 0.0:
			return
		var k: int = event.keycode
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_ESCAPE:
			Sfx.play("select")
			visible = false
			finished.emit()


func _draw() -> void:
	var font := get_theme_default_font()
	var cx := size.x * 0.5
	var rect := Rect2(cx - 460.0, 110.0, 920.0, 470.0)
	UiPanel.tilt(self, rect.get_center())
	UiPanel.panel(self, rect, Pal.RED)
	UiPanel.tag(self, Vector2(rect.position.x + 24.0, rect.position.y - 34.0), "Credits", 32)

	_centered(font, Vector2(cx + 5.0, 205.0 + 5.0), TITLE, 84, Pal.RED)
	_centered(font, Vector2(cx, 205.0), TITLE, 84, Pal.PAPER)
	_dcentered(font, Vector2(cx, 275.0), STUDIO, 48, Color(Pal.PAPER, 0.7))

	var y := 365.0
	for c in CREDITS:
		var d: Dictionary = c
		_centered(font, Vector2(cx, y), str(d["name"]), 52, Pal.PAPER)
		_dcentered(font, Vector2(cx, y + 42.0), str(d["role"]), 42, Color(Pal.PAPER, 0.7))
		y += 108.0

	_dcentered(font, Vector2(cx, rect.end.y - 70.0), THANKS, 46, Pal.PAPER)
	if fmod(_t, 2.0) < 1.5:
		_dcentered(font, Vector2(cx, rect.end.y - 28.0), "Back to the menu  [Enter]", 40, Color(Pal.PAPER, 0.8))


func _dcentered(font: Font, center: Vector2, text: String, fs: int, col: Color) -> void:
	# Small text in the dialogue font.
	var f := Pal.dialogue(font)
	var px := Pal.dsize(fs)
	var baseline := center.y + (f.get_ascent(px) - f.get_descent(px)) * 0.5
	draw_string(f, Vector2(center.x - 450.0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, 900.0, px, col)


func _centered(font: Font, center: Vector2, text: String, fs: int, col: Color) -> void:
	var baseline := center.y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
	draw_string(font, Vector2(center.x - 450.0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, 900.0, fs, col)
