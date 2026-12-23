extends Control
## The settings screen: music volume, sound volume, reduce shake and flashes.
## Opened from the main menu and from the pause menu. Arrows / W A S D move the red bar,
## Enter sets the value (volumes step up by 2 and wrap round; Screen shake flips), Enter on "Back" or Esc closes it.
## Changes save as you make them.

const Pal = preload("res://scripts/palette.gd")
const Sfx = preload("res://scripts/sfx.gd")
const Ring = preload("res://scripts/ring_menu.gd")
const Settings = preload("res://scripts/settings.gd")

signal changed   # main.gd re-applies the music volume
signal closed

## Music at the top, then Sound, Screen shake and CRT effect (On / Off) round the ring, Back last.
const ROWS := ["Music", "Sound", "Screen shake", "CRT effect", "Back"]

var index := 0
var needle := -PI * 0.5   # angle of the red bar on the ring


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # works while the game is paused


func open() -> void:
	Settings.ensure_loaded()
	index = 0
	needle = Ring.angle(0, ROWS.size())
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	if visible:
		needle = Ring.ease_needle(needle, Ring.angle(index, ROWS.size()), delta)
		queue_redraw()


func _close() -> void:
	Sfx.play("back")
	Settings.save()
	visible = false
	closed.emit()


func _cycle() -> void:
	# Enter on a row: volumes go up by 2 and wrap round to 0 after the top; Screen shake flips.
	if index == 0:
		Settings.music = 0 if Settings.music >= Settings.MAX_STEP else mini(Settings.music + 2, Settings.MAX_STEP)
		changed.emit()
	elif index == 1:
		Settings.sfx = 0 if Settings.sfx >= Settings.MAX_STEP else mini(Settings.sfx + 2, Settings.MAX_STEP)
		Sfx.play("select")   # a preview at the new volume
	elif index == 2:
		Settings.calm = not Settings.calm
		Sfx.play("select")
	elif index == 3:
		Settings.crt = not Settings.crt
		Sfx.play("select")
	Settings.save()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	get_viewport().set_input_as_handled()
	var k: int = event.keycode
	if k == KEY_ESCAPE:
		_close()
	elif k == KEY_UP or k == KEY_W or k == KEY_LEFT or k == KEY_A:
		index = (index + ROWS.size() - 1) % ROWS.size()
		Sfx.play("move")
	elif k == KEY_DOWN or k == KEY_S or k == KEY_RIGHT or k == KEY_D:
		index = (index + 1) % ROWS.size()
		Sfx.play("move")
	elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
		if index == ROWS.size() - 1:
			_close()
		else:
			_cycle()
	queue_redraw()


func _value_text(i: int) -> String:
	if i == 0:
		return str(Settings.music)
	if i == 1:
		return str(Settings.sfx)
	if i == 2:
		return "Off" if Settings.calm else "On"   # shake is on unless calm is set
	if i == 3:
		return "On" if Settings.crt else "Off"
	return ""


func _draw() -> void:
	Ring.draw_dim(self)   # covers the menu behind
	Ring.draw_ring(self, needle, 1.0)
	Ring.draw_title(self, ["SETTINGS"], 52, 360.0, 0.0, 0.95)
	for i in ROWS.size():
		Ring.draw_label(self, i, ROWS.size(), ROWS[i], i == index, false, 1.0, {"value": _value_text(i)})
	Ring.draw_small(self, Vector2(70.0, 700.0), "Up / Down  or  Left / Right    Enter", 34, Color(Pal.PAPER, 0.55), HORIZONTAL_ALIGNMENT_LEFT, 600.0)
