# Development roadmap

The central goal is player-like TF2 bots: they should make sensible strategic route choices, traverse those routes with class-aware movement, and communicate with their team. Navigation and locomotion are equally foundational; class tricks come after the shared systems.

## 0.1 — Foundation

- [x] Establish the SourceMod project structure.
- [x] Add a minimal plugin entry point and configuration ConVars.
- [x] Add bot-only command processing.
- [x] Add a status command and debug output.
- [x] Add an opt-in experimental straight-projectile awareness prototype.
- [x] Compile against SourceMod 1.12 in GitHub Actions.
- [ ] Create an in-game baseline test map/server checklist.

## 0.2 — Navigation diagnostics and mesh audit

- [ ] Determine how to inspect TF2 nav areas and connections through supported SourceMod or optional native APIs.
- [ ] Add read-only nav mesh diagnostics: area count, nearby area, connectivity, attributes, and transition details.
- [ ] Add route inspection from a bot's current area to a requested objective/anchor.
- [ ] Compare candidate path lengths and computed costs.
- [ ] Add path visualization and debug output for the route actually selected.
- [ ] Establish a reproducible ctf_doublecross test for the sewer-to-intel route.
- [ ] Identify and correct missing nav coverage, broken connections, invalid restrictions, or unreachable transitions where the map mesh is responsible.
- [ ] Keep original .nav files backed up before edits.

## 0.3 — Route intelligence

- [ ] Define validated map-specific route profiles and named route corridors.
- [ ] Add stable map anchors that do not depend solely on fragile nav-area IDs.
- [ ] Add tactical route scoring for distance, danger, sentries, congestion, class capability, and objective state.
- [ ] Let different classes prefer different valid routes.
- [ ] Make intelligence carriers account for route risk.
- [ ] Add route commitment, cooldowns, and meaningful repath conditions to prevent oscillation.
- [ ] Support temporary tactical waypoints and resume the original strategic goal afterward.
- [ ] Preserve native TF2 objective and path-following behavior when Refined routing is disabled.

## 0.4 — Movement controller

- [ ] Add persistent per-bot movement state.
- [ ] Add a single movement arbiter so modules cannot overwrite each other's forward/side/jump commands.
- [ ] Add short-lived movement actions with priorities, expiry times, and release conditions.
- [ ] Preserve native bot path-following when no Refined maneuver is active.
- [ ] Add debug reporting for active movement mode and action decisions.
- [ ] Test movement with mixed-class bot groups.

## 0.5 — Bunnyhop and air control

- [ ] Implement bot-only auto-hop input timing.
- [ ] Track jump release, ground contact, and airborne transitions.
- [ ] Preserve available Scout double-jump/air-dash input.
- [ ] Handle ladders, water, trigger pushes, and other exceptions.
- [ ] Test against the server's existing movement and bunnyhop settings.
- [ ] Evaluate speed-cap handling separately from auto-hop timing.
- [ ] Do not ship an engine memory patch as part of the default plugin behavior.

## 0.6 — Class-specific combat movement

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

## 0.7 — Voice command system

- [ ] Add an event-driven voice command dispatcher.
- [ ] Add per-bot cooldowns and team-wide duplicate suppression.
- [ ] Add contextual Medic calls.
- [ ] Add credible Spy/incoming threat callouts.
- [ ] Add thanks, positive/negative reactions, and responses to teammate commands.
- [ ] Add debug reasons for voice command selection.
- [ ] Do not run repetitive idle chatter by default.

## 0.8 — Social behavior

- [ ] React to teammates and nearby voice commands.
- [ ] Turn toward the player or teammate being addressed.
- [ ] Move toward a teammate requesting help when safe and appropriate.
- [ ] Add safe, context-dependent taunts and celebrations.
- [ ] Avoid multiple bots repeating the same response to one event.

## 0.9 — Rare event-driven chat dialogue

- [ ] Keep ordinary idle chat out of scope.
- [ ] Add a separate opt-in event dialogue system.
- [ ] Add small, scripted exchanges for exceptional moments (for example rage, unusual kill sequences, or a clutch play).
- [ ] Add strict global and per-bot cooldowns.
- [ ] Limit the number of participants and messages in one exchange.
- [ ] Ensure all chat can be disabled independently from voice commands.

## 1.0 — Broader combat and teamwork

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
5. It does not create persistent route oscillation, movement conflicts, or measurable server frame-time spikes.
6. Its limitations, dependencies, and configuration are documented.
