# Development roadmap

This roadmap describes the intended direction. Items are not promises of release dates.

## 0.1 — Foundation and first experiment

- [x] Establish the SourceMod project structure.
- [x] Add a minimal plugin entry point and configuration ConVars.
- [x] Add bot-only command processing.
- [x] Add an opt-in straight-projectile awareness prototype.
- [x] Add a status command and debug output.
- [x] Compile against the project's minimum supported SourceMod version (SourceMod 1.12 CI build).
- [ ] Validate on a local TF2 server with different bot counts and map types.
- [ ] Measure scan cost under load.

## 0.2 — Perception

- [ ] Build a shared, time-bounded perception snapshot for each bot.
- [ ] Add consistent threat ownership and team classification.
- [ ] Add damage-source memory and recent-attacker tracking.
- [ ] Add projectile support incrementally (arrows, flares, grenades, stickies).
- [ ] Account for projectile gravity, explosive radius, and line-of-sight where practical.
- [ ] Add debug visualization or concise diagnostic output for detected threats.

## 0.3 — Movement and combat decisions

- [ ] Choose evasive directions using hull traces and nearby geometry.
- [ ] Avoid repeatedly selecting blocked movement directions.
- [ ] Add class-aware movement policies.
- [ ] Improve target selection and combat spacing without fighting the native bot intention system.
- [ ] Add configurable reaction delay and skill variation.

## 0.4 — Team play and objectives

- [ ] Improve objective awareness for control points, payload, and CTF.
- [ ] Improve Medic healing-target decisions and survival priorities.
- [ ] Improve Engineer building support and maintenance.
- [ ] Improve team composition and class selection where the game exposes safe control points.
- [ ] Test behavior across official game modes.

## 0.5 — Profiles and extensibility

- [ ] Add per-server and per-bot behavior profiles.
- [ ] Expose stable forwards for optional submodules.
- [ ] Add per-feature ConVars and sensible defaults.
- [ ] Document extension points and compatibility expectations.

## Release quality gates

A feature should not be considered stable until:

1. It only affects bots and can be disabled independently.
2. Missing entity properties or unsupported conditions fail safely.
3. It is tested with multiple bot counts and more than one map.
4. It does not create recurring server errors or measurable frame-time spikes.
5. Its limitations and relevant ConVars are documented.
