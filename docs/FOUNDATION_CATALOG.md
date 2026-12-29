# Foundation Catalog: A-K

This catalog describes the committed source modules. Public methods are listed in Interfaces and Dependencies.

## A. Base architecture

- Config: validates defaults and overrides.
- StateManager: stores local state and reason.
- CharacterManager: provides access to the local character, Humanoid and root.
- LifecycleManager: owns registered connections and cleanup callbacks.
- ClientInitializer: composition root; constructs and wires modules.

## B. Faction validation and target discovery

- FactionValidator classifies player/NPC faction information and eligibility.
- TargetDiscovery produces bounded candidate records and supports nearest-candidate selection and freshness checks.

Discovery does not authorize movement or infer hostile intent.

## C. Physical observation

- PhysicsObserver produces read-only physical snapshots.
- VelocityEstimator derives velocity estimates from successive snapshots.

Estimates may be stale or unavailable. They are not authoritative physics measurements.

## D. Controlled sampling

SamplingCoordinator owns its sampling connection, selected target and sample callback. Construction does not start sampling. Start and Stop are explicit.

The configured telemetry sample interval defaults to 0.05 seconds and is bounded by Config validation. The coordinator does not automatically select targets.

## E. Telemetry presentation

TelemetryPanel presents local telemetry. It is optional and independently constructed. It is not a complete interactive navigation control layer.

## F. Path computation

PathfindingEngine accepts explicit path requests and reports results through its public callback contract. A successful path packet does not guarantee movement success.

## G. Waypoint tracking

WaypointTracker tracks progress through supplied waypoints. Tracking is separate from path computation and movement execution.

## H. Local movement

MovementController validates the local character and supplied successful path packet before execution.

Movement requires:
1. enabled = true.
2. pathfindingEnabled = true.
3. movementEnabled = true.
4. Explicit Start(character, pathPacket).
5. Valid character, request identifier and waypoint data.

Movement is disabled by default. It uses supported Humanoid movement interfaces rather than direct position or velocity writes.

## I. Recovery and adaptive repathing

- RecoveryAnalysis stores bounded recovery observations.
- AdaptiveRepath evaluates whether another path request is eligible under cooldown, request-budget and circuit-breaker constraints.

Eligibility analysis is not itself a path request.

## J. Multi-threat analysis

MultiThreatAnalysis evaluates bounded observations of multiple contacts. Proximity and estimated closing movement do not establish hostile intent or guarantee future behavior.

## K. Evidence and uncertainty

- ConfidenceLedger records and assesses bounded evidence.
- DecisionLedger records bounded decision context.
- UncertaintyMap tracks bounded spatial uncertainty.

These stores are optional, session-scoped and not proof of correctness. Confidence values are heuristic unless separately calibrated.

## Cross-foundation invariants

- Modules own their private state and cleanup.
- Dependencies are injected through public contracts.
- Construction is distinct from activation.
- Analysis is distinct from authorization and execution.
- Work and retained records are bounded.
- Optional failures should remain local to dependent capabilities.

Source presence is not runtime verification.