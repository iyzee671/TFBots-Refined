# TFBots Refined

A modular, server-side **Team Fortress 2 bot improvement project** built on SourceMod.

TFBots Refined aims to make the game's existing bots more observant, competent, and believable while preserving the original TF2 bot system: class logic, game-mode behavior, and Valve's NextBot navigation remain in control unless a specific Refined feature is enabled.

> **Project status: early development.** The current prototype contains an optional, experimental projectile-dodging feature. It has not yet been validated across maps, classes, and server configurations.

## Goals

- Improve the behavior of existing TF2 bots instead of replacing them with a separate bot framework.
- Make decisions from observable game state: nearby players, projectiles, objectives, health, and map context.
- Keep behavior modular so features can be enabled, tuned, tested, and disabled independently.
- Avoid expensive per-tick scans and unnecessary server commands.
- Preserve normal human-player behavior: Refined features should only affect fake clients.
- Prefer conservative behavior that fails safely when required entity data is unavailable.

## Current prototype

### Projectile awareness (experimental)

The first prototype checks the paths of selected straight-moving hostile projectiles and estimates whether one is likely to pass close to a bot. When enabled, it briefly adds a lateral movement input to help the bot evade.

Currently considered projectile classes:

- `tf_projectile_rocket`
- `tf_projectile_sentryrocket`
- `tf_projectile_energy_ball`

This is deliberately a narrow first step. It does **not** yet model gravity, bouncing projectiles, splash damage, cover, or every projectile type. The feature is disabled by default until it has been tested in-game.

### Diagnostics

- `sm_tfbr_status` prints plugin state and the current bot roster.
- Optional server-side debug logging can be enabled through a ConVar.

## Requirements

- Team Fortress 2
- SourceMod 1.11 or newer
- The standard SourceMod `sdktools` include/extension (distributed with SourceMod)

No TF2Items, TF2Attributes, or other third-party extension is required by the current prototype.

## Installation

1. Compile `sourcemod/addons/scripting/tfbots_refined.sp` with the SourceMod compiler (`spcomp`).
2. Place the resulting `tfbots_refined.smx` in `tf/addons/sourcemod/plugins/`.
3. Start or change the map, then configure the plugin in `tf/cfg/sourcemod/tfbots_refined.cfg`.

The plugin creates its configuration file automatically after its first load.

## ConVars

| ConVar | Default | Description |
| --- | ---: | --- |
| `tfbr_enabled` | `1` | Master enable switch. |
| `tfbr_projectile_dodge` | `0` | Enables the experimental projectile-dodging prototype. |
| `tfbr_dodge_horizon` | `0.65` | Maximum time, in seconds, to predict a projectile's closest approach. |
| `tfbr_dodge_radius` | `88` | Distance, in game units, at which a predicted pass is considered a threat. |
| `tfbr_dodge_strength` | `350` | Side-movement input while dodging. |
| `tfbr_dodge_duration` | `0.20` | Duration of one evasive movement response, in seconds. |
| `tfbr_scan_interval` | `0.08` | Minimum time between projectile scans for each bot. |
| `tfbr_debug` | `0` | Prints diagnostic messages to the server console. |

The projectile feature is opt-in. Start with a low bot count and enable `tfbr_debug` while testing.

## Commands

| Command | Access | Description |
| --- | --- | --- |
| `sm_tfbr_status` | Console / chat command | Prints plugin state and lists connected bots. |

## Development roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md) for planned systems and their status.

## Design boundaries

TFBots Refined is intended to augment the built-in bots, not silently take ownership of them. The project will avoid hard-coded binary offsets and gamedata detours unless a feature cannot reasonably be implemented through supported SourceMod interfaces. Any future low-level integration must be isolated, version-checked, and optional.

## License

A license has not been selected yet. Until one is added, all rights remain with the author; please do not assume the code is available under an open-source license.
