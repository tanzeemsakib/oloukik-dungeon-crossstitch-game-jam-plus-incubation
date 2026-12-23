extends RefCounted
## Loads the hand-drawn PNGs from res://assets/ui/ and hands them out as
## ready-to-draw pieces. If a PNG is missing, every getter returns null and the
## caller falls back to the old code-drawn shape. So the game runs either way.

const Pal = preload("res://scripts/palette.gd")
const DIR := "res://assets/ui/"

## Grain over the UI: the same kind of noise the bosses have (main.gd BOSS_GRAIN / BOSS_GRAIN_PX).
## 0 = smooth, 0.3 = rough. Set GRAIN to 0.0 to switch it off everywhere.
const GRAIN := 0.16
const GRAIN_PX := 2.0       # size of each speck, in screen pixels
const GRAIN_SHADER := """
shader_type canvas_item;
uniform float grain = 0.16;
uniform float grain_size = 2.0;
varying vec2 wp;
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
	vec2 cell = floor(wp / grain_size);
	float g = ((hash(cell) - 0.5) * 0.8 + (hash(floor(cell / 5.0)) - 0.5) * 0.5) * grain;
	COLOR.rgb *= 1.0 + g;
}
"""

static var _tex := {}
static var _grain_mat: ShaderMaterial = null     # name -> Texture2D (or null when missing)


static func tex(art_name: String) -> Texture2D:
	if _tex.has(art_name):
		return _tex[art_name]
	var path := DIR + art_name + ".png"
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	_tex[art_name] = t
	return t


## Puts the grain on a Control. Called by every drawing helper below, so any Control that
## draws a hand-drawn piece gets grain on everything it draws (shapes and text).
static func grain(ci: CanvasItem) -> void:
	if GRAIN <= 0.0 or ci.material != null:
		return
	if _grain_mat == null:
		var sh := Shader.new()
		sh.code = GRAIN_SHADER
		_grain_mat = ShaderMaterial.new()
		_grain_mat.shader = sh
		_grain_mat.set_shader_parameter("grain", GRAIN)
		_grain_mat.set_shader_parameter("grain_size", GRAIN_PX)
	ci.material = _grain_mat


## The drawings use PAPER (#F0EBE0), not pure white, so a plain multiply would
## make every tint a little dark. Dividing by PAPER cancels that out.
static func tint(c: Color) -> Color:
	var p := Pal.PAPER
	return Color(c.r / p.r, c.g / p.g, c.b / p.b, c.a)


## Draws a PNG as a stretchable piece (9-slice). Margins are in TEXTURE pixels.
## The PNGs are drawn at 2x, so everything is scaled by `scale` (0.5) on screen.
## Works inside tilt(): it only uses draw_texture_rect_region.
## Returns false when the PNG is missing (the caller then draws the old shape).
static func nine(ci: CanvasItem, art_name: String, rect: Rect2, ml: float, mt: float, mr: float, mb: float, mod: Color = Color.WHITE, scale: float = 0.5) -> bool:
	var t := tex(art_name)
	if t == null:
		return false
	grain(ci)
	var tw := float(t.get_width())
	var th := float(t.get_height())
	var sx := [0.0, ml, tw - mr, tw]
	var sy := [0.0, mt, th - mb, th]
	var dx := [rect.position.x, rect.position.x + ml * scale, rect.end.x - mr * scale, rect.end.x]
	var dy := [rect.position.y, rect.position.y + mt * scale, rect.end.y - mb * scale, rect.end.y]
	for j in 3:
		for i in 3:
			var src := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			var dst := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			if src.size.x <= 0.0 or src.size.y <= 0.0 or dst.size.x <= 0.0 or dst.size.y <= 0.0:
				continue
			ci.draw_texture_rect_region(t, dst, src, mod)
	return true


## ---- ready-made shapes, each with the old code-drawn look as the fallback ----

## A hand-drawn box (assets/ui/box-frame.png, box-fill.png). `rect` is the box itself;
## the pictures have 10 px of room around it. Returns false when the PNGs are missing.
static func box_shape(ci: CanvasItem, rect: Rect2, col: Color, filled: bool) -> bool:
	var g := rect.grow(10.0)
	var mod := tint(col)
	if filled and not nine(ci, "box-fill", g, 68, 68, 68, 68, mod):
		return false
	return nine(ci, "box-frame", g, 68, 68, 68, 68, mod)


## The slanted run/bonds button (300 x 84). Pictures are 340 x 114, button at (20, 15).
static func slant_button(ci: CanvasItem, r: Rect2, col: Color, filled: bool) -> bool:
	var t := tex("button-slant-fill" if filled else "button-slant-frame")
	if t == null:
		return false
	grain(ci)
	ci.draw_texture_rect(t, Rect2(r.position - Vector2(20.0, 15.0), Vector2(340.0, 114.0) * Vector2(r.size.x / 300.0, r.size.y / 84.0)), false, tint(col))
	return true


## Solid star (96 px picture, star radius 20 at 1x), centred on `center`.
static func star(ci: CanvasItem, center: Vector2, r: float, col: Color) -> bool:
	var t := tex("star")
	if t == null:
		return false
	grain(ci)
	var s := 48.0 * r / 20.0
	ci.draw_texture_rect(t, Rect2(center - Vector2(s, s) * 0.5, Vector2(s, s)), false, tint(col))
	return true


## Hollow rank box (30 x 18 at `at`); the picture is 40 x 28 with 5 px room.
static func pip(ci: CanvasItem, at: Vector2, col: Color) -> bool:
	var t := tex("pip")
	if t == null:
		return false
	grain(ci)
	ci.draw_texture_rect(t, Rect2(at - Vector2(5.0, 5.0), Vector2(40.0, 28.0)), false, tint(col))
	return true
