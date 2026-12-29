# Controller Integration Contract

Status: Source-aligned contract  
Composition root: ClientInitializer

## 1. Responsibility

ClientInitializer is responsible for:

- Creating validated configuration.
- Constructing foundations.
- Supplying declared dependencies.
- Recording optional construction failures.
- Registering cleanup for successfully constructed modules.
- Constructing optional BehaviorComposition.
- Constructing NavigationCore from the resulting module set.
- Exposing explicit operations and status.
- Destroying owned modules in reverse registration order.

It does not automatically start sampling, process behavior, request paths or move a character.

## 2. Ownership

ClientInitializer owns modules it constructs and registers for cleanup.

BehaviorComposition owns its internally constructed behavior modules and whichever Arena Analysis modules it successfully creates.

Injected foundation modules remain caller-owned by BehaviorComposition and its children.

NavigationCore holds validated references only. Its Destroy method clears its references and does not destroy injected modules.

## 3. Construction boundaries

Required foundations currently include the services needed to provide the base client architecture. Optional foundations are constructed independently where declared by ClientInitializer.

BehaviorComposition is optional to the foundation set. If its construction fails, the remaining foundations and NavigationCore may still initialize. Behavior capabilities are then unavailable and the failure is exposed in initialization errors.

ArenaAnalysisPipeline and ArenaEscapeCandidateAdapter are optional inside BehaviorComposition. If either fails, Pursue behavior remains independent of that analysis path. Escape candidate generation reports the failure.

## 4. Activation boundaries

Construction does not mean activation.

- Sampling requires explicit StartSampling().
- Behavior processing requires explicit ProcessOnce().
- Path computation requires explicit route processing and its configuration gates.
- Movement requires enabled, pathfindingEnabled and movementEnabled, plus a validated explicit MovementController:Start() call.
- Evidence stores are optional and session-bounded.

## 5. Capability reporting

NavigationCore validates module interfaces and calculates a construction-time capability snapshot. It does not monitor live health or automatically refresh capability state after arbitrary runtime mutation.

ClientInitializer:GetStatus preserves the existing status field as the NavigationCore status record. The overallStatus field is the aggregate string derived from Core status, initialization errors and behavior status. The response also includes capabilities, error records, behavior status and sampling status. A degraded result should identify the affected capability rather than imply that every module has failed.

## 6. Callback ownership

BehaviorComposition reads the existing PathfindingEngine result callback before taking the slot. It forwards results to its BehaviorCoordinator and independently attempts to invoke the previous callback.

On destruction it restores the previous callback only if the current callback is still the one installed by this composition. This avoids overwriting a newer callback owner.

## 7. Shutdown

ClientInitializer delegates shutdown to LifecycleManager. Cleanup is performed in reverse registration order and each cleanup callback is protected. A cleanup failure is reported but does not stop later cleanup callbacks.

## 8. Verification boundary

This contract describes source-reviewed behavior. Roblox runtime behavior, callback scheduling and resource-leak properties still require execution in a Roblox test environment.