# Behavior design

TFBots Refined should make TF2's existing bots move and behave more like experienced players. The first priority is not more damage or better aim: it is **movement that understands the class, current weapon, target, terrain, and fight**.

This document is the design baseline for the next implementation steps.

## 1. Core architecture

### Preserve the native bot

TF2 already has a bot framework with its own intention system, locomotion, navigation, class logic, and objective handling. Refined should augment it rather than replace all of it.

The initial implementation target is a **command-layer controller**:

1. Observe each managed fake client and its current situation.
2. Let behavior modules propose short-lived movement actions.
3. Resolve conflicts through one movement arbiter.
4. Apply the winning action to the bot's user command.
5. Let the game's normal movement and collision code process the result.

The native bot continues to own strategic navigation and game-mode objectives. Refined should not continuously fight its path-following by issuing unrelated destinations or teleports.

### Per-bot state, not per-tick decision making

Keep persistent state per bot: current movement mode, target, jump state, strafe direction, action expiry, cooldowns, and recent observations.

Expensive decisions should run at a controlled interval. The per-command hook should primarily apply already-selected inputs and handle timing-sensitive transitions such as jump release and landing.

### Movement arbitration

Suggested priority, highest first:

1. Emergency survival: escape an imminent lethal threat or dangerous area.
2. Class-specific combat maneuver: Scout close-range orbit, Heavy corner peek, and later class abilities.
3. Local movement correction: obstacle avoidance and getting unstuck.
4. Traversal enhancement: bunnyhop and ordinary route-following assistance.
5. Native bot command: leave unchanged when Refined has no active action.

A behavior must have an expiry and a clear release condition. No module should permanently own forward/side movement or jump.

## 2. Movement system — first priority

### Bunnyhopping

Bots should use the same movement rules as the server's players, not receive arbitrary speed boosts from a scripted velocity injection.

Separate two different capabilities:

- **Auto-hop timing:** manage jump-button release and re-press timing so a bot jumps again as soon as it lands.
- **Speed preservation:** whether the game permits bunnyhopping to retain speed above the normal running cap.

The first can be explored through user-command input. The second may require an engine movement patch. A public TF2 bunnyhop implementation uses SourceScramble memory patches in CTFGameMovement, which is a materially different and more invasive mechanism than editing a bot's user command. It must not be silently enabled for every player as a side effect of a bot plugin.

Requirements:

- Only Refined-managed bots receive automated input.
- Respect server movement settings and existing bunnyhop plugins.
- Track jump-release state explicitly.
- Do not consume a Scout's available air-dash/double-jump input by mistake.
- Detect ground contact, water, ladders, trigger pushes, and other cases where repeated jumping is inappropriate.
- Never add raw velocity just to make a hop look faster.

### Scout — close-range duelist

The Scout should close distance aggressively when its loadout and target make that sensible, then use movement to make tracking difficult and create close-range scattergun opportunities.

Target behavior:

- Approach using short, angled bursts rather than running directly at the enemy.
- Use lateral strafes and direction changes while fighting at close range.
- Bunnyhop during traversal when the route and landing surface allow it.
- Use the second jump deliberately: dodge an opponent's tracking, correct a bad landing, cross a threat lane, or maintain pressure—not automatically at the first possible frame.
- Prefer close-range scattergun engagements when equipped, but do not blindly charge into a Heavy, sentry, or multiple enemies.
- Reposition when the target turns to track the Scout; avoid repetitive left-right timing that a human can easily predict.

For hitscan weapons, the goal is to break the opponent's aim tracking before the shot. A projectile already fired is a different problem and needs projectile prediction. Do not treat the two as the same dodge system.

Preferred engagement distances should be tunable and weapon-aware rather than fixed for every Scout loadout.

### Heavy — pre-rev and corner fighting

The Heavy should use cover and weapon spin-up as part of the movement plan.

Target behavior:

1. Approach a corner or other cover without unnecessarily exposing the full body.
2. When an enemy is known or strongly expected beyond the corner, begin revving the Minigun while still protected.
3. Wait until the weapon is ready to fire.
4. Strafe or step out far enough to obtain line of sight and engage.
5. Break line of sight again when retreating, or when survival requires disengagement.

The Heavy should not simply hold rev while walking in the open. Revved movement is slower and makes its commitment obvious. Corner detection, visibility checks, weapon state, and enemy proximity must all agree before a peek is attempted.

