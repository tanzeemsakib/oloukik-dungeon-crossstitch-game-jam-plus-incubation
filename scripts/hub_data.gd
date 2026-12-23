extends RefCounted
## All the writing for the hub (the room between runs). Edit the words here
## without touching any code.
##
## The four hub characters are fixed: 1 Modhubag, 2 Labryn, 3 Ajmoda, 4 Jugol. They
## are not the bosses you fight. Their bond goals (what you must do in a run to earn
## the next scene) are in bond_goals.gd. When a goal is met, talking to them plays that
## rank's scene and the bond grows; until then they say one of their "waiting" lines.
## At the last rank the permanent perk unlocks.
##
## To add or change a character, edit an entry in BOSSES (and give it goals in bond_goals.gd):
##   3: {
##       "name": "Their name",
##       "scenes": [ scene1, scene2, scene3, scene4, scene5 ],   # exactly MAX_RANK scenes
##       "idle": [ line, line ],                                 # said after the bond is complete
##       "waiting": [ line, [line, line], ... ],                 # tips, said while the next goal is not met (a list = a 2-line scene)
##       "blurbs": [ r1, r2, r3, r4, r5 ],                       # one short text per rank, on the bonds screen
##       "perk_id": "HP",                                        # one of the PERKS below
##   }
## A scene is a list of lines. A line is {"action": "...", "say": "..."}; either
## can be "". "action" is shown dimmer, "say" is in quotes. Use {name} for the boss's
## name. Anything you leave out falls back to the placeholders below.

const MAX_RANK := 5

