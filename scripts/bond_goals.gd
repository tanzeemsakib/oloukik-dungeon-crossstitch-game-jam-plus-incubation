extends RefCounted
## What you have to do in a run to earn the next bond scene with each of the four
## hub characters. Edit the goals, numbers and wording here.
##
## Each NPC (1 Modhubag, 2 Labryn, 3 Ajmoda, 4 Jugol) has five goals, one per bond
## rank, getting harder. Only the CURRENT goal counts: it is revealed on the bonds
## screen, and progress toward it starts then. Once it is met it stays met (saved)
## until you watch the scene in the hub, and then the next goal is revealed.
## Streaks and per-run counts start again at the beginning of a run and when you die.
##
## Goal fields:
##   "text"   what the bonds screen shows
##   "mode"   "win"    wins in a row that all meet "cond" (a win that does not meet it resets it)
##            "run"    wins in one run that meet "cond" (other wins do not reset it)
##            "event"  something happens once: "event" is "special" (you clear a special
##                     attack) or "heal" (you use a Focus heal)
##            "reach"  you start fight "need" of a run
##   "need"   how many (1 = just once)
##   "cond"   for "win" and "run", all of these must hold for that fight:
##            max_dmg      hp lost in the fight is at most this (shields do not count as hp)
##            max_miss     missed rings in the fight are at most this
##            all_rings    true: Attack, Defend and Focus were each hit at least once
##            no_heal      true: no Focus heal, and it did not end with a negotiation (which heals)
##            negotiated   true: the fight ended by talking the boss down
##            min_fight    the fight number is at least this
##            max_hp_frac  your hp at the end is at most this share of your max hp

const Save = preload("res://scripts/save.gd")

const GOALS := {
	1: [   # Modhubag: quick, accurate
		{"text": "Clear a special attack", "mode": "event", "event": "special", "need": 1},
		{"text": "Win a fight with no more than 2 missed rings", "mode": "win", "need": 1, "cond": {"max_miss": 2}},
		{"text": "Win 3 fights in a row with no more than 3 missed rings each", "mode": "win", "need": 3, "cond": {"max_miss": 3}},
		{"text": "Win a fight in fight 4 or later without missing a ring", "mode": "win", "need": 1, "cond": {"max_miss": 0, "min_fight": 4}},
		{"text": "Reach fight 12", "mode": "reach", "need": 12},
	],
	2: [   # Labryn: precise
		{"text": "Finish a boss without taking damage", "mode": "win", "need": 1, "cond": {"max_dmg": 0}},
		{"text": "Finish 2 bosses in a row without taking damage", "mode": "win", "need": 2, "cond": {"max_dmg": 0}},
		{"text": "Finish a boss without taking damage in fight 5 or later", "mode": "win", "need": 1, "cond": {"max_dmg": 0, "min_fight": 5}},
		{"text": "Finish 3 bosses in a row without taking damage", "mode": "win", "need": 3, "cond": {"max_dmg": 0}},
		{"text": "Finish 3 bosses in a row without taking damage, all in fight 6 or later", "mode": "win", "need": 3, "cond": {"max_dmg": 0, "min_fight": 6}},
	],
	3: [   # Ajmoda: patient
		{"text": "Use a Focus heal", "mode": "event", "event": "heal", "need": 1},
		{"text": "Win 3 fights in a row without healing", "mode": "win", "need": 3, "cond": {"no_heal": true}},
		{"text": "Reach fight 8", "mode": "reach", "need": 8},
		{"text": "Win 5 fights in a row without healing", "mode": "win", "need": 5, "cond": {"no_heal": true}},
		{"text": "Win a fight with less than a quarter of your hp left", "mode": "win", "need": 1, "cond": {"max_hp_frac": 0.25}},
	],
	4: [   # Jugol: together
		{"text": "Hit all three rings in one fight", "mode": "win", "need": 1, "cond": {"all_rings": true}},
		{"text": "Win a fight by talking the boss down", "mode": "win", "need": 1, "cond": {"negotiated": true}},
		{"text": "Talk down 2 bosses in one run", "mode": "run", "need": 2, "cond": {"negotiated": true}},
		{"text": "Win 3 fights in a row, hitting all three rings in each", "mode": "win", "need": 3, "cond": {"all_rings": true}},
		{"text": "Talk a boss down in fight 10 or later", "mode": "win", "need": 1, "cond": {"negotiated": true, "min_fight": 10}},
	],
}


