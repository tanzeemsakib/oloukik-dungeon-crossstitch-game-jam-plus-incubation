extends RefCounted
## The save file. One small JSON file in user:// (on itch's web build that is the
## browser's own storage, so clearing site data erases it).
##
## Autosave happens only here:
##   - when a run ends (the death is recorded and the hub is prepared)
##   - when you enter the hub, and after each talk there
##   - when a run starts
## Never mid-fight. "Continue" resumes at whichever of those came last: the hub,
## or the start of a run.
##
##   Save.data["state"]   "run" = resume at the start of a run, "hub" = resume in the hub
##   Save.data["met"]     (no longer used)
##   Save.data["npcs"]    the hub characters (always the four fixed NPCs)
##   Save.data["goals"]   NPC number (as text) -> {"n": progress, "ready": goal met, scene waiting} (bond_goals.gd)
##   Save.data["bonds"]   NPC number (as text) -> bond rank, 0 to hub_data.MAX_RANK
##   Save.data["perks"]   NPC numbers whose bond is complete (permanent perk unlocked)
##   Save.data["ending_seen"]   true once the ending has played

const PATH := "user://oloukik_save.json"
const VERSION := 1

const DEFAULTS := {
	"version": VERSION,
	"state": "",
	"players": 0,
	"roles": [],
	"deaths": 0,
	"last_death_cause": "",
	"runs": 0,
	"met": [],
	"npcs": [],
	"talked": [],
	"goals": {},
	"bonds": {},
	"perks": [],
	"ending_seen": false,
	"art_bag": [],
	"tint_bag": [],
	"boss_art": 1,
	"boss_tint": 0,
}

static var data: Dictionary = DEFAULTS.duplicate(true)


static func reset() -> void:
	# A new game: forget everything (the file is overwritten at the next autosave).
	data = DEFAULTS.duplicate(true)


static func exists() -> bool:
	return FileAccess.file_exists(PATH)


static func write() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Could not write the save file")
		return
	f.store_string(JSON.stringify(data))
	f.close()


static func load_game() -> bool:
	# Returns false if there is no usable save (the game then just stays on the menu).
	if not exists():
		return false
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var src: Dictionary = parsed
	reset()
	for k in DEFAULTS:
		if src.has(k):
			data[k] = src[k]
	# JSON hands numbers back as floats; turn the lists of numbers back into ints.
	for k in ["roles", "met", "npcs", "talked", "perks", "art_bag", "tint_bag"]:
		data[k] = ints(data[k])
	var fixed: Dictionary = {}
	var raw_bonds: Dictionary = data["bonds"]
	for k in raw_bonds:
		fixed[str(k)] = int(raw_bonds[k])
	data["bonds"] = fixed
	var goals_fixed: Dictionary = {}
	var raw_goals: Variant = data["goals"]
	if typeof(raw_goals) == TYPE_DICTIONARY:
		var rg: Dictionary = raw_goals
		for k in rg:
			var g: Variant = rg[k]
			if typeof(g) == TYPE_DICTIONARY:
				var gd: Dictionary = g
				goals_fixed[str(k)] = {"n": int(gd.get("n", 0)), "ready": bool(gd.get("ready", false))}
	data["goals"] = goals_fixed
	for k in ["players", "deaths", "runs", "boss_art", "boss_tint"]:
		data[k] = int(data[k])
	return true


static func ints(list: Variant) -> Array:
	var out: Array = []
	if typeof(list) != TYPE_ARRAY:
		return out
	var arr: Array = list
	for v in arr:
		out.append(int(v))
	return out


static func bond(art: int) -> int:
	var bonds: Dictionary = data["bonds"]
	return int(bonds.get(str(art), 0))


static func set_bond(art: int, rank: int) -> void:
	var bonds: Dictionary = data["bonds"]
	bonds[str(art)] = rank
