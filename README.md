# OLOUKIK DUNGEON

*You die. You wake up. You fight again. Someone is making sure of it.*

A **Persona-styled boss battler** built around timing rings, with local co-op and a story told through your deaths. Every fight is a timing duel against a boss who gets stronger each round. Between runs you visit a hub of captives who remember you. When a boss is weak, you can talk it down instead of finishing it. Started as a 48-hour jam game by team **CrossStitch** for **Game Jam Plus 26/27** (themes **One more time**, **Something's off** and **Better together**), and has grown since for the Continental Semifinals.

> **Status:** in development for the Game Jam Plus Continental Semifinals. Some boss art, music and sound effects may still be placeholders.

**Play it (browser or Windows download):** https://tanzeem-ahmed-sakib.itch.io/oloukik-dungeon

---

## Contents

- [What's new](#whats-new)
- [How it plays](#how-it-plays)
- [Controls](#controls)
- [The three themes](#the-three-themes)
- [Visual design](#visual-design)
- [File structure](#file-structure)
- [Setup (Godot 4.x)](#setup-godot-4x)
- [Exporting](#exporting)
- [Known gotchas](#known-gotchas)
- [Audio files](#audio-files)
- [Credits](#credits)
- [Roadmap](#roadmap)
- [Contact](#contact)

---

## What's new

- **Negotiation.** When a boss drops under 30% health you can spend the Focus bar (Space) to talk instead of fight. Ten traits, thirty questions: read the boss and say the right thing.
- **The hub.** Between runs you meet four captives (Modhubag, Labryn, Ajmoda, Jugol). Raise your bond with each to unlock their goals.
- **Hand-drawn UI.** Panels, tags, buttons, rings, bubbles and bars are now drawn by hand (18 shapes) and loaded as images, with grain matching the bosses.
- **Ring menus.** Lobby, pause, settings and bonds all use one shared ring menu.
- **CRT effect.** A light scanline, corner and screen-bend layer over everything. Turn it off under Settings.
- **Settings.** Music, sound, screen shake and CRT, saved between sessions.
- **Boss reveal.** Each fight opens with a short look at the boss before the rings appear.
- **Fairer rings.** A boss will not reverse a ring that is about to be hit.
- **Smaller boss while you talk,** so you can read the dialogue.
- **Pronouns** now match each boss.
- **Windows download** alongside the browser version.

---

## How it plays

1. The title screen shows once per launch. Press any key to reach the menu: **Tutorial**, **1 Player**, **2 Players**, **3 Players**, **Settings** or **Quit**.
2. In co-op, each player picks a role (**Attack**, **Defend** or **Focus**) with their own keys. With 2 players the unpicked role is shared, and with 3 players the last player gets the role left. A solo player handles all three rings.
3. A fight opens with a short boss reveal, then the rings appear. **One ring is active at a time.** A needle rotates around the ring, and the player presses that ring's key while the needle is inside the target zone.
   - **Attack** hit: damages the boss.
   - **Defend** hit: blocks. Missing a Defend ring hurts you.
   - **Focus** hit: charges a bar. When it is full, a pick screen opens: **big damage**, **shield** or **heal**.
   - Shield comes only from Focus and soaks all damage you take.
4. The boss has no normal attack. Every so often it fires a **special**: a string of 3 or 4 key prompts under a timer. Clear it for big damage to the boss. Fail it and you take damage.
5. Mid-fight, the boss can **reverse a ring's spin** and **swap where the rings sit on screen**. The muscle memory you just built turns against you.
6. **Negotiation.** When the boss is under 30% health and your Focus bar is full, press **Space** to talk. The boss shrinks to make room. Learn what it is like, ask the right questions and win it over. If it fails, the fight goes on.
7. After each win you pick **1 of 3 upgrades**, then the next boss arrives with more health and faster timers.
8. When you die, the run ends. A **wipe transition** leads to the taunt screen, where the tutorial boss speaks a one-liner. Press Enter or Space for **one more time**.
9. Between runs, every death gives **+10 max HP** for all later runs, and the boss **remembers what killed you** and opens the next run with that move.
10. In the **hub** you can talk to the four captives and build bonds. Each has a goal you must reach to move on in their story.
11. On the **10th death** the boss drops the act and reveals that he is the one who trapped you in this loop.

### Balance numbers

| Setting | Value |
| --- | --- |
| Boss HP, first fight | 50 |
| Boss HP growth | +25 per fight (50, 75, 100, 125 ...) |
| Boss HP multiplier, 1 / 2 / 3 players | 1.0 / 1.8 / 2.5 |
| Timer speed-up per fight | x0.92, never faster than 0.55 of the start |
| Negotiation opens | boss under 30% HP |
| Death carry-over | +10 max HP per death |
| Boss reveal | on death 10 |

These live as constants at the top of `scripts/main.gd` (`BOSS_MAX_HP`, `BOSS_HP_GROWTH`, `COOP_BOSS_HP_MULT`, `DIFFICULTY_STEP`, `PACE_MIN`, `REVEAL_DEATHS`).

---

## Controls

Keyboard only.

| Player | Attack ring | Defend ring | Focus ring |
| --- | --- | --- | --- |
| Player 1 | A | S | D |
| Player 2 | J | K | L |
| Player 3 | Left arrow | Down arrow | Right arrow |

| Key | Action |
| --- | --- |
| Up / Down (or W / S) | Move in menus |
| Enter or Space | Confirm, skip text, start the next run |
| Space (in a fight) | Start a negotiation when it is available |
| 1, 2, 3 | Pick the player count in the lobby |
| A / S / D (any player's keys) | Choose on the Focus and upgrade screens |
| Esc | Pause menu. Also pauses the music |
| Esc on the end screen | Back to player selection |

---

## The three themes

| Theme | In the game |
| --- | --- |
| **One more time** | Runs never end in a win, only in a death. The retry prompt, the carry-over HP and the boss who remembers how you died all push you to go again. |
| **Something's off** | The boss reverses a ring's spin, swaps where the rings sit on screen, and fires specials, so rhythm you learned stops working. |
| **Better together** | Local co-op splits the rings between two or three players and scales the boss up to match. The hub's bonds are about the same idea. |

---

## Visual design

The look borrows from **Persona** and **Shin Megami Tensei**: tilted panels, slanted wipes, sharp type and a strict red, white and black base. The UI uses **18 hand-drawn PNG shapes** (panels, tag, boxes, buttons, bubble, rings, bars, needles, star, pip). Every one has a code-drawn fallback, so the game still runs if an image is missing.

| Role | Hex | In `palette.gd` |
| --- | --- | --- |
| Black (panels, outlines) | `#1C1A21` | `INK` |
| Deep black (screen background) | `#120F17` | `DEEP` |
| White (text, edges) | `#F0EBE0` | `PAPER` |
| Red (attack, boss, danger, NPCs) | `#D94F4A` | `RED` |
| Green (defend, health, heal) | `#66C480` | `GREEN` |
| Blue (focus) | `#5E94E0` | `BLUE` |
| Sky (shield) | `#8CCCE6` | `SKY` |

**Boss tints.** Each fight picks a random boss drawing and a random fill color from a pool of hues the UI never uses, so a boss is never mistaken for a button or a ring. The pool is `VIOLET #9E75DB`, `AMBER #EB9442`, `TEAL #52ADA8`, `ORCHID #CC7AC7` and `LIME #ADC25C`. Picks come from shuffled bags, so nothing repeats back to back.

**Boss rendering.** A small `canvas_item` shader draws the boss in layers: a white border, a color fill inside the outline, your ink lines untouched on top, plus grain and a white hit flash. The fill area is found in GDScript by flood-filling a low-resolution copy of the drawing from its edges, and the result is cached per drawing.

**UI grain.** The hand-drawn UI shares the same grain, applied by a shader (`ui_art.gd`), so images and bosses look like one set.

**CRT.** `crt.gd` adds a top layer with scanlines, a slight red/blue split, corner darkening and a gentle screen bend. It can be switched off in Settings.

---

## File structure

```
res://
├── project.godot
├── scenes/
│   └── main.tscn                # the only scene; everything else is built in code
├── assets/
│   ├── boss-1.png ...           # fight bosses (boss-1 and up are looked for)
│   ├── boss-tutorial.png        # tutorial boss, and the one who taunts you after a death
│   ├── oloukik.png              # Oloukik, and the fallback for any missing NPC art
│   ├── npc-1.png ... npc-4.png  # the hub captives
│   ├── ui/                      # the 18 hand-drawn UI shapes
│   ├── battle-theme.ogg         # fights and the tutorial
│   ├── menu-theme.ogg           # title and menu screens
│   ├── taunt-theme.ogg          # the taunt screen after a death
│   └── sfx/                     # optional sound effects, one file per name
└── scripts/
    ├── main.gd                  # fight flow, bosses, tutorial, reveal, wipes, music, pause
    ├── lobby.gd                 # title screen, menu, player count, role selection
    ├── ring.gd                  # one timing ring (needle, target zone, reverse)
    ├── qte_special.gd           # the boss's special: key prompts under a timer
    ├── focus_pick.gd            # big damage / shield / heal pick screen
    ├── upgrade_pick.gd          # pick 1 of 3 upgrades between fights
    ├── negotiate.gd             # the negotiation screen
    ├── negotiate_data.gd        # traits, questions, pronouns per boss
    ├── hub.gd                   # the hub with the four captives
    ├── hub_data.gd              # hub dialogue and NPC data
    ├── bond_goals.gd            # bond goals that gate each captive
    ├── story_data.gd            # story lines
    ├── ring_menu.gd             # shared ring menu (lobby, pause, settings, bonds)
    ├── settings.gd              # music, sound, shake, CRT, saved to disk
    ├── settings_menu.gd         # the settings screen
    ├── save.gd                  # save data
    ├── taunt_panel.gd           # typed-out boss dialogue box
    ├── tip_panel.gd             # tutorial hint boxes
    ├── end_panel.gd             # game over screen
    ├── pause_menu.gd            # Esc menu
    ├── credits.gd               # credits screen
    ├── wipe.gd                  # red / white / black slanted transition
    ├── backdrop.gd              # halftone background and edge bars
    ├── ransom_text.gd           # cut-out lettering for the title
    ├── ui_art.gd                # loads the hand-drawn PNGs, 9-slice, grain shader
    ├── ui_panel.gd              # tilted panel and tag drawing helpers
    ├── crt.gd                   # the CRT layer
    ├── palette.gd               # every color and font in one place
    └── sfx.gd                   # one-shot sound player
```

---

## Setup (Godot 4.x)

1. Install [Godot 4](https://godotengine.org/download).
2. Clone this repository.
3. In Godot choose **Import** and pick `project.godot`.
4. Run the project. The main scene is `scenes/main.tscn`.

There are no plugins, no autoloads and no external libraries. The project uses the **Compatibility** renderer so it also runs in browsers. Window size is 1280 x 720.

To add a boss, drop `boss-N.png` into `assets/`. The game finds it by name and adds it to the random pool. Add its pronoun to `BOSS_GENDER` in `negotiate_data.gd`. To change a captive's art, replace `npc-1.png` to `npc-4.png`.

---

## Exporting

**Windows:** add a Windows Desktop preset, untick *Export With Debug*, set *Export Console Wrapper* to No, and set your icon under *Application, Config, Windows Native Icon*. Set the project name under *Project Settings, Application, Config, Name*.

**Web:**

1. Install the Web export templates and add a **Web** preset (*Project, Export*).
2. **Turn Thread Support off.** itch.io and plain static hosts cannot send the headers a threaded build needs.
3. Export to a folder as **`index.html`**. The file must have exactly that name.
4. Zip the **contents** of the folder so `index.html` sits at the top level of the zip.
5. On itch.io set *Kind of project* to **HTML**, upload the zip, tick **"This file will be played in the browser"** and set the viewport to **1280 x 720**.

Web notes:

- Browser fullscreen takes the **Esc** key, so pausing may not work there.
- The player has to click the game once before it receives key presses.
- The game needs a keyboard, so it does not work on phones.
- Progress is saved in the browser's storage, so clearing site data clears the save.

---

## Known gotchas

- **State survives scene reloads.** Retrying reloads the scene, so run data lives in `static var`s in `main.gd` (deaths, player count, roles, last death cause, boss art and tint, the music player, the mask cache). These reset only when the game closes.
- **The first appearance of each boss builds its fill mask in GDScript.** In a browser this can cause a brief hitch the first time a boss appears. It is cached after that.
- **Pausing.** The game pauses with `get_tree().paused`. The pause menu, the wipe and the music player use `PROCESS_MODE_ALWAYS` so they keep working.
- **Missing art and audio are not errors.** UI shapes fall back to code drawing, NPCs fall back to `oloukik.png`, and missing sounds are skipped.
- **Web build font.** The dialogue font may show missing-glyph boxes for quote marks in the web build, because browsers have no system fonts to borrow. The fix is to add Godot's built-in fallback font to the dialogue font.
- **Hidden file extensions on Windows.** If a character does not show, check the file is `npc-1.png`, not `npc-1.png.png`.
- **No mouse support, by design.** Menus are keyboard only.

---

## Audio files

The game looks for three music tracks in `assets/` and sound effects in `assets/sfx/` (`.ogg`, `.wav` or `.mp3`, tried in that order).

**Sound effect names** (all optional): `block`, `boss_down`, `boss_hit_big`, `charge`, `die`, `focus_full`, `heal`, `key_fail`, `key_ok`, `miss`, `player_hurt`, `reverse`, `select`, `shield_up`, `shuffle`, `special_clear`, `special_fail`, `special_warn`, `strike`, `talk`, `transition_in`, `transition_out`, `upgrade_pick`, `win`.

Per-sound volume tweaks and the random pitch range are at the top of `scripts/sfx.gd`.

---

## Credits

**Team CrossStitch**

- [Tanzeem Ahmed](https://tanzeem-ahmed-sakib.itch.io/): Game Director
- [Fatima Mahzabin](https://itch.io/profile/tonton03): Art Director

**Music** by Jens Vide:

- [Showtime](https://jens-vide.itch.io/showtime)
- [Town Square](https://jens-vide.itch.io/town-square)
- [Tokyo Map](https://jens-vide.itch.io/tokyo-map)

**Sound effects** from [Pixabay](https://pixabay.com/).

**Inspired by** Persona and Shin Megami Tensei (style and music), Hades (storytelling through death) and Balatro (making simple actions feel rewarding).

---

## Roadmap

- [x] Core fight: rings, specials, Focus and upgrade picks
- [x] Endless runs with carry-over HP and a boss who remembers how you died
- [x] Local co-op for 1 to 3 players
- [x] Tutorial boss, taunt screen and the death-ten reveal
- [x] Ring spin reversal and ring position swaps
- [x] Wipe transitions between screens
- [x] Negotiation with ten traits and thirty questions
- [x] Hub with four captives and bond goals
- [x] Hand-drawn UI, ring menus, settings and CRT effect
- [x] Persistent progress and settings
- [x] Windows build
- [ ] Boss art for more bosses, each with its own signature rule
- [ ] Original soundtrack and the full sound effect set
- [ ] Controller support
- [ ] Hit feedback: hit-stop, timing grades
- [ ] Accessibility: wider timing option, shape-coded rings, rebindable keys
- [ ] Dungeon exploration between fights, inspired by Persona and Darkest Dungeon

---

## Contact

- itch.io: https://tanzeem-ahmed-sakib.itch.io/
- Email: tasakib69@gmail.com