# The four hub characters. One with no entry here would be called "Boss N" and use
# the placeholder scenes and perk. "perk_id" picks one of PERKS below.
# (Fight bosses are unnamed minions; their negotiation personalities are random.)
const BOSSES := {
	1: {
		"name": "Modhubag",
		"blurbs": [
			"A courier from the Nine Skies, nursing burns from a race against a wall.",
			"Fastest in the sky. Keeps a sealed letter and will not say who it is for.",
			"The sky folded mid-flight. Has noticed the Host's smile never moves.",
			"The letter is for a sister. It promises a return home for the harvest.",
			"Gave you the letter to deliver if you escape first, and a courier's edge.",
		],
		"perk_id": "ATK",
		"waiting": [   # tips, said while the next bond goal is not met (and after the bond is complete)
			{"action": "", "say": "A special is keys on a clock, tourist. Clear it and the boss loses thirty. Fail it and you lose twenty."},
			{"action": "", "say": "Missing a Defend ring costs you five hp. Missing Attack or Focus costs nothing. Be greedy there, not on Defend."},
			{"action": "", "say": "The boss remembers how you died. Killed by a special? Next run it opens with one. Plan for it."},
			{"action": "Modhubag circles a finger in the air.", "say": "Rings reverse and swap places without warning. Check the labels before you press. Trust me, I've learned."},
			{"action": "", "say": "You heal twenty between fights. So when you're healthy, spend Focus on damage or a shield, not a heal."},
			{"action": "", "say": "Every death gives you more max hp next run, up to a limit. Dying isn't wasted, tourist. Only a little embarrassing."},
			{"action": "", "say": "Upgrades stack. Wider zones, slower rings, more shield. Pick what you keep fumbling."},
			{"action": "", "say": "Playing together? Each player takes a ring. With two players, the leftover ring is shared. Talk it out first."},
			{"action": "", "say": "Check Bonds before you leave. A star over one of us means a scene is waiting. Goals are written there too."},
		],
		"scenes": [
			[   # rank 1: arrives wounded from a fight of their own
				{"action": "Modhubag is mid-stretch, wincing, and waves without looking.", "say": "Oh, it's you! Don't mind the burns. I just lost a race to a wall."},
				{"action": "", "say": "Third time today. The wall keeps winning. Sit, tell me you did better."},
			],
			[   # rank 2: who they were, and the sealed letter
				{"action": "Modhubag pats a battered satchel, then stops patting it.", "say": "Courier. Fastest in the Nine Skies. Ask anyone. Everyone did."},
				{"action": "", "say": "There's a letter in here. Sealed. Don't ask who it's for. Ask me next time."},
			],
			[   # rank 3: how they got here, and the wrongness
				{"action": "Modhubag laughs a beat too long.", "say": "I was mid-flight when the sky folded. Like paper. Just folded."},
				{"action": "", "say": "Then red light and the Host, smiling. His smile never moves between runs. Notice that?"},
				{"action": "", "say": "Something's off about this place. Besides me, I mean. Ha."},
			],
			[   # rank 4: the wound
				{"action": "Modhubag sits down for the first time, and says it plainly.", "say": "The letter is for my sister. It says I'll be home for the harvest."},
				{"action": "", "say": "I'm the fastest there is. I still couldn't outrun the one thing that mattered."},
			],
			[   # rank 5: the gift
				{"action": "Modhubag presses the letter into your hand, then shakes your wrist.", "say": "If you get out before me, find someone to read this. Even a pigeon will do."},
				{"action": "", "say": "And take my edge. A courier hits exactly what they're aimed at. Aim well."},
			],
		],
		"idle": [
			{"action": "", "say": "Go on. The wall won't beat itself."},
			{"action": "Modhubag grins.", "say": "Race you to the door. I'll lose on purpose. Probably."},
			{"action": "", "say": "Did I tell you about the Nine Skies? ...Later. Always later."},
		],
	},
	2: {
		"name": "Labryn",
		"blurbs": [
			"Counts every step, furious that the dungeon keeps moving its own walls.",
			"Once the finest builder in the world. Winds red thread and will not say what was built.",
			"Believes the rooms change size because the dungeon is bored, not badly built.",
			"Built a perfect maze for a king, and never asked what it was meant to hold.",
			"Gave you the red thread: walls are for keeping people safe, not in.",
		],
		"perk_id": "WARD",
		"waiting": [   # tips, said while the next bond goal is not met (and after the bond is complete)
			{"action": "", "say": "The first time a boss drops to thirty percent, your Focus fills by itself and the talk is offered. One talk per fight."},
			{"action": "", "say": "The opening questions in a talk are not scored. Use them. Learn about him before you answer anything."},
			{"action": "", "say": "Three tones: warm, firm, playful. Each opponent prefers them in a different order. The clue tells you which."},
			{"action": "", "say": "Three right answers and he leaves. None, and you take damage that grows each fight. In between, no harm, but the Focus bar is spent."},
			{"action": "", "say": "Clues get vaguer as you go deeper. 'Who are you?' is the clearest, so ask it first."},
			{"action": "", "say": "A successful talk heals you fifteen. If you are counting a streak without healing, remember it counts."},
			{"action": "", "say": "Shields soak damage before your hp does. When a fight is judged clean, it is hp lost that counts."},
			{"action": "Labryn winds the thread around a finger.", "say": "Do not throw the last blow before you have heard him out. If he is low, ask first."},
			{"action": "", "say": "Check Bonds before each run. Each of us has a goal written there, and your progress toward it."},
		],
		"scenes": [
			[   # rank 1
				{"action": "Labryn paces the room, counting steps under their breath.", "say": "Fifty-one paces to the door. Yesterday, fifty. This place cheats."},
				{"action": "", "say": "I lost today to a boss who walks through walls. I build walls. Draw conclusions."},
			],
			[   # rank 2
				{"action": "Labryn winds a ball of red thread, tight and perfect.", "say": "I was a builder. The finest. Kings paid in cities for one corridor of mine."},
				{"action": "", "say": "Ask what I built. No. Don't. Not yet."},
			],
			[   # rank 3
				{"action": "Labryn taps the wall and frowns at the echo.", "say": "Something's off. The rooms here are never the same size twice. A bad builder's sin."},
				{"action": "", "say": "Except no builder did it. It's a mood. The Host is bored, and the walls know it."},
			],
			[   # rank 4
				{"action": "Labryn lets the thread fall slack.", "say": "My greatest work was a maze with one exit and no mercy. A king ordered it."},
				{"action": "", "say": "What it held was the king's own child. I never asked. That is my flaw."},
				{"action": "", "say": "Modhubag says I should ask more questions. Modhubag is irritatingly right."},
			],
			[   # rank 5
				{"action": "Labryn sets the red thread in your palm and closes your fingers over it.", "say": "Take it. Walls are for keeping people safe. Not for keeping them in."},
				{"action": "", "say": "My craft is yours now. Stand behind it. And ask me anything. I'll answer this time."},
			],
		],
		"idle": [
			{"action": "", "say": "Mind the third step. I did not build it, and it shows."},
			{"action": "Labryn counts under their breath.", "say": "Fifty-two paces today. Progress."},
			{"action": "", "say": "Come back with questions. I have answers now."},
		],
	},
	3: {
		"name": "Ajmoda",
		"blurbs": [
			"Cooks for anyone who sits down. Fought something with four arms today.",
			"Wears a heavy veil out of an old habit. Where Ajmoda is from, looking was dangerous.",
			"A red light once asked if Ajmoda was lonely, and was lied to, badly.",
			"Forty years alone on a cliff. Here, everyone looks, and everyone stays for dinner.",
			"Lifted the veil and met your eyes. Lent you a steady gaze.",
		],
		"perk_id": "ZONE",
		"waiting": [   # tips, said while the next bond goal is not met (and after the bond is complete)
			{"action": "", "say": "A Focus heal gives twenty. Don't waste it on a full belly, pup. Eat when you're hungry."},
			{"action": "", "say": "Warm words work on the lonely, the grieving, the weary and the frightened. Be gentle with them, pup."},
			{"action": "", "say": "The proud, the sworn and the suspicious want you to stand your ground. Warmth sounds like a trick to them."},
			{"action": "", "say": "Big damage from Focus is twenty-five, and a shield soaks hits before your hp. Pick what the fight needs."},
			{"action": "", "say": "A failed special costs you twenty. If you're low, don't gamble on one."},
			{"action": "Ajmoda ladles broth into a bowl.", "say": "Patience wins more fights than speed, pup. Watch the rings, not the clock."},
			{"action": "", "say": "The restless, the vain and the curious like a joke. Make them laugh and they listen."},
			{"action": "", "say": "These bosses are Oloukik's hands, pup. Some of them only want a kind word. Offer one."},
			{"action": "", "say": "Look at Bonds. Our goals are listed. I won't feed you until you've read them."},
		],
		"scenes": [
			[   # rank 1
				{"action": "Ajmoda stirs a pot that wasn't there a minute ago, and does not look up.", "say": "Sit down, you're thin. I fought something with four arms today. It left hungry."},
				{"action": "", "say": "Eat. Don't argue. The broth is the only honest thing in this room."},
			],
			[   # rank 2
				{"action": "Ajmoda adjusts a heavy veil that has seen better decades.", "say": "Don't stare, pup. Not for modesty. Where I'm from, looking was dangerous."},
				{"action": "", "say": "Ha. You blinked and lived. Most do. It's a nice change."},
			],
			[   # rank 3
				{"action": "Ajmoda taps the rim of the pot, a slow, hollow ring.", "say": "One day the sea went quiet, and a red light asked if I was lonely."},
				{"action": "", "say": "I said no. He laughed. Nobody had lied that badly in front of him before."},
			],
			[   # rank 4
				{"action": "Ajmoda's voice goes small.", "say": "Forty years on that cliff. Not one visitor stayed past the first look."},
				{"action": "", "say": "Here, everyone looks. Everyone stays for dinner. It's the cruelest kindness he's done me."},
			],
			[   # rank 5
				{"action": "Ajmoda lifts the veil and meets your eyes, steady, trembling.", "say": "There. Still a person, and you're not stone. Look at that."},
				{"action": "", "say": "Take my sight, pup. Hold your gaze steady and the whole world slows down."},
			],
		],
		"idle": [
			{"action": "", "say": "Eat something before you go."},
			{"action": "Ajmoda stirs the pot.", "say": "Mind the broth. It bites."},
			{"action": "", "say": "Come back soon. I'll keep the pot warm."},
		],
	},
	4: {
		"name": "Jugol",
		"blurbs": [
			"Two voices in one body, one showman and one quiet. Died in the fifth act today.",
			"Born joined and billed as a wonder. Good at being looked at, not at being known.",
			"Was in surgery when the red light came, and awake for all of it.",
			"The doctor promised two. Then one was gone. Here, both are whole again.",
			"Asked you to walk through the door and live for two. Gave you both hearts.",
		],
		"perk_id": "HP",
		"waiting": [   # tips, said while the next bond goal is not met (and after the bond is complete)
			[{"action": "", "say": "Tip, tip, tip! The needle must be INSIDE the zone!"}, {"action": "The second voice, quietly:", "say": "Wider zones help. So does the Zone upgrade."}],
			[{"action": "", "say": "One ring at a time is for amateurs!"}, {"action": "The second voice, quietly:", "say": "Try all three in one fight. It gets noticed."}],
			[{"action": "", "say": "Together! Always together!"}, {"action": "The second voice, quietly:", "say": "Each player takes a ring. With two players, the spare ring is shared."}],
			[{"action": "", "say": "A joke lands with the restless!"}, {"action": "The second voice, quietly:", "say": "And the vain and the curious. Warm answers fall flat with them."}],
			[{"action": "", "say": "Too much shaking and flashing?"}, {"action": "The second voice, quietly:", "say": "Settings has a Reduce shake and flashes option."}],
			[{"action": "", "say": "Dying? A tragedy! A scene!"}, {"action": "The second voice, quietly:", "say": "Each death gives more max hp next run. Up to a limit."}],
			[{"action": "", "say": "Defend rings!"}, {"action": "The second voice, quietly:", "say": "Missing one costs five hp. Missing the others costs nothing."}],
			[{"action": "", "say": "Check the Bonds screen!"}, {"action": "The second voice, quietly:", "say": "Our next goals are written there. A star over one of us means a scene is waiting."}],
			[{"action": "", "say": "Upgrades!"}, {"action": "The second voice, quietly:", "say": "They stack. Choose what you keep fumbling, not what looks grand."}],
		],
		"scenes": [
			[   # rank 1: two voices, one body
				{"action": "Jugol arrives mid-argument, one voice bright, the other flat.", "say": "Roll up, roll up! Today's tragedy: a pit of spikes!"},
				{"action": "The second voice, quieter:", "say": "We died in the fifth act. Sit, stranger. We're nearly finished."},
			],
			[   # rank 2
				{"action": "Jugol turns a worn ticket stub over. Only one voice speaks.", "say": "Born joined, billed as a wonder. Two hearts, one pair of shoes, a thousand stares."},
				{"action": "", "say": "We were very good at being looked at. Not at being known."},
			],
			[   # rank 3
				{"action": "The second voice speaks for the first time, so softly it is almost missed.", "say": "We were in surgery when the red light came. We were not asleep."},
				{"action": "", "say": "Something's off. This dungeon is warm. Operating rooms are not."},
			],
			[   # rank 4
				{"action": "Both voices go quiet, then speak together, slightly out of time.", "say": "The doctor promised we would be two. Then one of us was not there."},
				{"action": "", "say": "Here, we are whole again. That is why we have never asked to leave."},
			],
			[   # rank 5
				{"action": "Jugol bows, two bows, a little out of sync.", "say": "If there is a door, walk through it for us. Live for two."},
				{"action": "", "say": "Take our heart. Both. It does not break easily. We have had practice."},
			],
		],
		"idle": [
			{"action": "", "say": "Roll up, roll up. Nothing to see. Everything, actually."},
			{"action": "The second voice, quietly:", "say": "Come back for the second act."},
			{"action": "", "say": "We are happy here. Mostly."},
		],
	},
}

