extends RefCounted
## The ring menu look, shared by the main menu (lobby.gd), the Esc menu (pause_menu.gd),
## the settings screen (settings_menu.gd) and the bonds screen (hub.gd).
## A white ring with a thin red ring outside it, like the combat rings. A fat red bar sits on the ring
## and points at the highlighted option (a thin white needle crosses it once the menu is live).
## Options sit around the ring, the highlighted one in red. Everything here is drawn onto the Control
## that calls it, so call these only from that Control's _draw().
## Every function has defaults for the big centred ring; the bonds screen passes a smaller one.

const Pal = preload("res://scripts/palette.gd")
const Art = preload("res://scripts/ui_art.gd")

const CENTER := Vector2(640.0, 360.0)
const RADIUS := 205.0          # the ring
const LABEL_R := 292.0         # how far out the option labels sit
const BAR_HALF := 0.13         # half the width of the red bar, in radians
const BAR_WIDTH := 26.0


static func angle(i: int, n: int, start: float = -PI * 0.5) -> float:
	# Option 0 at `start` (the top by default), the rest clockwise.
	return start + float(i) * TAU / float(n)


static func ease_needle(needle: float, target: float, delta: float) -> float:
	# Moves the bar toward the target by the short way round.
	var d := wrapf(target - needle, -PI, PI)
	return needle + d * (1.0 - exp(-delta * 9.0))


static func draw_dim(c: Control) -> void:
	# The same dark cover behind every ring screen that sits over another screen (pause, settings),
	# so what is behind never competes with the text.
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.04, 0.03, 0.055, 0.97), true)


static func draw_disc(c: Control, center: Vector2 = CENTER, radius: float = RADIUS) -> void:
	c.draw_circle(center, radius - 3.0, Color(Pal.INK, 0.92))


static func draw_ring(c: Control, needle: float, lit: float, center: Vector2 = CENTER, radius: float = RADIUS, disc: bool = true) -> void:
	# lit: 0 = title screen (ring dim, no needle), 1 = menu live. disc = false when the picture
	# in the middle is drawn by another node (the bonds screen draws the disc itself, under it).
	if disc:
		draw_disc(c, center, radius)
	var k := radius / RADIUS   # the drawings are made for the big ring; smaller rings scale them
	var red := Color(Pal.RED, lerpf(0.6, 1.0, lit))
	var width := BAR_WIDTH * k
	var dir := Vector2(cos(needle), sin(needle))
	var rot := needle + PI * 0.5   # the bar and needle are drawn pointing up

	# White ring, then the thin red ring outside it (hand-drawn, else the old arcs).
	if not _img(c, "menu-ring-white", center, Vector2(464.0, 464.0) * k, 0.0, Color.WHITE):
		c.draw_arc(center, radius, 0.0, TAU, 96, Pal.PAPER, 6.0, true)
	if not _img(c, "menu-ring-red", center, Vector2(464.0, 464.0) * k, 0.0, Art.tint(red)):
		c.draw_arc(center, radius + 11.0, 0.0, TAU, 96, red, 5.0, true)

	# The red bar: 64 x 40 picture, 53 wide along the ring, 26 thick (scaled with the ring).
	if not _img(c, "menu-bar", center + dir * radius, Vector2(64.0, 40.0 * k), rot, Art.tint(Pal.RED)):
		c.draw_arc(center, radius, needle - BAR_HALF * RADIUS / radius, needle + BAR_HALF * RADIUS / radius, 16, Pal.RED, width, true)

	if lit > 0.05:
		var reach := width * 0.92
		if not _img(c, "menu-needle", center + dir * radius, Vector2(14.0, 56.0 * k), rot, Art.tint(Color(Pal.PAPER, lit))):
			c.draw_line(center + dir * (radius - reach), center + dir * (radius + reach), Color(Pal.PAPER, lit), 4.0, true)


static func _img(c: Control, art_name: String, at: Vector2, size: Vector2, rot: float, mod: Color) -> bool:
	# Draws a picture centred on `at`, turned by `rot`. False when the PNG is missing.
	var t := Art.tex(art_name)
	if t == null:
		return false
	Art.grain(c)
	c.draw_set_transform(at, rot, Vector2.ONE)
	c.draw_texture_rect(t, Rect2(-size * 0.5, size), false, mod)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true


static func draw_label(c: Control, i: int, n: int, text: String, selected: bool, disabled: bool, lit: float, opts: Dictionary = {}) -> void:
	# opts (all optional): "center", "label_r", "fs", "start" (angle of option 0), "value" (a second,
	# smaller line under the label, in the dialogue font).
	var ctr: Vector2 = opts.get("center", CENTER)
	var lr: float = opts.get("label_r", LABEL_R)
	var fs: int = opts.get("fs", 46)
	var a := angle(i, n, opts.get("start", -PI * 0.5))
	var cx := cos(a)
	var font := c.get_theme_default_font()
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := ctr.x + cx * lr
	var y := ctr.y + sin(a) * (lr - 30.0 * lr / LABEL_R)
	var value: String = opts.get("value", "")
	if value != "":
		y += 8.0 if sin(a) > 0.5 else -14.0   # two lines: a label at the bottom is pushed out clear of the bar
	var col := Pal.PAPER
	var alpha := 0.75
	if disabled:
		alpha = 0.28
	elif selected:
		col = Pal.RED
		alpha = 1.0
	var tint := Color(col, lerpf(0.16, alpha, lit))
	var base := y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
	c.draw_string(font, Vector2(_left(x, w, cx), base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tint)
	if value != "":
		var dfont := Pal.dialogue(font)
		var px := Pal.dsize(int(fs * 0.9))
		var vw := dfont.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var vbase := y + 38.0 + (dfont.get_ascent(px) - dfont.get_descent(px)) * 0.5
		c.draw_string(dfont, Vector2(_left(x, vw, cx), vbase), value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)


static func _left(x: float, w: float, cx: float) -> float:
	# Where a text of width w starts: right of the anchor on the right side of the ring, ending at the
	# anchor on the left side, centred at the top and bottom.
	if cx > 0.3:
		return x
	if cx < -0.3:
		return x - w
	return x - w * 0.5


static func draw_title(c: Control, lines: Array, fs_max: int, top_y: float, line_gap: float, alpha: float) -> void:
	# The name in the middle of the ring, each line shrunk to fit inside it.
	var font := c.get_theme_default_font()
	for i in lines.size():
		var line: String = lines[i]
		var fs := fs_max
		while fs > 24 and font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 330.0:
			fs -= 2
		var y := top_y + float(i) * line_gap
		var base := y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
		c.draw_string(font, Vector2(CENTER.x - 330.0 * 0.5, base), line, HORIZONTAL_ALIGNMENT_CENTER, 330.0, fs, Color(Pal.PAPER, alpha))


static func draw_small(c: Control, pos: Vector2, text: String, fs: int, col: Color, align: HorizontalAlignment, width: float) -> void:
	# Small readable text in the dialogue font. pos is the left edge of a `width` box; baseline centred on pos.y.
	var font := Pal.dialogue(c.get_theme_default_font())
	var px := Pal.dsize(fs)
	var base := pos.y + (font.get_ascent(px) - font.get_descent(px)) * 0.5
	c.draw_string(font, Vector2(pos.x, base), text, align, width, px, col)
