# Dependency Map

## Composition ownership

```text
ClientInitializer
├── owns Config
├── owns LifecycleManager
├── constructs Foundations A-K
│   ├── required foundations
│   └── optional foundations
├── optionally constructs BehaviorComposition
│   ├── owns LocalRecordProvider
│   ├── owns MultiThreatAnalysis
│   ├── owns BehaviorDecision
│   ├── owns EscapeDestinationEvaluator
│   ├── owns BehaviorRouteCoordinator
│   ├── owns BehaviorCoordinator
│   └── optionally owns Arena Analysis
│       ├── ArenaAnalysisPipeline
│       │   └── owns L1-L5 modules
│       └── ArenaEscapeCandidateAdapter
└── constructs NavigationCore
    └── stores validated references only
```

## Behavior dependencies

| Consumer | Dependency | Ownership |
|---|---|---|
| LocalRecordProvider | CharacterManager, PhysicsObserver, VelocityEstimator | Injected, caller-owned |
| MultiThreatAnalysis | TargetDiscovery, PhysicsObserver, VelocityEstimator, optional RecoveryAnalysis | Injected, caller-owned |
| EscapeDestinationEvaluator | CharacterManager | Injected, caller-owned |
| BehaviorRouteCoordinator | PathfindingEngine, WaypointTracker, CharacterManager, optional MovementController | Injected, caller-owned |
| BehaviorCoordinator | LocalRecordProvider, MultiThreatAnalysis, BehaviorDecision, EscapeDestinationEvaluator, BehaviorRouteCoordinator | Internally composed |
| ArenaEscapeCandidateAdapter | ArenaAnalysisPipeline, CharacterManager | Pipeline internally composed; CharacterManager injected |

## Data and callback flow

- Local observation flows from Foundation C through LocalRecordProvider.
- Target candidates originate from Foundation B.
- Multi-contact analysis is performed by Foundation J.
- BehaviorDecision produces a proposal, not movement authorization.
- Escape candidate generation uses Arena Analysis and an explicit movement envelope.
- BehaviorRouteCoordinator submits validated path requests to Foundation F.
- Path results flow through the PathfindingEngine callback slot to BehaviorComposition.
- WaypointTracker tracks route progress.
- MovementController executes only when its independent gates and explicit start contract pass.

## Failure boundaries

- Optional foundation failure removes that module from the validated Core module table.
- Missing modules affect only capabilities that list them as dependencies.
- BehaviorComposition failure removes behavior-related capabilities while leaving foundations available.
- Arena Analysis failure removes the ArenaAnalysis capability and blocks Escape candidate generation, not Pursue analysis.
- Cleanup ownership is explicit and reversed during shutdown.

## Snapshot limitation

NavigationCore calculates capability availability at construction. It does not dynamically observe later health transitions, configuration mutation or arbitrary module replacement.