# Placeholder perks (real effects, applied at the start of every run by
# main.gd _apply_perks). Bosses without a "perk_id" take these in turn.
const PERKS := {
	"ATK": {"name": "Sharp edge", "desc": "+2 damage on every attack."},
	"WARD": {"name": "Old shield", "desc": "Shields from Focus are 10 stronger."},
	"ZONE": {"name": "Steady eye", "desc": "Hit zones are a little wider."},
	"HP": {"name": "Thick skin", "desc": "+10 max hp every run."},
	"FOCUS": {"name": "Quick focus", "desc": "Each hit charges Focus faster."},
	"SLOW": {"name": "Slow time", "desc": "Rings spin a little slower."},
}
const PERK_ORDER := ["ATK", "WARD", "ZONE", "HP", "FOCUS", "SLOW"]

# Placeholder scenes, used by every boss that has none of its own. They reveal,
# slowly, that the boss is fighting a death run too.
const DEFAULT_SCENES := [
	[
		{"action": "{name} looks up as you come near.", "say": "You again. I watched your last fight from the back."},
		{"action": "", "say": "I have fights of my own, you know. Nobody sees them."},
	],
	[
		{"action": "{name} turns a worn ring over and over.", "say": "It spins the same way every time. I know that rhythm."},
		{"action": "", "say": "I've stood where you stand. More than once."},
	],
	[
		{"action": "{name} says it quietly.", "say": "I die too. Out there, in a ring like yours."},
		{"action": "", "say": "Then I wake up here, and it starts again."},
	],
	[
		{"action": "{name} glances at the walls.", "say": "Something's off about this place. Every time I wake, one more thing is wrong."},
		{"action": "", "say": "Do you ever notice it? The way it moves when you aren't looking?"},
	],
	[
		{"action": "{name} finally meets your eyes.", "say": "I don't think we were meant to do this alone."},
		{"action": "", "say": "Take this. It might help, one more time."},
	],
]

