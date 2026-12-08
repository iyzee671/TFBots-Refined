# Navigation and route intelligence

Navigation is a first-class part of TFBots Refined. The project must improve both **where a bot chooses to go** and **how it moves while getting there**.

## 1. Three separate layers

### Strategic destination selection
Decide what the bot is trying to accomplish: attack the enemy objective, defend a point, regroup, flank, retreat, escort a carrier, or support a teammate.

### Route planning
Choose a connected sequence of nav areas and transitions between the bot's current area and its destination. This is where map knowledge, route preference, danger, and team tactics belong.

### Locomotion and combat movement
Traverse the selected route using bunnyhops, jumps, strafes, class-specific movement, and temporary combat maneuvers. These systems must not silently replace the strategic goal.

## 2. Doublecross: sewer route is reachable, but not deliberately selected

**Updated in-game observation:** on ctf_doublecross, bots normally approach the enemy intel from the front/bridge side. They do reach the sewer route if they are knocked down beneath the bridge onto the lower railway area. From that lower position, they can continue through the sewer toward the intel.

This is important evidence:

- The sewer nav areas and at least the downstream route from the lower railway area are probably present and traversable.
- The problem is likely at or before the transition from the upper bridge/front approach to the lower railway/sewer approach, or in the strategic route decision that would cause the bot to take that transition.
- It is no longer appropriate to treat the entire sewer corridor as simply missing or disconnected.

We still need to distinguish several possibilities:

1. **Missing upper-to-lower connection:** the nav mesh may not contain a valid link from the upper approach down to the lower railway area.
2. **Drop-height rejection:** a downward transition may be physically possible but excluded by the bot path cost because it exceeds the bot's accepted death-drop height.
3. **Route cost:** a valid upper-to-lower path may exist, but the sewer route may be more expensive than the front entrance because of distance, danger, or route preferences.
4. **Goal selection:** native strategic logic may request a front-side approach or fail to consider a lower-level approach as a useful route to the intel.
5. **Path execution/repathing:** the transition may be selected but the bot may fail to execute it, or repeatedly replan before reaching it.

The fact that a bot can proceed through the sewers after being knocked down is a useful diagnostic control. We should compare pathfinding from two starting states: (a) the normal upper bridge approach and (b) the lower railway position where sewer use is already observed. Determine the reachable route and cost from each state before changing the mesh or introducing a forced detour.

Do not add an unconditional sewer waypoint yet. The desired fix is to make the lower route a valid, intentional tactical option while retaining the front entrance when it is actually the better choice.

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