### Other class movement profiles

These follow after the shared controller and the first two profiles are proven:

- **Soldier:** use rocket jumps for reachable routes and deliberate bombing opportunities; avoid wasteful self-damage.
- **Demoman:** use explosive jumps and shield charges when the loadout and situation support them.
- **Pyro:** close distance while managing projectile threats and airblast opportunities.
- **Medic:** maintain a useful heal tether, move with the patient, avoid standing in the same sightline, and retreat before being isolated.
- **Sniper:** relocate after revealing shots, use cover, and avoid needless movement while a shot is being prepared.
- **Engineer:** move between buildings, ammunition, team needs, and safe repair positions.
- **Spy:** approach using cover and timing, avoid obvious frontal routes, and disengage after a failed approach.

These are design targets, not implemented features.

## 3. Voice commands and social behavior

Voice commands should be a real communication layer, not random noise.

TF2's voicemenu command exposes three built-in voice menus. The current known command mapping is:

| Command | Voice response |
|---|---|
| voicemenu 0 0 | Medic! |
| voicemenu 0 1 | Thanks! |
| voicemenu 0 2 | Go! Go! Go! |
| voicemenu 0 3 | Move up! |
| voicemenu 0 4 / 0 5 | Go left! / Go right! |
| voicemenu 0 6 / 0 7 | Yes! / No! |
| voicemenu 1 0 | Incoming! |
| voicemenu 1 1 | Spy! |
| voicemenu 1 2 | Sentry ahead! |
| voicemenu 1 3–1 5 | Teleporter / Dispenser / Sentry here |
| voicemenu 1 6 / 1 7 | Activate charge! / ÜberCharge ready |
| voicemenu 2 0 | Help! |
| voicemenu 2 1–2 7 | Battle cry, Cheers, Jeers, Positive, Negative, Nice shot, Good job |

The voice dispatcher should select a command from a meaningful event and context:

- Call Medic based on actual health, nearby support, recent damage, and a per-bot cooldown.
- Call Spy only when a Spy is actually perceived or there is credible evidence.
- Call Incoming when a threat is approaching an ally or objective.
- Thank a Medic or teammate after a meaningful assist or save.
- Respond to a teammate's voice command when the bot can act on it.
- Use positive/negative reactions after notable combat or objective events.

Voice scheduling should include per-bot cooldowns, team-wide duplicate suppression, context checks, and small randomized delays. Do not give every bot the same voice line at the same moment.

### Chat policy

Normal bot chat is out of scope. Bots should not continuously type, narrate their actions, or imitate human conversations while idling.

A separate, optional event-dialogue system may produce rare short exchanges for exceptional moments, for example:

- A player repeatedly accusing another player of cheating or an unusually suspicious-looking sequence of kills.
- A dramatic streak, humiliation, or repeated deaths that prompts a brief "rage" exchange.
- An unusually good shot, airshot, or clutch play.
- A teammate saving the bot or a team-wide objective turning point.

These are scripted contextual reactions, not a general chat AI and not a claim that the project can reliably detect cheating. A dialogue should involve at most a small number of bots, have a clear trigger, respect global and per-bot cooldowns, and stop if normal server activity makes it disruptive. It should be possible to disable all bot chat while leaving voice commands enabled.

### Other social behaviors

The social layer can later coordinate non-chat actions:

- Acknowledge and respond to nearby teammates' voice commands.
- Look toward the player or teammate being addressed.
- Move toward a Medic or a teammate requesting help when appropriate.
- Thank teammates after a save or healing.
- Taunt or celebrate only when safe and contextually appropriate.
- Avoid duplicate responses when several bots witness the same event.

## 4. Testing approach

Movement changes need real server testing; compilation is not enough.

For each feature, test:

- Multiple bots of the same class and mixed-class groups.
- Open ground, tight corridors, corners, ramps, stairs, and uneven floors.
- Target moving toward, away from, and around the bot.
- The bot being targeted by a hitscan weapon versus a projectile weapon.
- Native navigation continuing to make progress while a local maneuver is active.
- Respawn, class changes, weapon changes, death, and round transitions.
- Interactions with any server-side bunnyhop or movement plugins.

Useful debug output should report the current movement mode, selected target, action expiry, jump/air-dash state, and why an action was accepted or rejected.

A feature is not stable until it behaves correctly in-game, can be independently disabled, and does not create persistent movement conflicts or server performance problems.
