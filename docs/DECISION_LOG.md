# Architecture Decision Log

Status: Living record  
Baseline reviewed: main at 2822120ab1c6e08bd924d57431a0f4a2c4881579

Decisions are revised only when source inspection or test evidence justifies the change.

## D-001: One integrated architecture

**Decision:** Foundations and subsystems contribute to one client architecture through explicit composition.

**Current implementation:** ClientInitializer constructs and injects modules. NavigationCore validates their interfaces and capability dependencies.

**Status:** Implemented in part. There is no dynamic module registry.

## D-002: Subsystem independence and failure isolation

**Decision:** A failure should affect only capabilities that depend on the failed component where safe operation permits.

**Current implementation:** Optional foundation construction is isolated. BehaviorComposition is an optional bundle. Arena Analysis is optional within BehaviorComposition.

**Limit:** Internal behavior modules remain one required composition bundle.

**Status:** Partially implemented; integration tests outstanding.

## D-003: Observation restrictions are responsibility-specific

**Decision:** Read-only restrictions apply to observation modules, not automatically to all navigation components.

**Current implementation:** Observation, analysis, path computation and movement are separate responsibilities.

**Status:** Accepted and reflected in source boundaries.

## D-004: Movement must be explicitly gated

**Decision:** A route calculation does not authorize movement.

**Current implementation:** Navigation, pathfinding and movement flags are required, and MovementController requires an explicit Start call with a validated path packet. Defaults are disabled.

**Status:** Implemented in source; runtime verification outstanding.

## D-005: Analysis results are not guarantees

**Decision:** Geometry, reachability, confidence, route and feasibility outputs remain estimates.

**Current implementation:** Arena and behavior packets carry explicit limitations. Provisional Escape routing is blocked by default.

**Status:** Implemented in source; numerical calibration is not established.

## D-006: Preserve existing public contracts

**Decision:** Integration should preserve source-defined interfaces unless a deliberate API change is approved.

**Current implementation:** Composition uses public methods and injected dependencies. Core validates declared interfaces.

**Status:** Accepted; continue contract review with each change.

## D-007: Distinguish implementation from verification

**Decision:** Source presence, source review, static checks, tests and runtime verification are separate states.

**Current implementation:** Project status and testing documents maintain these distinctions.

**Status:** Accepted.

## D-008: Arena Analysis is an optional capability

**Decision:** Arena geometry and route analysis must not be a construction prerequisite for independent foundations or Pursue behavior.

**Reason:** Arena candidate generation is used for Escape destination evaluation, not for the initial local record, threat analysis or Pursue proposal.

**Implementation:** ArenaAnalysisPipeline and ArenaEscapeCandidateAdapter may fail independently. Escape reports the unavailable dependency; it does not bypass candidate validation.

**Status:** Implemented in the architecture-completion branch; tests outstanding.

## D-009: Configuration is immutable after creation

**Decision:** Modules share one validated configuration snapshot and must not mutate it.

**Reason:** Shared mutable configuration permits hidden cross-module state changes and invalidates capability snapshots.

**Implementation:** Config.Create freezes the validated result and its pathCosts table. Config.GetDefaults remains an independent copy.

**Status:** Implemented in the architecture-completion branch; compatibility tests outstanding.

## D-010: Capability gates mirror execution gates

**Decision:** A capability may not report usable when its module-level execution guard would reject the operation.

**Implementation:** LocalMovement now requires navigation enabled, pathfinding enabled and movement enabled. PathComputation and BehaviorRouteCoordination also include the navigation gate.

**Status:** Implemented in the architecture-completion branch; tests outstanding.

## Change policy

Preserve decision identifiers. Record the previous and revised position, date, reason, affected modules and verification evidence when a decision changes.