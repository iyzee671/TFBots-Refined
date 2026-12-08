# TFBots Refined

A modular, server-side **Team Fortress 2 bot improvement project** built on SourceMod.

The goal is to make TF2's existing bots move and behave more like experienced players, while preserving the original bot system: class logic, game-mode behavior, and Valve's NextBot navigation remain in control unless a specific Refined feature is enabled.

> **Project status: early development.** The current codebase is a compilable SourceMod foundation with an experimental projectile-threat prototype. The main development priority is a class-aware movement controller; in-game behavior has not yet been validated.

## Priorities

1. **Movement first:** bunnyhop timing, coherent strafing, class-specific movement, and combat positioning.
2. **Class behavior:** Scout double-jumps and close-range dueling; Heavy pre-revving and peeking around corners; later class-specific movement for the other classes.
3. **Voice commands:** event-driven use of TF2's built-in voice menus, with cooldowns and context checks.
4. **Social behavior:** respond to teammates, coordinate, acknowledge, and react to notable events.
5. **Rare chat dialogues:** no idle bot chat. Only optional, short, event-triggered exchanges such as a dramatic kill streak, suspicious-looking play, or a rage moment.

## Project approach

TFBots Refined augments the user commands of the built-in bots. It should not replace their pathfinding or continuously fight the native bot's strategic navigation.

Behavior modules will make short-lived proposals to one movement controller. A single arbiter resolves conflicts between survival, class-specific combat maneuvers, obstacle handling, and traversal. State is tracked per bot, while expensive decisions are rate-limited instead of recomputed from scratch every command tick.

See [docs/DESIGN.md](docs/DESIGN.md) for movement and social design details, and [docs/ROADMAP.md](docs/ROADMAP.md) for development stages.

## Current prototype

### Experimental projectile awareness

The initial prototype can estimate the closest approach of selected straight-moving hostile projectiles and briefly alter a bot's lateral movement. It currently recognizes:

- tf_projectile_rocket
- tf_projectile_sentryrocket
- tf_projectile_energy_ball

This experiment is **disabled by default** and is not the central movement architecture. It does not yet model gravity, bouncing projectiles, splash damage, cover, or every projectile type.

### Diagnostics

- sm_tfbr_status prints plugin state and the current bot roster.
- Server-side debug logging can be enabled through a ConVar.

## Requirements

- Team Fortress 2
- SourceMod 1.12 or newer
- The standard SourceMod sdktools include/extension (distributed with SourceMod)

The current prototype does not require TF2Items or TF2Attributes. Deeper movement support may have optional dependencies where engine-level changes are necessary; these will be documented before use.

## Installation

1. Compile sourcemod/addons/scripting/tfbots_refined.sp with the SourceMod compiler (spcomp).
2. Place the resulting tfbots_refined.smx in tf/addons/sourcemod/plugins/.
3. Start or change the map, then configure the plugin in tf/cfg/sourcemod/tfbots_refined.cfg.

The plugin creates its configuration file automatically after its first load.

## Current ConVars

| ConVar | Default | Description |
| --- | ---: | --- |
| tfbr_enabled | 1 | Master enable switch. |
| tfbr_projectile_dodge | 0 | Enables the experimental projectile-dodging prototype. |
| tfbr_dodge_horizon | 0.65 | Maximum time, in seconds, to predict a projectile's closest approach. |
| tfbr_dodge_radius | 88 | Distance, in game units, at which a predicted pass is considered a threat. |
| tfbr_dodge_strength | 350 | Side-movement input while dodging. |
| tfbr_dodge_duration | 0.20 | Duration of one evasive movement response, in seconds. |
| tfbr_scan_interval | 0.08 | Minimum time between projectile scans for each bot. |
| tfbr_debug | 0 | Prints diagnostic messages to the server console. |

## Building

See [docs/BUILDING.md](docs/BUILDING.md). GitHub Actions compiles the main plugin against SourceMod 1.12 when relevant source files change.

## Design boundaries

- Refined features should affect fake clients only unless explicitly documented otherwise.
- Native TF2 navigation and objectives remain authoritative.
- No arbitrary velocity injection to fake skill.
- Any global engine physics patch must be explicit, optional, platform-validated, and separately documented.
- Normal bot chat is disabled by design. Rare event dialogue is a separate optional feature.
- No hard-coded binary offsets or gamedata detours unless a feature cannot reasonably be implemented through supported SourceMod interfaces.

## License

A license has not been selected yet. Until one is added, all rights remain with the author; please do not assume the code is available under an open-source license.
