extends RefCounted
## All the writing for the negotiation lives here, so you can edit the words
## without touching any code.
##
## How a talk works (see negotiate.gd):
##   1. The player picks one of three OPENERS to learn about the opponent.
##      The answer is a clue about his trait. It is not scored.
##   2. Three QUESTIONS follow. Each has three answers, one per tone
##      (warm, firm, playful). Each trait ranks the tones: best, near, cold.
##   3. All three best: he leaves. None best: you get hurt. Otherwise the
##      fight goes on.
##
## Add a trait: copy one entry in TRAITS, give it a new id, a ranking of the
## three tones, and fill in the lines. "min_fight" is the first fight it can
## appear in (so harder traits can join later in a run).
##
## A line is {"action": "...", "say": "..."}. Either can be "". "action" is what
## you see him do (shown dimmer), "say" is what he says (shown in quotes).

const TONES := ["warm", "firm", "playful"]

# Who is who: the gender of each fight boss, by drawing number (boss-1.png ...).
# "f" = she/her, "m" = he/him. A boss not listed here (and the tutorial boss) is "m".
# Add a line here when you add a boss drawing. The writing below stays in "he/him"
# and is converted for "f" bosses by pron().
const BOSS_GENDER := {1: "f", 2: "m", 3: "f", 4: "f", 5: "m", 6: "f"}

const _FEMALE := {"he's": "she's", "he'll": "she'll", "he'd": "she'd", "himself": "herself",
		"him": "her", "his": "her", "he": "she"}


static func gender_for(art: int) -> String:
	return str(BOSS_GENDER.get(art, "m"))


## Turns he/him/his in a line about the opponent into she/her for a "f" boss.
## Only call this on lines about the opponent (not on the player's own answers).
static func pron(text: String, gender: String) -> String:
	if gender != "f":
		return text
	var rx := RegEx.new()
	rx.compile("(?i)\\b(he's|he'll|he'd|himself|him|his|he)\\b")
	var out := ""
	var last := 0
	for m in rx.search_all(text):
		var word := m.get_string()
		var rep: String = _FEMALE[word.to_lower()]
		if word[0] == word[0].to_upper():
			rep = rep.substr(0, 1).to_upper() + rep.substr(1)
		out += text.substr(last, m.get_start() - last) + rep
		last = m.get_end()
	return out + text.substr(last)

# The three things the player can ask first. "base" is how cryptic the clue is:
# 0 = clear, 1 = vague, 2 = cryptic. Clues get vaguer as the run goes on
# (see negotiate.gd, CLARITY_PER_STAGE).
const OPENERS := [
	{"label": "Who are you?", "base": 0},
	{"label": "What happened to you?", "base": 1},
	{"label": "Watch him.", "base": 1},
]

