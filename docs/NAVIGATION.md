# Navigation and route intelligence

Navigation is a first-class part of TFBots Refined. The project must improve both **where a bot chooses to go** and **how it moves while getting there**.

## 1. Three separate layers

### Strategic destination selection
Decide what the bot is trying to accomplish: attack the enemy objective, defend a point, regroup, flank, retreat, escort a carrier, or support a teammate.

### Route planning
Choose a connected sequence of nav areas and transitions between the bot's current area and its destination. This is where map knowledge, route preference, danger, and team tactics belong.

### Locomotion and combat movement
Traverse the selected route using bunnyhops, jumps, strafes, class-specific movement, and temporary combat maneuvers. These systems must not silently replace the strategic goal.

## 2. Why the Doublecross sewer issue matters

The reported behavior is that bots attacking the enemy intel on ctf_doublecross repeatedly use the front entrance and do not take the sewer route.

We should not immediately hard-code "use sewer." First determine why the route is not selected.

Possible causes:

1. **Missing nav areas:** part of the sewer or its entrance was never covered by the map's navigation mesh.
2. **Disconnected areas:** the sewer entrance, tunnel, exit, or intel room are represented, but the adjacent-area connections do not form a continuous path.
3. **Unreachable transition:** a connection exists but is rejected because of jump height, drop height, gap, or locomotion constraints.
4. **Wrong team or map attributes:** a nav area or connection has a restriction or an incorrect map annotation.
5. **Route cost:** the sewer route is valid but has a greater computed cost because of distance, danger, or other preferences.
6. **Goal selection:** the bot is not actually planning toward the intended intel destination, or a strategic behavior keeps requesting a front-side approach.
7. **Path execution:** the route is selected but the bot fails to traverse one of its transitions or repeatedly replans.

These causes require different fixes. Route preferences cannot repair a disconnected mesh, and movement tweaks cannot solve a destination-selection problem.

## 3. Diagnostics before route changes

For each affected map, the navigation tools should help answer:

- Does the current nav mesh contain areas covering the full sewer route?
- Is there a connected path from the attacking team's approach to the enemy intel through the sewers?
- Are the connections bidirectional where expected?
- Which transitions require a jump or drop?
- Does the nav mesh mark any area or transition as blocked, restricted, or team-specific?
- Can a route be computed through the front entrance and through the sewer, and what are their lengths and costs?
- Which route did the bot actually choose?
- Does the bot reach the expected intermediate areas, or does it fail at a specific connection?

The first tool milestone should be a read-only navigation audit and path visualization, not an automatic mesh rewrite.

A useful in-game debugging workflow can use the engine's nav editing and path display commands. Map testing should preserve a copy of the original .nav file before editing.

## 4. Map route profiles

Once the mesh is validated, TFBots Refined can add small, explicit map-specific route profiles.

A profile should describe named route corridors using stable navigation references or saved anchor positions, not fragile assumptions about area IDs. Example conceptual route names for ctf_doublecross:

- front: the standard bridge/front approach
- sewer: the lower tunnel approach into the intel area

Each route profile may contain:

- Start and end anchors.
- Ordered corridor anchors or nav-area references.
- Team applicability.
- Class or role applicability.
- Whether the route is suitable while carrying the intelligence.
- A base preference or cost multiplier.
- Conditions that temporarily make the route unavailable.
- Debug labels for route selection and route failure.

The profile should validate its anchors against the loaded map and nav mesh. If a route cannot be validated, it is disabled with a diagnostic message; it must not make bots walk toward invalid or stale positions.

## 5. Context-aware route choice

Bots should not all use the same path every time. The route planner should compare valid alternatives and consider:

- Estimated travel distance and time.
- Enemy visibility and recent combat around the route.
- Sentry and other building danger.
- Friendly congestion and teammate positions.
- Whether the bot is carrying the intelligence.
- The bot's class and movement capabilities.
- Whether a route requires a jump, drop, or other class-specific traversal.
- Whether the route is blocked or recently caused a stuck/repath event.
- The current tactical role: direct attack, flank, defend, retreat, or regroup.

Examples:

- A Scout may favor a quick flank or sewer route to reach close range from an unexpected angle.
- A Heavy may prefer a safe route that reaches cover before an engagement, rather than a narrow route that exposes him early.
- An intelligence carrier may avoid a risky shortcut if it is likely to cause a drop or death.
- A route under active sentry fire should become less attractive even if it is shorter.

Route diversity must be tactical, not random. Bots should not switch routes every few seconds or abandon a nearly completed route without a meaningful reason.

## 6. Integration with TF2's native navigation

The public Source SDK's TF2 bot code defines a CTFBotPathCost used by nav-area path construction. It already rejects areas that are not traversable, checks height and drop limits, uses route-type preferences, considers combat and sentry danger for safer routes, and applies a function-based nav cost to areas that support it.

Relevant upstream references:

- Valve Source SDK: [tf_bot.h — CTFBotPathCost](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/tf/bot/tf_bot.h)
- Valve Source SDK: [TF nav mesh implementation](https://github.com/ValveSoftware/source-sdk-2013/tree/master/src/game/server/tf/nav_mesh)
- Valve Source SDK: [base nav mesh implementation](https://github.com/ValveSoftware/source-sdk-2013/tree/master/src/game/server)

This is useful because it shows that route choice is already cost-based. However, SourceMod's normal player-command hook does not expose a supported direct setter for the built-in bot's internal nav-area path cost or current path.

Therefore, implementation options must be evaluated rather than assumed:

1. **Fix the map nav mesh:** correct missing coverage, connections, attributes, and transitions. This is the preferred fix when the mesh is wrong.
2. **Map-specific route goals:** direct a bot toward a validated intermediate route anchor when a tactical behavior selects a flank. This must preserve and later resume the native strategic destination.
3. **Navigation API integration:** evaluate a maintained SourceMod extension or a small optional native bridge that exposes TF2 nav areas and route inspection.
4. **Native path-cost integration:** only if needed, use a version-checked, platform-specific detour or gamedata integration to add route costs to the built-in bot's path-cost calculation. Keep this optional and isolated.

The project should not adopt a separate bot framework just to obtain navmesh access. NavBot is a separate Source engine bot implementation; its navigation code can inform research, but it is not automatically a compatible dependency for controlling Valve's existing TFBots.

## 7. Route action and movement arbitration

The route planner owns strategic route preference. The movement controller owns short-term traversal.

A class-specific movement behavior may request a temporary tactical waypoint, such as a Scout flanking position or a Heavy's covered corner. It must include:

- A reason for the detour.
- A target anchor validated against the current map.
- A priority and expiry time.
- A cancellation condition.
- The original strategic goal to resume afterward.

Emergency dodging must not permanently reset the bot's route. Bunnyhopping should improve traversal of the current route, not invent new destinations.

## 8. Testing and acceptance criteria

For ctf_doublecross, test both teams and multiple classes.

A route improvement is accepted only when:

1. The sewer corridor exists and is confirmed connected from the attacking side to the intended intel approach.
2. The route can be traversed without teleporting or forcing impossible movement.
3. Bots can choose both front and sewer routes when conditions justify them.
4. Route selection is stable and does not oscillate.
5. The bot resumes its intended objective after a tactical detour.
6. Carrying the intelligence and class-specific movement capabilities are handled correctly.
7. Native path-following remains functional when the Refined route layer is disabled.

Compilation alone is not evidence that a map route works. Record the map, team, class, current and destination areas, selected route, route cost, and any failed transition in in-game testing.
