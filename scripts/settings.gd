extends RefCounted
## Player settings: music volume, sound volume, reduce shake and flashes.
## Saved on their own (user://oloukik_settings.cfg), so a new game never erases them.

const PATH := "user://oloukik_settings.cfg"
const MAX_STEP := 10

static var music := MAX_STEP    # 0 to 10
static var sfx := MAX_STEP      # 0 to 10
static var calm := false        # true = no screen shake, hit-stop or boss flash
static var crt := true         # the old-monitor look on top of everything
static var _loaded := false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	music = clampi(int(cfg.get_value("audio", "music", MAX_STEP)), 0, MAX_STEP)
	sfx = clampi(int(cfg.get_value("audio", "sfx", MAX_STEP)), 0, MAX_STEP)
	calm = bool(cfg.get_value("effects", "calm", false))
	crt = bool(cfg.get_value("effects", "crt", true))


static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music)
	cfg.set_value("audio", "sfx", sfx)
	cfg.set_value("effects", "calm", calm)
	cfg.set_value("effects", "crt", crt)
	cfg.save(PATH)


static func _db(step: int) -> float:
	# 10 = as authored (0 dB), 0 = silent.
	if step <= 0:
		return -80.0
	return linear_to_db(float(step) / float(MAX_STEP))


static func music_db() -> float:
	ensure_loaded()
	return _db(music)


static func sfx_db() -> float:
	ensure_loaded()
	return _db(sfx)
