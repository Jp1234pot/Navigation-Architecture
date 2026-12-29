# Testing and Verification

## 1. Verification levels

| Level | Meaning |
|---|---|
| V0 | Source inspected |
| V1 | Static structure and interface checks completed |
| V2 | Pure logic and module tests passed |
| V3 | Roblox runtime behavior tested |
| V4 | Integrated subsystem behavior tested |
| V5 | Regression suite passed against the target revision |

Do not promote a component to a higher level without evidence.

## 2. Current evidence

- Repository tree and source files were inspected.
- Construction order, dependency injection and cleanup registration were traced.
- NavigationCore capability requirements were compared with the corresponding module guards.
- The LocalMovement gate was corrected to include navigation, pathfinding and movement configuration.
- TestEZ-style specs were added for configuration immutability and movement capability gates.
- The specs have not been executed in this environment.
- No Luau parser, Luau analyzer, TestEZ runner or Roblox Studio runtime was available for this review.

Current status: source-reviewed; runtime and automated test results remain unverified.

## 3. Unit tests

Test pure rules without requiring live Roblox services wherever possible.

### Configuration

- Defaults are valid.
- Unknown keys are rejected.
- Invalid numeric and boolean values are rejected.
- Config.Create returns a frozen configuration.
- Nested pathCosts is frozen.
- Config.GetDefaults returns an independent mutable copy.

### NavigationCore

- Valid interfaces are accepted.
- Missing methods invalidate only the affected module.
- Missing dependencies make only dependent enabled capabilities unusable.
- Disabled capabilities do not create capability-degradation errors.
- LocalMovement requires enabled, pathfindingEnabled and movementEnabled.
- Destroy does not destroy injected modules.
- Returned capability and error records cannot mutate Core's internal snapshots.

### Behavior

- Pursue does not invoke the arena candidate provider.
- Escape invokes candidate generation only after a valid Escape proposal.
- Missing Arena Analysis returns an explicit failure.
- Provisional Escape remains blocked unless explicitly approved.
- Invalid and stale analysis packets cannot request routes.

## 4. Integration tests

- ClientInitializer can complete when an optional foundation fails.
- ClientInitializer can complete when BehaviorComposition fails, while independent foundations remain available.
- BehaviorComposition can complete when Arena Analysis fails.
- Pathfinding results reach BehaviorRouteCoordinator.
- The previous path-result callback still receives results.
- Destroy restores the previous callback only when the composition still owns the callback slot.
- One cleanup exception does not prevent subsequent cleanup.
- Reset and Destroy tolerate absent optional Arena Analysis components.

## 5. Runtime tests

Roblox Studio tests are still required for:

- Character respawn and removal.
- Humanoid state transitions.
- PathfindingService behavior.
- PathBlocked and path-result callback ordering.
- Movement timeout and cancellation.
- Jump and climb waypoint behavior.
- Dynamic geometry changes.
- Repeated start/stop/destroy cycles.
- Connection and resource leak checks.

## 6. Test execution

The repository currently has no pinned TestEZ dependency or automated runner. The added spec files follow the TestEZ spec convention and require a compatible TestEZ host.

Before claiming test success:
1. Pin the runner and dependencies.
2. Execute the complete spec set.
3. Record tool versions and revision.
4. Fix failures and rerun the full set.
5. Run Roblox Studio integration tests separately.

## 7. Reporting format

Each verification record should include:

- Commit SHA.
- File or capability tested.
- Test name and input conditions.
- Expected result.
- Actual result.
- Tool and version.
- Environment.
- Pass/fail/unverified state.

Source inspection is not a substitute for runtime evidence.