# Each question gives one answer per tone. The game shuffles their order.
# A question with an "only" list is asked only by opponents with one of those traits.
const QUESTIONS := [
	{
		"ask": "Why did you come back?",
		"answers": {
			"warm": "Because I wanted to see you again.",
			"firm": "Because I'm not done with you.",
			"playful": "I was in the neighborhood.",
		},
	},
	{
		"ask": "What do you want from me?",
		"answers": {
			"warm": "Just to talk.",
			"firm": "For you to step aside.",
			"playful": "A good story to tell later.",
		},
	},
	{
		"ask": "Why would you stay?",
		"answers": {
			"warm": "I'm not going anywhere.",
			"firm": "I finish what I start.",
			"playful": "The view is nice.",
		},
	},
	{
		"ask": "Aren't you afraid of me?",
		"answers": {
			"warm": "Not really. You seem like you could use a friend.",
			"firm": "No. Come at me.",
			"playful": "A little. Mostly I'm bored.",
		},
	},
	{
		"ask": "Do you even know why you're here?",
		"answers": {
			"warm": "To make sure you're alright.",
			"firm": "To win.",
			"playful": "Honestly? Mostly curiosity.",
		},
	},
	{
		"ask": "What would you do if I let you go?",
		"answers": {
			"warm": "Come back and check on you.",
			"firm": "Keep moving forward.",
			"playful": "Take a nap, probably.",
		},
	},
	{
		"ask": "Is this a game to you?",
		"answers": {
			"warm": "No. I just don't want to see you hurt.",
			"firm": "No. It's a fight I mean to win.",
			"playful": "Maybe a little. Does that bother you?",
		},
	},
	{
		"ask": "Say something that matters.",
		"answers": {
			"warm": "I'm glad I met you.",
			"firm": "I won't back down.",
			"playful": "You have great taste in dungeons.",
		},
	},
	{
		"ask": "Who sent you here?",
		"answers": {
			"warm": "No one. I came on my own, and I'd come again.",
			"firm": "That's my business.",
			"playful": "A very persuasive pamphlet.",
		},
	},
	{
		"ask": "How long do you plan to keep this up?",
		"answers": {
			"warm": "As long as it takes to understand you.",
			"firm": "Until one of us stops.",
			"playful": "Until I run out of snacks.",
		},
	},
	{
		"ask": "What are you hiding?",
		"answers": {
			"warm": "Nothing. You can ask me anything.",
			"firm": "Nothing I owe you.",
			"playful": "A trumpet. Please don't ask.",
		},
	},
	{
		"ask": "Do you think you can win?",
		"answers": {
			"warm": "I'd rather we both walked away.",
			"firm": "Yes.",
			"playful": "I'd bet on me. Not a lot.",
		},
	},
	{
		"ask": "What do you see when you look at me?",
		"answers": {
			"warm": "Someone who has been through a lot.",
			"firm": "A fighter. And a decent one.",
			"playful": "Someone with excellent posture.",
		},
	},
	{
		"ask": "Have you ever lost anything that mattered?",
		"answers": {
			"warm": "Yes. I know what that's like.",
			"firm": "Everyone has. You get up.",
			"playful": "My keys, mostly. It's a start.",
		},
	},
	{
		"ask": "What would make you leave?",
		"answers": {
			"warm": "Just knowing you're alright.",
			"firm": "A fair fight, and an end to it.",
			"playful": "A really good excuse.",
		},
	},
	{
		"ask": "Why did you stop attacking?",
		"answers": {
			"warm": "Because I wanted to hear you out.",
			"firm": "Because I choose when.",
			"playful": "Dramatic effect.",
		},
	},
	{
		"ask": "Are you here to fight, or to talk?",
		"answers": {
			"warm": "To talk, if you'll let me.",
			"firm": "To fight, if you make me.",
			"playful": "Why not both? It's a busy day.",
		},
	},
	{
		"ask": "What do you think of this place?",
		"answers": {
			"warm": "It's sad, honestly. I hope it gets better.",
			"firm": "It's a place. I'll get through it.",
			"playful": "Charming. Could use more windows.",
		},
	},
	{
		"ask": "Do you remember how you got here?",
		"answers": {
			"warm": "Not well. Do you? We could compare notes.",
			"firm": "It doesn't matter.",
			"playful": "There was a flyer involved.",
		},
	},
	{
		"ask": "What are you most afraid of?",
		"answers": {
			"warm": "Being alone, if I'm honest.",
			"firm": "Nothing that stops me.",
			"playful": "Spiders. And bills.",
		},
	},
	{
		"ask": "Will you come back tomorrow?",
		"only": ["lonely", "afraid"],   # only asked by these traits
		"answers": {
			"warm": "Every day, if you want.",
			"firm": "If I have to.",
			"playful": "Only if there's cake.",
		},
	},
	{
		"ask": "Do you know who I am?",
		"only": ["proud", "vain"],   # only asked by these traits
		"answers": {
			"warm": "Someone I'd like to know better.",
			"firm": "Someone I intend to beat.",
			"playful": "Remind me. Slowly.",
		},
	},
	{
		"ask": "What would you do with a day off?",
		"only": ["restless", "curious"],   # only asked by these traits
		"answers": {
			"warm": "Sit and talk, maybe.",
			"firm": "Train.",
			"playful": "Anything that isn't this.",
		},
	},
	{
		"ask": "Do you have anyone waiting for you?",
		"only": ["grieving", "weary", "devoted"],   # only asked by these traits
		"answers": {
			"warm": "Yes. I'd like to get back to them.",
			"firm": "Yes. Which is why I can't lose.",
			"playful": "A cat. He's furious with me.",
		},
	},
	{
		"ask": "How do I know you're not lying?",
		"only": ["suspicious"],   # only asked by these traits
		"answers": {
			"warm": "You don't. But I'd like to earn it.",
			"firm": "Watch what I do, not what I say.",
			"playful": "You don't. Isn't it thrilling?",
		},
	},
	{
		"ask": "Admit it: you're impressed.",
		"only": ["vain"],   # only asked by these traits
		"answers": {
			"warm": "You carry yourself well.",
			"firm": "I've seen better.",
			"playful": "Immensely. I'm blushing.",
		},
	},
	{
		"ask": "Do you ever get tired of this?",
		"only": ["weary", "grieving"],   # only asked by these traits
		"answers": {
			"warm": "Sometimes. Would you like to sit?",
			"firm": "Yes. I keep going anyway.",
			"playful": "Constantly. Naps are underrated.",
		},
	},
	{
		"ask": "What would you give up for what you believe in?",
		"only": ["devoted", "proud"],   # only asked by these traits
		"answers": {
			"warm": "A lot, for the right people.",
			"firm": "Everything but my word.",
			"playful": "My weekends. Several.",
		},
	},
	{
		"ask": "What do you think happens next?",
		"only": ["curious", "restless"],   # only asked by these traits
		"answers": {
			"warm": "I hope something kind.",
			"firm": "We find out. Together or not.",
			"playful": "I'm hoping for snacks.",
		},
	},
	{
		"ask": "You're not going to hurt me, are you?",
		"only": ["afraid"],   # only asked by these traits
		"answers": {
			"warm": "Never. I promise.",
			"firm": "Only if you make me.",
			"playful": "I only bite on Tuesdays.",
		},
	},
]