# Shown on the bonds screen: one line for each rank reached (rank 0: not met yet).
const DEFAULT_BLURBS := [
	"You have started to talk.",
	"You are learning where they come from.",
	"They are telling you about the dungeon.",
	"They have told you what they regret.",
	"The bond is complete.",
]

const DEFAULT_WAITING := [
	{"action": "", "say": "Not yet. Come back when there is something to tell."},
	{"action": "{name} waves you off.", "say": "Go on. Do something worth telling."},
	{"action": "", "say": "I'll be here."},
]

const DEFAULT_IDLE := [
	{"action": "{name} nods at you.", "say": "Go on. The door is waiting."},
	{"action": "", "say": "Not much left to say today."},
	{"action": "{name} turns the ring over once more.", "say": "Good luck."},
]


static func npc_ids() -> Array:
	var ids: Array = BOSSES.keys()
	ids.sort()
	return ids


static func waiting(art: int) -> Array:
	# One random line for a talk when the next bond goal is not met yet.
	var b: Dictionary = boss(art)
	var lines: Array = b.get("waiting", DEFAULT_WAITING)
	return _pick_scene(lines, art)


static func boss(art: int) -> Dictionary:
	if BOSSES.has(art):
		return BOSSES[art]
	return {}


static func boss_name(art: int) -> String:
	var b: Dictionary = boss(art)
	return str(b.get("name", "Boss %d" % art))


