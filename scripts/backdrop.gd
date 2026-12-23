extends Control
## Static background: dark, with thin slanted white bars down the screen edges. Drawn once (no per-frame
## cost). Sits behind everything.

const Pal = preload("res://scripts/palette.gd")
const Art = preload("res://scripts/ui_art.gd")

# Optional pictures: draw them in white on a transparent background, 1920 x 1080.
#   assets/bg-fight.png   the dungeon fights
#   assets/bg-hub.png     the hub, the bonds screen and the Oloukik taunt and ending
# They are laid over the black at this opacity. "" (the main menu) is plain black.
# A missing file is skipped.
const BG_OPACITY := 0.5

var texture: Texture2D = null
var _cache := {}


func set_background(name: String) -> void:
	texture = null
	if name != "":
		if not _cache.has(name):
			var path := "res://assets/bg-%s.png" % name
			_cache[name] = load(path) if ResourceLoader.exists(path) else null
		texture = _cache[name]
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Pal.DEEP, true)
	if texture != null:
		draw_texture_rect(texture, Rect2(Vector2.ZERO, size), false, Color(1.0, 1.0, 1.0, BG_OPACITY))

	# Slanted white bars along both edges.
	var white := Color(Pal.PAPER, 0.9)
	var bar := Art.tex("edge-bar")
	if bar != null:
		draw_texture_rect(bar, Rect2(0.0, 0.0, 62.0, size.y), false, Art.tint(white))
		draw_set_transform(Vector2(size.x, 0.0), 0.0, Vector2(-1.0, 1.0))
		draw_texture_rect(bar, Rect2(0.0, 0.0, 62.0, size.y), false, Art.tint(white))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(46, 0), Vector2(62, 0), Vector2(16, size.y), Vector2(0, size.y)]), white)
	draw_colored_polygon(PackedVector2Array([
		Vector2(size.x - 46, 0), Vector2(size.x - 62, 0), Vector2(size.x - 16, size.y), Vector2(size.x, size.y)]), white)
