extends Control
## Esc menu during a fight or the tutorial: RESUME, SETTINGS, MAIN MENU.
## Pauses the whole game while it is open. Esc again resumes.
## Emits chose(index) when MAIN MENU (1) or QUIT (2) is picked; main.gd reacts.

const Pal = preload("res://scripts/palette.gd")
const Sfx = preload("res://scripts/sfx.gd")
const Ring = preload("res://scripts/ring_menu.gd")

signal chose(index: int)
signal toggled(paused: bool)   # main.gd pauses / resumes the music with this

const ITEMS := ["Resume", "Settings", "Main menu"]

var index := 0
var needle := -PI * 0.5   # angle of the red bar on the ring


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # keeps working while the game is paused


func open() -> void:
	index = 0
	needle = Ring.angle(0, ITEMS.size())
	visible = true
	get_tree().paused = true
	toggled.emit(true)
	queue_redraw()


func close() -> void:
	visible = false
	get_tree().paused = false
	toggled.emit(false)


func _process(delta: float) -> void:
	if visible:
		needle = Ring.ease_needle(needle, Ring.angle(index, ITEMS.size()), delta)
		queue_redraw()


func _activate(i: int) -> void:
	Sfx.play("select")
	if i == 0:
		close()
	else:
		chose.emit(i)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	get_viewport().set_input_as_handled()
	var k: int = event.keycode
	if k == KEY_ESCAPE:
		close()
	elif k == KEY_UP or k == KEY_W or k == KEY_LEFT or k == KEY_A:
		index = (index + ITEMS.size() - 1) % ITEMS.size()
		Sfx.play("move")
	elif k == KEY_DOWN or k == KEY_S or k == KEY_RIGHT or k == KEY_D:
		index = (index + 1) % ITEMS.size()
		Sfx.play("move")
	elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
		_activate(index)
	queue_redraw()


func _draw() -> void:
	# A dark cover over the game, then the ring (ring_menu.gd draws both).
	Ring.draw_dim(self)
	Ring.draw_ring(self, needle, 1.0)
	Ring.draw_title(self, ["PAUSED"], 66, 340.0, 0.0, 0.9)
	Ring.draw_small(self, Vector2(Ring.CENTER.x - 200.0, 462.0), "Esc to resume", 40, Color(Pal.PAPER, 0.7), HORIZONTAL_ALIGNMENT_CENTER, 400.0)
	for i in ITEMS.size():
		Ring.draw_label(self, i, ITEMS.size(), ITEMS[i], i == index, false, 1.0)
	Ring.draw_small(self, Vector2(70.0, 700.0), "Up / Down  or  Left / Right    Enter", 34, Color(Pal.PAPER, 0.55), HORIZONTAL_ALIGNMENT_LEFT, 600.0)