static func scene(art: int, rank: int) -> Array:
	# The scene played when going from `rank` to `rank + 1` (rank 0 is the first meeting).
	var b: Dictionary = boss(art)
	var scenes: Array = b.get("scenes", DEFAULT_SCENES)
	var s: Array = scenes[clampi(rank, 0, scenes.size() - 1)]
	return _fill(s, boss_name(art))


static func blurb(art: int, rank: int) -> String:
	# The bonds screen's description of this boss at this bond rank.
	if rank <= 0:
		return "You have not spoken yet."
	var b: Dictionary = boss(art)
	var list: Array = b.get("blurbs", DEFAULT_BLURBS)
	return str(list[clampi(rank - 1, 0, list.size() - 1)])


static func idle(art: int) -> Array:
	# One random idle line, as a one-line scene.
	var b: Dictionary = boss(art)
	var lines: Array = b.get("idle", DEFAULT_IDLE).duplicate()
	lines.append_array(b.get("waiting", []))   # the tips are still useful after the bond is complete
	return _pick_scene(lines, art)


static func perk(art: int) -> Dictionary:
	# {"id", "name", "desc"}. An entry in BOSSES can set its own "perk_id".
	var b: Dictionary = boss(art)
	var id: String = str(b.get("perk_id", PERK_ORDER[(art - 1) % PERK_ORDER.size()]))
	var p: Dictionary = PERKS[id]
	return {"id": id, "name": p["name"], "desc": p["desc"]}


static func _pick_scene(lines: Array, art: int) -> Array:
	# One random entry. An entry is a single line, or a list of lines (a short scene).
	var one: Variant = lines[randi() % lines.size()]
	if typeof(one) == TYPE_ARRAY:
		var many: Array = one
		return _fill(many, boss_name(art))
	var d: Dictionary = one
	return _fill([d], boss_name(art))


static func _fill(lines: Array, who: String) -> Array:
	var out: Array = []
	for l in lines:
		var d: Dictionary = l
		var action: String = str(d.get("action", "")).replace("{name}", who)
		var say: String = str(d.get("say", "")).replace("{name}", who)
		out.append({"action": action, "say": say})
	return out