const TRAITS := [
	{
		"id": "lonely",
		"min_fight": 1,
		"rank": ["warm", "playful", "firm"],   # best, near miss, cold
		# clues[opener][clarity]: clarity 0 is clear, 2 is cryptic.
		"clues": [
			[
				{"action": "", "say": "I'm the one who stays. Everyone else leaves. I just want someone to stay."},
				{"action": "", "say": "Someone who has been here a long time. Alone, mostly."},
				{"action": "", "say": "...Does it matter? Nobody asks twice."},
			],
			[
				{"action": "", "say": "Everyone I knew walked away. Now it's quiet, and I hate the quiet."},
				{"action": "", "say": "A lot of doors closed. I stopped counting."},
				{"action": "", "say": "Things change. People go. That's all."},
			],
			[
				{"action": "He keeps glancing at the door you came through, as if afraid you'll leave.", "say": ""},
				{"action": "He watches the exits more than he watches you.", "say": ""},
				{"action": "He doesn't meet your eyes. He doesn't look away either.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "His eyes soften.", "say": "Fine."},
				{"action": "He lowers his head.", "say": "...Hm. Thank you."},
				{"action": "A breath leaves him, slow.", "say": "Stay a little longer."},
			],
			"near": [
				{"action": "He tilts his head, unsure.", "say": "Hm."},
				{"action": "A small, tired smile.", "say": "That's... something."},
				{"action": "He glances away.", "say": "Maybe."},
			],
			"cold": [
				{"action": "His jaw tightens.", "say": "Everyone says that."},
				{"action": "He turns his back.", "say": "Then leave."},
				{"action": "The room feels colder.", "say": "I see."},
			],
		},
		"win": {"action": "His shoulders drop.", "say": "Alright. You can go. I'll remember you."},
		"partial": {"action": "He shakes his head.", "say": "Not enough. Not yet."},
		"fail": {"action": "His eyes go dark.", "say": "Then go. Everyone does."},
	},
	{
		"id": "proud",
		"min_fight": 1,
		"rank": ["firm", "warm", "playful"],
		"clues": [
			[
				{"action": "", "say": "I am the one nobody has beaten. I will hear nothing from the weak."},
				{"action": "", "say": "A boss. The best this place has. Remember that."},
				{"action": "", "say": "You know who I am. Everyone should."},
			],
			[
				{"action": "", "say": "I earned my place. I answer to no one, and I respect only strength."},
				{"action": "", "say": "I built all of this. Nobody helped."},
				{"action": "", "say": "A long climb. Not that you'd understand."},
			],
			[
				{"action": "He stands tall, chin raised, waiting to see if you'll flinch.", "say": ""},
				{"action": "His shoulders are squared, as if he expects a challenge.", "say": ""},
				{"action": "He stands very still. It's hard to tell what he's waiting for.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "He straightens, almost smiling.", "say": "Good. Now we're talking."},
				{"action": "A slow nod.", "say": "At least you're not afraid."},
				{"action": "His eyes flash with approval.", "say": "Bold. I like that."},
			],
			"near": [
				{"action": "He raises an eyebrow.", "say": "Hm. Polite."},
				{"action": "He crosses his arms.", "say": "That's not an answer."},
				{"action": "He shrugs, unimpressed.", "say": "Soft."},
			],
			"cold": [
				{"action": "He scoffs.", "say": "Don't waste my time."},
				{"action": "His voice drops.", "say": "Are you laughing at me?"},
				{"action": "A cold stare.", "say": "Get out of my sight."},
			],
		},
		"win": {"action": "He steps back and bows his head.", "say": "You've earned this. Go."},
		"partial": {"action": "He lifts his chin.", "say": "Not good enough. Fight me."},
		"fail": {"action": "His voice turns to ice.", "say": "You mock me. Enough."},
	},
	{
		"id": "restless",
		"min_fight": 3,
		"rank": ["playful", "firm", "warm"],
		"clues": [
			[
				{"action": "", "say": "Someone who has been waiting for anything interesting to happen. Entertain me."},
				{"action": "", "say": "Just a boss. A bored one. Try to keep up."},
				{"action": "", "say": "...Who I am is the least interesting thing about me."},
			],
			[
				{"action": "", "say": "Nothing. That's the problem. Nothing ever happens in here."},
				{"action": "", "say": "Same walls, same fights. I lost count of the days."},
				{"action": "", "say": "Time passes. Mostly slowly."},
			],
			[
				{"action": "He drums his fingers on his arm and glances around for something to do.", "say": ""},
				{"action": "He's pacing, never quite still.", "say": ""},
				{"action": "He keeps shifting his weight, and his eyes never settle.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "He grins.", "say": "Ha! Now that's more like it."},
				{"action": "A short laugh escapes him.", "say": "You're funny. Keep going."},
				{"action": "His eyes light up.", "say": "Finally, something new."},
			],
			"near": [
				{"action": "He cocks his head.", "say": "Direct. I'll allow it."},
				{"action": "He nods, half interested.", "say": "Not bad."},
				{"action": "A flicker of interest.", "say": "Go on."},
			],
			"cold": [
				{"action": "He sighs.", "say": "Please. Spare me."},
				{"action": "He rolls his eyes.", "say": "Boring."},
				{"action": "He looks at the ceiling.", "say": "Are we done yet?"},
			],
		},
		"win": {"action": "He laughs and waves a hand.", "say": "Alright, you win. That was fun. Go on."},
		"partial": {"action": "He yawns.", "say": "Entertaining, but not enough."},
		"fail": {"action": "He turns away.", "say": "You're dull. Back to work."},
	},
	{
		"id": "grieving",
		"min_fight": 4,
		"rank": ["warm", "firm", "playful"],
		"clues": [
			[
				{"action": "", "say": "Someone who lost everything. I don't have the strength for cruelty."},
				{"action": "", "say": "A tired old thing. I've had enough of loss."},
				{"action": "", "say": "...Just a shadow of someone."},
			],
			[
				{"action": "", "say": "I lost them, all of them. The silence afterwards was the worst of it."},
				{"action": "", "say": "There was a before. It's gone now."},
				{"action": "", "say": "It's an old story. Not one for telling."},
			],
			[
				{"action": "His hands tremble, and he can't look at the empty space beside him.", "say": ""},
				{"action": "His eyes are red-rimmed, fixed on something far away.", "say": ""},
				{"action": "He's quiet, and he stands as if bracing against a wind.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "His voice breaks.", "say": "...Thank you for that."},
				{"action": "He wipes his eyes.", "say": "You're kinder than you look."},
				{"action": "A shaky breath.", "say": "That... helps."},
			],
			"near": [
				{"action": "He nods slowly.", "say": "At least you're honest."},
				{"action": "A weary look.", "say": "Steady. I suppose I need that."},
				{"action": "He lowers his gaze.", "say": "Hm. Fair."},
			],
			"cold": [
				{"action": "His face crumples.", "say": "How can you joke?"},
				{"action": "He goes very still.", "say": "That's not funny."},
				{"action": "A hurt look.", "say": "Don't."},
			],
		},
		"win": {"action": "He lowers his arms.", "say": "...Go. Take care of yourself."},
		"partial": {"action": "He shakes his head.", "say": "I can't. Not yet."},
		"fail": {"action": "His grief turns to anger.", "say": "You don't understand. Get out."},
	},
	{
		"id": "suspicious",
		"min_fight": 2,
		"rank": ["firm", "playful", "warm"],   # best, near miss, cold
		"clues": [
			[
				{"action": "", "say": "I'm the one who checks. Everyone who comes through here wants something. What do you want?"},
				{"action": "", "say": "Someone who has been lied to by better liars than you."},
				{"action": "", "say": "...Who's asking?"},
			],
			[
				{"action": "", "say": "A friend sold me for a better seat. I haven't trusted a smile since."},
				{"action": "", "say": "People promised things. Things don't get promised twice."},
				{"action": "", "say": "Lessons. Expensive ones."},
			],
			[
				{"action": "He keeps you in view at all times, shifting to stay between you and the walls.", "say": ""},
				{"action": "He watches your hands more than your face.", "say": ""},
				{"action": "His eyes flick to your hands, then away.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "He narrows his eyes, then nods once.", "say": "Straight talk. Finally."},
				{"action": "The tension in his shoulders eases a little.", "say": "No tricks. I can work with that."},
				{"action": "A short, dry laugh.", "say": "Blunt. I like blunt."},
			],
			"near": [
				{"action": "He studies you, unsure.", "say": "Is that a joke? ...Maybe."},
				{"action": "One eyebrow rises.", "say": "Cute. It doesn't answer much."},
				{"action": "He hesitates.", "say": "I can't tell if you're clever or careless."},
			],
			"cold": [
				{"action": "His eyes narrow.", "say": "Kind words. What are they covering?"},
				{"action": "He steps back.", "say": "Nobody gives that for free."},
				{"action": "His hand drifts to his side.", "say": "Stop smiling."},
			],
		},
		"win": {"action": "He backs off slowly, still watching.", "say": "You were straight with me. I'll let you go this time. Don't make me regret it."},
		"partial": {"action": "He keeps his distance.", "say": "Not enough to trust. Not yet."},
		"fail": {"action": "His voice goes flat.", "say": "I knew it. Another liar."},
	},
	{
		"id": "vain",
		"min_fight": 2,
		"rank": ["playful", "firm", "warm"],   # best, near miss, cold
		"clues": [
			[
				{"action": "", "say": "The finest fighter in this place. You may admire me quietly."},
				{"action": "", "say": "A name worth remembering. Do try."},
				{"action": "", "say": "...You don't know? How refreshing. And tragic."},
			],
			[
				{"action": "", "say": "I was adored once. Crowds, songs, statues. Then this dreadful place."},
				{"action": "", "say": "I was admired. Past tense is so rude."},
				{"action": "", "say": "Time is unkind to anyone who isn't paying attention."},
			],
			[
				{"action": "He strikes a pose, then glances at you to see if you noticed.", "say": ""},
				{"action": "He keeps smoothing his hair, then catches himself.", "say": ""},
				{"action": "He stands at his best angle, always.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "He preens.", "say": "Ha! Yes. Exactly. Do go on."},
				{"action": "A delighted laugh.", "say": "You have wit. Rare, in this crowd."},
				{"action": "He tilts his chin, pleased.", "say": "Charming. Truly."},
			],
			"near": [
				{"action": "He shrugs, polished and unbothered.", "say": "Confident. Acceptable."},
				{"action": "He examines his nails.", "say": "Blunt. A little plain."},
				{"action": "A thin smile.", "say": "I've heard worse."},
			],
			"cold": [
				{"action": "His smile stiffens.", "say": "Pity? From you?"},
				{"action": "He recoils.", "say": "Don't look at me like that."},
				{"action": "A pained look.", "say": "I do not need comforting."},
			],
		},
		"win": {"action": "He bows with a flourish.", "say": "You've charmed me. Consider it an honor. I'll take my leave."},
		"partial": {"action": "He sniffs.", "say": "Pleasant, but I expected more."},
		"fail": {"action": "He turns his profile away.", "say": "You've bored and insulted me. Good day."},
	},
	{
		"id": "weary",
		"min_fight": 3,
		"rank": ["warm", "firm", "playful"],   # best, near miss, cold
		"clues": [
			[
				{"action": "", "say": "Someone who has fought a very long time and would like to sit down."},
				{"action": "", "say": "Just tired. That's all there is to say."},
				{"action": "", "say": "A name I stopped using."},
			],
			[
				{"action": "", "say": "I fought, and fought, and the fights did not end. That is all."},
				{"action": "", "say": "Too many mornings that looked the same."},
				{"action": "", "say": "It adds up."},
			],
			[
				{"action": "He leans on his weapon like a cane, eyes half closed.", "say": ""},
				{"action": "He sways slightly and blinks slowly.", "say": ""},
				{"action": "He looks past you, as if you were furniture.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "His shoulders ease.", "say": "Thank you. Nobody asks if I'm alright."},
				{"action": "A tired smile.", "say": "That's kind. I'd forgotten kind."},
				{"action": "He exhales slowly.", "say": "Rest. Yes. That would be nice."},
			],
			"near": [
				{"action": "He frowns, too tired to argue.", "say": "Hm. Fair, I suppose."},
				{"action": "A weary nod.", "say": "You're direct. That's something."},
				{"action": "He blinks slowly.", "say": "Too much effort."},
			],
			"cold": [
				{"action": "He closes his eyes.", "say": "I don't have the energy for jokes."},
				{"action": "A flat look.", "say": "Is that meant to be funny?"},
				{"action": "He sighs.", "say": "Please. Not today."},
			],
		},
		"win": {"action": "He lowers his weapon and slowly walks away.", "say": "I'll rest now. You were kind. I won't forget it."},
		"partial": {"action": "He rubs his eyes.", "say": "Nearly. Ask me tomorrow."},
		"fail": {"action": "His eyes close, then open hard.", "say": "I'm tired, not weak. Leave."},
	},
	{
		"id": "devoted",
		"min_fight": 4,
		"rank": ["firm", "warm", "playful"],   # best, near miss, cold
		"clues": [
			[
				{"action": "", "say": "A guard. I keep my post. I was told to, and I will."},
				{"action": "", "say": "Sworn. That's all you need to know."},
				{"action": "", "say": "I serve."},
			],
			[
				{"action": "", "say": "I swore an oath, and the one I swore it to is gone. The oath remains."},
				{"action": "", "say": "My lord did not return. I did not leave."},
				{"action": "", "say": "I kept my word."},
			],
			[
				{"action": "He stands at attention, eyes front, never leaving his post.", "say": ""},
				{"action": "He touches a worn token at his chest, then lowers his hand.", "say": ""},
				{"action": "He is perfectly still, as if waiting for an order.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "He nods, approving.", "say": "A person of conviction. Good."},
				{"action": "His posture eases a fraction.", "say": "Duty first. You understand."},
				{"action": "A short, respectful nod.", "say": "Well said."},
			],
			"near": [
				{"action": "He tilts his head.", "say": "Kind. But kindness isn't an oath."},
				{"action": "He pauses.", "say": "Noted."},
				{"action": "He softens a little.", "say": "That's decent of you."},
			],
			"cold": [
				{"action": "His expression hardens.", "say": "This is not a jest."},
				{"action": "He stands straighter.", "say": "You treat vows lightly."},
				{"action": "A cold look.", "say": "Enough."},
			],
		},
		"win": {"action": "He salutes you, once, and steps aside.", "say": "You held your ground. That is enough for me. I stand down."},
		"partial": {"action": "He holds his stance.", "say": "You have not convinced me."},
		"fail": {"action": "His jaw sets.", "say": "Then we finish this."},
	},
	{
		"id": "curious",
		"min_fight": 3,
		"rank": ["playful", "warm", "firm"],   # best, near miss, cold
		"clues": [
			[
				{"action": "", "say": "I'm the one with questions. Who are you? Where did you get that? Why that way?"},
				{"action": "", "say": "I'll answer if you answer first. Fair?"},
				{"action": "", "say": "Oh, I'm not important. You are. You're new."},
			],
			[
				{"action": "", "say": "Nothing happened! That's the wonderful part. Everything is new every day."},
				{"action": "", "say": "I woke up here, and I've been taking notes ever since."},
				{"action": "", "say": "Ask me later. I'm busy wondering."},
			],
			[
				{"action": "He leans in, studying your hands, your boots, the way you breathe.", "say": ""},
				{"action": "He tilts his head and mouths your words after you say them.", "say": ""},
				{"action": "He keeps almost reaching toward you, then pulls his hand back.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "His eyes go wide.", "say": "Ha! I didn't expect that. Tell me more!"},
				{"action": "He claps once.", "say": "Oh, that's good. That's very good."},
				{"action": "He leans in.", "say": "Keep going. I'm taking notes."},
			],
			"near": [
				{"action": "He blinks, interested.", "say": "Kind. Hm. Why are you kind?"},
				{"action": "He nods thoughtfully.", "say": "Gentle. Different."},
				{"action": "A small smile.", "say": "Interesting."},
			],
			"cold": [
				{"action": "He frowns, deflated.", "say": "Oh. That's a closed door."},
				{"action": "He steps back.", "say": "No questions in that, are there?"},
				{"action": "His shoulders sag.", "say": "Boring."},
			],
		},
		"win": {"action": "He laughs, delighted, and hurries off.", "say": "Thank you! I have so much to write down. I'll find my own way."},
		"partial": {"action": "He chews his lip.", "say": "Almost. I need one more answer."},
		"fail": {"action": "He loses interest, like a candle going out.", "say": "Never mind. You're not interesting after all."},
	},
	{
		"id": "afraid",
		"min_fight": 3,
		"rank": ["warm", "playful", "firm"],   # best, near miss, cold
		"clues": [
			[
				{"action": "", "say": "Please... I'm only a guard. I didn't want to be one."},
				{"action": "", "say": "Someone who wants to go home. Like everyone."},
				{"action": "", "say": "...I'd rather not say."},
			],
			[
				{"action": "", "say": "I was dragged here. I never wanted a fight. I only want it to stop."},
				{"action": "", "say": "Something I couldn't outrun."},
				{"action": "", "say": "It was loud. Then it wasn't."},
			],
			[
				{"action": "He grips his weapon with both hands, knuckles pale, eyes darting.", "say": ""},
				{"action": "His hands shake, and he hides them behind his back.", "say": ""},
				{"action": "He backs up a step each time you move.", "say": ""},
			],
		],
		"react": {
			"best": [
				{"action": "He lets out a shaky breath.", "say": "You're... not going to hurt me?"},
				{"action": "His grip loosens.", "say": "Thank you. That helps more than you know."},
				{"action": "A tiny, grateful smile.", "say": "Okay. Okay."},
			],
			"near": [
				{"action": "He gives a nervous laugh.", "say": "That's... I think that was a joke."},
				{"action": "He blinks.", "say": "I don't know how to answer that."},
				{"action": "He relaxes a little.", "say": "Funny. Please don't hurt me though."},
			],
			"cold": [
				{"action": "He flinches.", "say": "Please don't shout."},
				{"action": "He backs away.", "say": "You're scary."},
				{"action": "His voice shrinks.", "say": "I can't. I can't."},
			],
		},
		"win": {"action": "He lowers his weapon, trembling.", "say": "Thank you. I'll... I'll go now. Please be careful."},
		"partial": {"action": "He shakes his head.", "say": "I want to believe you. I can't yet."},
		"fail": {"action": "He panics.", "say": "Stay away from me! Stay away!"},
	},
]
