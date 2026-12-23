extends RefCounted
## The game's colors in one place. Softer than pure black / white / primaries so
## nothing glares. Change a value here and it changes everywhere.

const INK := Color(0.11, 0.10, 0.13)       # panels, text outlines (the "black")
const DEEP := Color(0.07, 0.06, 0.09)      # screen background, a bit darker than panels
const PAPER := Color(0.94, 0.92, 0.88)     # the "white": text, edges, tags
const RED := Color(0.85, 0.31, 0.29)       # attack, boss, danger
const GREEN := Color(0.40, 0.77, 0.50)     # defend, hp, heal
const BLUE := Color(0.37, 0.58, 0.88)      # focus
const SKY := Color(0.55, 0.80, 0.90)       # shield
const YELLOW := Color(0.94, 0.84, 0.42)    # reversal flash

# Boss tints. Hues the UI never uses, so a recolored boss is never mistaken for
# a button, a bar or a ring. (Boss art itself should avoid the UI colors above.)
const VIOLET := Color(0.62, 0.46, 0.86)
const TEAL := Color(0.32, 0.68, 0.66)
const ORCHID := Color(0.80, 0.48, 0.78)
const LIME := Color(0.68, 0.76, 0.36)
const AMBER := Color(0.92, 0.58, 0.26)

# The hub: every boss standing in the hub (the NPCs) is drawn in this one color,
# which no fight boss and no UI element uses.
const NPC := Color(0.94, 0.50, 0.66)


# Turns an ALL CAPS name into regular writing for display ("BIG DAMAGE" -> "Big damage").
# Only for text shown on screen; names the game logic compares stay in caps.
static func sentence(text: String) -> String:
	if text.is_empty():
		return text
	return text.substr(0, 1).to_upper() + text.substr(1).to_lower()


# The same font with wider gaps between words, for easier reading. `extra` is the
# pixels added to every space (an absolute amount, not stacked on top of another
# spaced font).
static var _spaced_cache := {}


# The font for dialogue only (the Host's lines, the hub talks and the negotiation).
# Put the file in assets/ named Society-Regular.otf (or dialogue-font.ttf / .otf / .woff2 / .woff). If there
# is none, dialogue keeps the normal font. `fallback` is that normal font.
const DIALOGUE_FONT_NAMES := ["Society-Regular.otf", "dialogue-font.ttf", "dialogue-font.otf", "dialogue-font.woff2", "dialogue-font.woff"]
static var _dialogue_base: Font = null
static var _dialogue_checked := false

# The dialogue font is wider and taller than the normal one, so dialogue text is drawn
# at this share of the size you would use for the normal font. Raise it if the text
# looks too small, lower it if it overflows a box.
const DIALOGUE_SCALE := 0.62
const DIALOGUE_WORD_GAP := 5   # extra pixels between words in the dialogue font


static func _load_dialogue() -> void:
	if _dialogue_checked:
		return
	_dialogue_checked = true
	for n in DIALOGUE_FONT_NAMES:
		var path: String = "res://assets/" + n
		if ResourceLoader.exists(path):
			_dialogue_base = load(path)
			return


static func dialogue(fallback: Font, _extra: int = 0) -> Font:
	_load_dialogue()
	if _dialogue_base == null:
		return fallback
	return spaced(_dialogue_base, DIALOGUE_WORD_GAP)


static func dsize(fs: int) -> int:
	# A dialogue font size: scaled down when the dialogue font is in use.
	_load_dialogue()
	if _dialogue_base == null:
		return fs
	return maxi(12, int(round(fs * DIALOGUE_SCALE)))


static func spaced(base: Font, extra: int = 10) -> Font:
	while base is FontVariation and (base as FontVariation).base_font != null:
		base = (base as FontVariation).base_font   # start from the plain font
	var key := "%d_%d" % [base.get_instance_id(), extra]
	if not _spaced_cache.has(key):
		var fv := FontVariation.new()
		fv.base_font = base
		fv.spacing_space = extra
		_spaced_cache[key] = fv
	return _spaced_cache[key]
