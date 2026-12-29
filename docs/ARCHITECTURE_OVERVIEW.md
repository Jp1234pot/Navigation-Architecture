# Architecture Overview

## 1. System shape

Navigation Architecture is a client-side composition of independent foundations and higher-level coordinators. It separates observation, analysis, path computation, behavior policy, and movement execution.

The current construction root is ClientInitializer. NavigationCore validates the assembled public interfaces and reports capability availability. Neither component replaces the internal ownership of the modules it receives.

## 2. Runtime composition

```text
ClientInitializer
├── Config
├── LifecycleManager
├── Foundations A-K
├── BehaviorComposition (optional bundle)
│   ├── BehaviorDecision
│   ├── MultiThreatAnalysis
│   ├── LocalRecordProvider
│   ├── EscapeDestinationEvaluator
│   ├── BehaviorRouteCoordinator
│   ├── BehaviorCoordinator
│   └── Arena Analysis (optional capability)
│       ├── ArenaAnalysisPipeline
│       └── ArenaEscapeCandidateAdapter
└── NavigationCore
    ├── Validated module references
    ├── Capability snapshot
    └── Initialization and validation errors
```

The composition root registers cleanup as modules are successfully constructed. Cleanup runs in reverse registration order. Injected dependencies remain caller-owned.

## 3. Responsibility boundaries

| Layer | Owns | Does not own |
|---|---|---|
| Foundations | Their state, validation, engine-facing operations and cleanup | Other modules' private state |
| ArenaAnalysisPipeline | L1-L5 instances and analysis snapshots | Movement execution or caller-owned stores |
| BehaviorComposition | Behavior modules, optional arena modules and its callback slot | Injected foundations |
| ClientInitializer | Construction order, dependency injection and cleanup registrations | Internal module behavior |
| NavigationCore | Interface validation, capability snapshots and module lookup | Construction, activation or destruction of injected modules |

## 4. Execution flow

### Pursue

1. Caller explicitly invokes ClientInitializer:ProcessOnce().
2. BehaviorCoordinator asks LocalRecordProvider for a fresh local record.
3. MultiThreatAnalysis evaluates the record.
4. BehaviorDecision validates the analysis and produces a proposal.
5. BehaviorRouteCoordinator requests a path when the proposal is route-ready.
6. PathfindingEngine returns a result through the callback slot.
7. BehaviorComposition forwards the result to BehaviorCoordinator and preserves the previous callback.
8. Caller explicitly invokes UpdateProgress() to advance route tracking.

### Escape

Escape follows the same initial observation and decision sequence. Only after an Escape proposal exists does the arena candidate provider run.

The provider requires a movement envelope and an available ArenaEscapeCandidateAdapter. The adapter performs a bounded observation, compares candidate surfaces, and returns provisional candidates. EscapeDestinationEvaluator evaluates them. Provisional destinations remain blocked unless explicit approval is configured.

### Movement

Path computation does not itself authorize movement. MovementController requires navigation, pathfinding and movement gates plus a valid explicit Start(character, pathPacket) call. Movement remains disabled by default.

## 5. Capability model

NavigationCore calculates each capability from two inputs:

- Configuration gates.
- Presence of modules that satisfy their declared public interface.

A capability is usable only when it is enabled and all required modules are valid. Missing dependencies are reported by capability. Optional module absence must not be interpreted as a global failure unless a required capability depends on it.

Capability results are a construction-time snapshot. They do not automatically track later module health or mutable configuration changes.

## 6. Failure boundaries

- Optional foundation construction failures are recorded and omitted from the module registry.
- BehaviorComposition construction is optional to the foundation set.
- Arena Analysis construction is optional within BehaviorComposition.
- Required behavior components remain one composition bundle. If that bundle fails, behavior capabilities are unavailable while independent foundations remain available.
- Cleanup callbacks are protected so one cleanup error does not prevent later cleanup.
- Path-result callback failures are isolated from the previous callback.

## 7. Explicit non-goals

The current architecture does not provide a general event bus, dynamic module registration, API-version negotiation, automatic health supervision, persistent learning, server-side authority, guaranteed route reachability, or an always-running autonomous controller.

## 8. Design invariants

- No implicit activation from construction.
- No direct mutation of another module's private state.
- No movement authorization from analysis alone.
- Bounded input and output collections.
- Explicit ownership of callbacks and cleanup.
- Uncertainty and heuristic estimates remain distinguishable from observed execution.