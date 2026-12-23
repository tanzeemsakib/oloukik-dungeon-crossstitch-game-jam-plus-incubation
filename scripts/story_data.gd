extends RefCounted
## The Host's words (the red boss who taunts you after a death) and the ending.
## Edit the writing here without touching code.
##
## TAUNT_STAGES: the number of deaths you have had -> what he says. Each entry is a
## list of panels; the player presses Enter between them. Keep a panel to about two
## or three rows (roughly 130 characters). Deaths with no entry here get one of the
## short TAUNTS instead.
##
## ENDING_*: played once, when all four hub characters have a full bond.
##
## Who is who: the bosses you fight are Oloukik's nameless minions. The four people
## who wait in the hub are captives like you, who are also fighting their own battles.

const TAUNTS := [
	"Back so soon? You always are.",
	"Same place. Same ending. Funny, that.",
	"Count them, if you like. I do.",
	"This is where I find you. Every time.",
]

const TAUNT_STAGES := {
	3: [
		"Three deaths, and you have not asked where you are.",
		"They never do, at first. It is rather sweet.",
	],
	5: [
		"You are not from here, you know. Somewhere loud and crowded, full of small glowing windows.",
		"I kept the memory of it. The rest of you, I am curious about.",
	],
	7: [
		"The things you fight are mine. Hands I lend the arena. They do as they are told, and they are rather good at it.",
		"The four who wait between runs are different. They are guests, some of them for centuries. Go and see them. They will not bite. Mostly.",
	],
	10: [
		"Ten times. Did you really think this was luck?",
		"I am the one who put you in this loop. And I am not letting you out.",
	],
	12: [
		"Have you noticed? Some of mine will listen, if you are patient with them.",
		"I do not remember giving them that option. I find I do not mind.",
	],
	13: [
		"You want to know why. Everyone does, in the end.",
		"I was bored. There. Be disappointed. Most are.",
	],
	16: [
		"Worlds beyond counting, and every story in them ended before I saw what came next.",
		"So I took a few I liked and put them in one room. The walls call me Oloukik.",
	],
	20: [
		"I expected knives. Betrayal. A little theatre.",
		"Instead they cook for each other. I have never been so confused, or so entertained.",
	],
	25: [
		"Do you know what surprises me? Every run, you go back and talk to them.",
		"They ask things of you, and you do them. I did not write that into the experiment.",
	],
	30: [
		"There is a way out, and it is not through me.",
		"Earn all four of their stories. Do what each of them asks of you. The door opens for people who know each other.",
	],
}

const ENDING_LINES := [
	"Every one of them. Their names, their worlds, what they were afraid of.",
	"I did not plan for that. I planned for knives.",
	"I brought you here because I was bored. I find that I am not, any more.",
	"That is a strange thing to feel, after all this time.",
	"I told you I would not let you out. I have changed my mind. It is permitted. I make the rules.",
	"Your world is where you left it. Not a minute has passed there.",
	"Go home. Live it one more time. Properly.",
	"The others? They have each other now. That was the whole experiment.",
	"Farewell. Give the small glowing windows my regards.",
]
const ENDING_TITLE := "Farewell"
const ENDING_NOTE := "You went home.\nThe dungeon is quiet now."


static func taunt_panels(deaths: int, last_taunt: int) -> Array:
	# Returns [panels: Array of String, new last_taunt: int].
	if TAUNT_STAGES.has(deaths):
		var stage: Array = TAUNT_STAGES[deaths]
		return [stage, last_taunt]
	var i := randi() % TAUNTS.size()
	if TAUNTS.size() > 1 and i == last_taunt:
		i = (i + 1 + randi() % (TAUNTS.size() - 1)) % TAUNTS.size()
	return [[TAUNTS[i]], i]