static func npc_ids() -> Array:
	var ids: Array = GOALS.keys()
	ids.sort()
	return ids


static func _entry(npc: int) -> Dictionary:
	var all: Dictionary = Save.data["goals"]
	var key := str(npc)
	if not all.has(key):
		all[key] = {"n": 0, "ready": false}
	return all[key]


static func current(npc: int) -> Dictionary:
	# The goal for the next rank, or {} when the bond is complete.
	var rank := Save.bond(npc)
	var ladder: Array = GOALS.get(npc, [])
	if rank < 0 or rank >= ladder.size():
		return {}
	return ladder[rank]


static func is_ready(npc: int) -> bool:
	if current(npc).is_empty():
		return false
	return bool(_entry(npc)["ready"])


static func progress(npc: int) -> int:
	return int(_entry(npc)["n"])


static func progress_text(npc: int) -> String:
	var g: Dictionary = current(npc)
	if g.is_empty():
		return ""
	if is_ready(npc):
		return "Done"
	var need := int(g["need"])
	if need <= 1:
		return "Not yet"
	return "%d / %d" % [progress(npc), need]


static func scene_seen(npc: int) -> void:
	# The scene was watched: the next goal is revealed and starts from zero.
	var e: Dictionary = _entry(npc)
	e["n"] = 0
	e["ready"] = false


static func reset_run() -> void:
	# A run starts or ends: streaks and per-run counts start again. Met goals stay met.
	for npc in npc_ids():
		var e: Dictionary = _entry(int(npc))
		if not bool(e["ready"]):
			e["n"] = 0


static func _bump(npc: int, e: Dictionary, n: int, need: int, newly: Array) -> void:
	e["n"] = mini(n, need)
	if n >= need and not bool(e["ready"]):
		e["ready"] = true
		newly.append(npc)


static func on_fight_start(run_fight: int) -> Array:
	var newly: Array = []
	for npc in npc_ids():
		var g: Dictionary = current(int(npc))
		var e: Dictionary = _entry(int(npc))
		if g.is_empty() or bool(e["ready"]) or str(g["mode"]) != "reach":
			continue
		_bump(int(npc), e, maxi(int(e["n"]), run_fight), int(g["need"]), newly)
	return newly


static func on_event(event_name: String) -> Array:
	var newly: Array = []
	for npc in npc_ids():
		var g: Dictionary = current(int(npc))
		var e: Dictionary = _entry(int(npc))
		if g.is_empty() or bool(e["ready"]) or str(g["mode"]) != "event":
			continue
		if str(g["event"]) == event_name:
			_bump(int(npc), e, int(g["need"]), int(g["need"]), newly)
	return newly


static func on_fight_won(ctx: Dictionary) -> Array:
	# ctx: run_fight, dmg, miss, rings (how many of the 3 were hit), healed, negotiated, hp_frac.
	var newly: Array = []
	for npc in npc_ids():
		var g: Dictionary = current(int(npc))
		var e: Dictionary = _entry(int(npc))
		if g.is_empty() or bool(e["ready"]):
			continue
		var mode := str(g["mode"])
		if mode != "win" and mode != "run":
			continue
		var ok := _meets(g.get("cond", {}), ctx)
		var need := int(g["need"])
		if ok:
			_bump(int(npc), e, int(e["n"]) + 1, need, newly)
		elif mode == "win":
			e["n"] = 0
	return newly


static func _meets(cond: Dictionary, ctx: Dictionary) -> bool:
	for k in cond:
		var v: Variant = cond[k]
		match str(k):
			"max_dmg":
				if int(ctx["dmg"]) > int(v):
					return false
			"max_miss":
				if int(ctx["miss"]) > int(v):
					return false
			"all_rings":
				if int(ctx["rings"]) < 3:
					return false
			"no_heal":
				if bool(ctx["healed"]):
					return false
			"negotiated":
				if not bool(ctx["negotiated"]):
					return false
			"min_fight":
				if int(ctx["run_fight"]) < int(v):
					return false
			"max_hp_frac":
				if float(ctx["hp_frac"]) > float(v):
					return false
	return true
