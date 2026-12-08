# Development roadmap

The central goal is player-like TF2 bot movement and social behavior. The roadmap is ordered by dependency: a reliable movement controller comes before a larger collection of class tricks.

## 0.1 — Foundation

- [x] Establish the SourceMod project structure.
- [x] Add a minimal plugin entry point and configuration ConVars.
- [x] Add bot-only command processing.
- [x] Add a status command and debug output.
- [x] Add an opt-in experimental straight-projectile awareness prototype.
- [x] Compile against SourceMod 1.12 in GitHub Actions.
- [ ] Create an in-game baseline test map/server checklist.

## 0.2 — Movement controller (first major milestone)

- [ ] Add persistent per-bot movement state.
- [ ] Add a single movement arbiter so modules cannot overwrite each other's forward/side/jump commands.
- [ ] Add short-lived movement actions with expiry and release conditions.
- [ ] Preserve native bot path-following when no Refined maneuver is active.
- [ ] Add debug reporting for active movement mode and action decisions.
- [ ] Test movement with mixed-class bot groups.

## 0.3 — Bunnyhop and air control

- [ ] Implement bot-only auto-hop input timing.
- [ ] Track jump release, ground contact, and airborne transitions.
- [ ] Preserve available Scout double-jump/air-dash input.
- [ ] Handle ladders, water, trigger pushes, and other exceptions.
- [ ] Test against the server's existing movement and bunnyhop settings.
- [ ] Evaluate speed-cap handling separately from auto-hop timing.
- [ ] Do not ship an engine memory patch as part of the default plugin behavior.

## 0.4 — Class-specific combat movement

### Scout
- [ ] Close distance based on loadout and target danger.
- [ ] Add close-range strafing and non-periodic direction changes.
- [ ] Use double-jumps deliberately for dodging, approach corrections, and pressure.
- [ ] Tune meatshot-range positioning by weapon and live testing.

### Heavy
- [ ] Detect cover and corners using available spatial traces.
- [ ] Add Minigun pre-rev while protected.
- [ ] Peek only when the weapon is ready and target visibility is established.
- [ ] Break line of sight to retreat when survival requires it.

### Other classes
- [ ] Soldier rocket-jump route and bombing behavior.
- [ ] Demoman explosive-jump and charge movement.
- [ ] Pyro close-range and airblast positioning.
- [ ] Medic patient-following and evasive support movement.
- [ ] Sniper cover usage and post-shot relocation.
- [ ] Engineer building-aware positioning.
- [ ] Spy cover-aware approach and disengagement.

## 0.5 — Voice command system

- [ ] Add an event-driven voice command dispatcher.
- [ ] Add per-bot cooldowns and team-wide duplicate suppression.
- [ ] Add contextual Medic calls.
- [ ] Add credible Spy/incoming threat callouts.
- [ ] Add thanks, positive/negative reactions, and responses to teammate commands.
- [ ] Add debug reasons for voice command selection.
- [ ] Do not run repetitive idle chatter by default.

## 0.6 — Social behavior

- [ ] React to teammates and nearby voice commands.
- [ ] Turn toward the player or teammate being addressed.
- [ ] Move toward a teammate requesting help when safe and appropriate.
- [ ] Add safe, context-dependent taunts and celebrations.
- [ ] Avoid multiple bots repeating the same response to one event.

## 0.7 — Rare event-driven chat dialogue

- [ ] Keep ordinary idle chat out of scope.
- [ ] Add a separate opt-in event dialogue system.
- [ ] Add small, scripted exchanges for exceptional moments (for example rage, unusual kill sequences, or a clutch play).
- [ ] Add strict global and per-bot cooldowns.
- [ ] Limit the number of participants and messages in one exchange.
- [ ] Ensure all chat can be disabled independently from voice commands.

## 0.8 — Broader combat and teamwork

- [ ] Improve target selection and combat spacing without replacing native class AI.
- [ ] Improve Medic healing-target decisions.
- [ ] Improve Engineer building support and maintenance.
- [ ] Improve objective awareness for control points, payload, and CTF.
- [ ] Add profiles for different proficiency, reaction delay, and aggression.
- [ ] Expose stable forwards for optional submodules.

## Release quality gates

A feature should not be considered stable until:

1. It only affects bots and can be disabled independently.
2. It preserves native navigation and objective behavior.
3. It fails safely when required entity data is unavailable.
4. It is tested in-game across classes, maps, and bot counts.
5. It does not create persistent command conflicts or measurable server frame-time spikes.
6. Its limitations, dependencies, and configuration are documented.
