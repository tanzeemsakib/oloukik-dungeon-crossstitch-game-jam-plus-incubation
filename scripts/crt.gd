extends CanvasLayer
## A slight old-monitor look on top of everything: faint scanlines, darker corners,
## a small red/blue colour split and a gentle screen bend. No flicker, nothing moves.
## main.gd adds one of these last. The look is the 4 numbers below; "CRT effect" in
## Settings turns it off.

const Settings = preload("res://scripts/settings.gd")

const SCANLINES := 0.25     # 0 = none, 0.6 = strong
const CORNERS := 0.35       # how much the corners darken
const SPLIT := 1.0          # red/blue shift in pixels (0 = none)
const BEND := 0.04          # screen curve (0 = flat, 0.12 = very round)

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float scan = 0.25;
uniform float corners = 0.35;
uniform float split = 1.0;   // in game pixels (1280 x 720)
uniform float bend = 0.04;
void fragment() {
	vec2 uv = UV;
	vec2 p = uv * 2.0 - 1.0;
	float r2 = dot(p, p);
	vec2 q = p * (1.0 + bend * r2);
	if (abs(q.x) > 1.0 || abs(q.y) > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		vec2 suv = q * 0.5 + 0.5;
		float d = split / 1280.0;
		float rr = texture(screen_tex, suv + vec2(-d, 0.0)).r;
		float gg = texture(screen_tex, suv).g;
		float bb = texture(screen_tex, suv + vec2(d, 0.0)).b;
		// one dark band every 4 game pixels
		float sl = 0.5 + 0.5 * cos(suv.y * 720.0 * 6.2831853 / 4.0);
		float m = (1.0 - scan * sl) * max(0.0, 1.0 - corners * pow(r2 * 0.5, 1.2) * 1.6);
		COLOR = vec4(vec3(rr, gg, bb) * m, 1.0);
	}
}
"""

var _rect: ColorRect


func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS   # keeps working while paused
	_rect = ColorRect.new()
	_rect.size = Vector2(1280.0, 720.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("scan", SCANLINES)
	mat.set_shader_parameter("corners", CORNERS)
	mat.set_shader_parameter("split", SPLIT)
	mat.set_shader_parameter("bend", BEND)
	_rect.material = mat
	add_child(_rect)


func _ready() -> void:
	Settings.ensure_loaded()
	visible = Settings.crt


func _process(_delta: float) -> void:
	visible = Settings.crt
