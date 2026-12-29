# Roadmap

This roadmap describes remaining work after the current architecture and isolation corrections. It is not a claim that future phases are implemented.

## Phase 1: Stabilize current composition

- Verify optional BehaviorComposition failure does not prevent foundation initialization.
- Verify optional Arena Analysis failure does not prevent Pursue behavior initialization.
- Verify Escape reports unavailable analysis and never bypasses destination evaluation.
- Verify reverse-order cleanup and callback restoration.
- Verify capability gates against the exact module guards.

**Exit:** executable tests cover construction failures, capability gates, callback ownership and cleanup.

## Phase 2: Build a repeatable test environment

- Select and pin a TestEZ version and runner.
- Add a Roblox test place or documented harness.
- Add pure tests for configuration, capability rules, bounded calculations and state transitions.
- Add integration tests with stubbed engine-facing dependencies.
- Add parser and static-analysis checks once tool versions are selected.

**Exit:** tests can be run reproducibly and their output is retained as evidence.

## Phase 3: Runtime verification

- Test character respawn and removal.
- Test stale and malformed path results.
- Test pathfinding failure and cancellation.
- Test movement stop, timeout and destruction.
- Test optional module failure at each composition boundary.
- Test callback replacement by another owner.
- Test Escape candidate failure and provisional-route blocking.
- Test repeated construction and destruction for leaked connections.

**Exit:** Roblox Studio evidence covers the supported runtime paths.

## Phase 4: Core service evolution

Only add services when a concrete consumer requires them.

Potential future work:
- Runtime module-health reporting.
- Structured error reporting with bounded retention.
- API-version metadata and compatibility policy.
- Explicit capability refresh when dynamic registration is introduced.

Do not add an event bus, dynamic registry or lifecycle state machine merely to match an abstract specification. Each service needs an owner, caller, failure policy and test.

## Phase 5: Interface and presentation

- Define controls independently from telemetry display.
- Keep presentation failure isolated from observation and navigation.
- Require explicit user action for sampling, path requests and movement.
- Keep UI state synchronized with actual module status.

## Deferred

- Persistent learning.
- Server-side movement or authority.
- Autonomous background behavior.
- Unbounded world scanning.
- Guaranteed route or safety claims.

## Working order

1. Test current changes.
2. Fix verified regressions.
3. Add missing test coverage.
4. Only then expand runtime services or presentation.