# Interfaces and Dependencies

## 1. Contract rules

Public methods listed here are integration contracts. Source code remains authoritative when documentation and implementation disagree. Injected dependencies remain caller-owned unless a composition root explicitly constructs and owns them.

Dependency classes:

- **Required:** the dependent module cannot be constructed or safely operated without it.
- **Optional:** the base capability can remain available without it; the dependent feature must report unavailability.
- **Enhancement:** improves an operation but is not required for its basic function.

## 2. Composition entry points

### ClientInitializer

- new(options)
- SetMode(mode)
- ProcessOnce(movementEnvelope?)
- UpdateProgress()
- StartSampling()
- StopSampling()
- SetSamplingTarget(candidate)
- ClearSamplingTarget(reason?)
- GetSamplingLatest()
- GetStatus()
- GetModule(name)
- Destroy()

### NavigationCore

- new({config, modules})
- GetStatus()
- GetCapabilities()
- GetModule(name)
- GetErrors()
- Destroy()

NavigationCore validates the supplied module table. It does not construct, activate, or destroy those modules.

### BehaviorComposition

- new(config, worldRoot, dependencies, options?)
- SetMode(mode)
- GetMode()
- ProcessOnce(movementEnvelope?, stores?)
- AcceptPathResult(packet)
- UpdateProgress()
- GetLatest()
- GetStatus()
- Cancel(reason?)
- Reset()
- Destroy()

BehaviorComposition owns its internal behavior modules and optional Arena Analysis components. Injected foundations remain caller-owned.

## 3. Core foundation interfaces

| Module | Public contract |
|---|---|
| CharacterManager | GetCharacter, GetHumanoid, GetRoot, IsAlive, IsAnchored, Destroy |
| FactionValidator | GetPlayerFaction, GetModelFaction, Classify, IsEligible |
| TargetDiscovery | GetCandidates, FindNearest, IsCandidateCurrent |
| PhysicsObserver | Observe, ObservePosition, Destroy |
| VelocityEstimator | Update, GetEstimate, Reset, Destroy |
| SamplingCoordinator | SetOnSample, SetTarget, ClearTarget, Start, Stop, GetLatest, Destroy |
| TelemetryPanel | Update, SetVisible, Destroy |
| PathfindingEngine | SetOnResult, GetOnResult, SetOnBlocked, SetOnUnblocked, RequestPath, Cancel, GetLatest, Destroy |
| WaypointTracker | SetPath, Update, GetProgress, Reset, Destroy |
| MovementController | SetOnStatus, GetStatus, Start, Stop, Destroy |
| AdaptiveRepath | Consider, ReportOutcome, GetState, Reset, Destroy |
| RecoveryAnalysis | Record, GetRecent, GetSummary, Reset, Destroy |

Foundation K:

- ConfidenceLedger: Record, Assess, GetRecent, GetSummary, Reset, Destroy.
- DecisionLedger: Record, GetRecent, GetSummary, Reset, Destroy.
- UncertaintyMap: Observe, GetAt, GetCells, GetSummary, Reset, Destroy.

## 4. Behavior interfaces

- MultiThreatAnalysis: Analyze, Reset, Destroy.
- LocalRecordProvider: BuildLocalRecord, GetLatest, Reset, Destroy.
- BehaviorDecision: Evaluate, SetMode, GetLatest, Reset, Destroy.
- EscapeDestinationEvaluator: Evaluate, GetLatest, Reset, Destroy.
- BehaviorRouteCoordinator: RequestRoute, AcceptPathResult, UpdateProgress, Cancel, Reset, SetOnStatus, GetStatus, Destroy.
- BehaviorCoordinator: Process, SetMode, GetLatest, GetStatus, AcceptPathResult, UpdateProgress, Cancel, Reset, Destroy.

## 5. Arena Analysis interfaces

- ArenaAnalysisPipeline: Observe, Compare, GetLatest, ClearLatest, GetCounts, Destroy.
- ArenaEscapeCandidateAdapter: BuildCandidates, GetLatest, Reset, Destroy.

Arena Analysis is optional. When unavailable, Escape candidate generation returns an explicit failure. It must not fall back to unvalidated destinations.

## 6. Capability dependencies

| Capability | Required modules | Configuration gate |
|---|---|---|
| TargetDiscovery | FactionValidator, TargetDiscovery | enabled |
| PhysicalObservation | PhysicsObserver | enabled |
| VelocityAnalysis | PhysicsObserver, VelocityEstimator | enabled |
| CoordinatedSampling | CharacterManager, TargetDiscovery, PhysicsObserver, VelocityEstimator, SamplingCoordinator | enabled |
| TelemetryPresentation | TelemetryPanel | telemetryPanelEnabled |
| PathComputation | PathfindingEngine | enabled and pathfindingEnabled |
| WaypointProgress | WaypointTracker | pathfindingEnabled |
| LocalMovement | CharacterManager, PathfindingEngine, MovementController | enabled, pathfindingEnabled, movementEnabled |
| ArenaAnalysis | ArenaAnalysisPipeline, ArenaEscapeCandidateAdapter | enabled and multiThreatAnalysisEnabled |
| BehaviorCoordination | Behavior and route composition modules | enabled, multiThreatAnalysisEnabled, pathfindingEnabled |

Other analysis capabilities are declared in NavigationCore.lua. The table above highlights the integration-critical gates.

## 7. Ownership and callback rules

- A module destroys only resources it owns.
- BehaviorComposition temporarily owns the PathfindingEngine result callback slot.
- It restores the previous callback only if its own callback still occupies that slot.
- Both the behavior callback and previous callback are attempted independently.
- ClientInitializer destroys registered modules in reverse construction order.
- Caller-owned Foundation K stores are never destroyed by ArenaAnalysisPipeline.

## 8. Known limits

There is no dynamic registry, module version negotiation, event bus, or general runtime health supervisor. Capability availability is computed at construction and must not be presented as live health monitoring.