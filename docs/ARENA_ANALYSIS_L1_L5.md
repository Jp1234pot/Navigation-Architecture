# Arena Analysis: L1-L5

Status: Implemented source subsystem; runtime verification outstanding.

## Overview

Arena Analysis is a bounded, explicit-call subsystem. It observes local geometry and produces hypothetical surface relationships, uncertainty information, route alternatives and movement-envelope assessments. It never executes movement.

## Pipeline

1. **L1 ArenaGeometryObserver:** bounded raycast observations and surface records.
2. **L2 ReachabilityAnalyzer:** candidate relationships between observed surfaces.
3. **L3 SpatialConfidenceIntegrator:** observation age and coverage uncertainty; optional caller-owned Foundation K stores.
4. **L4 RouteLaboratory:** bounded hypothetical route comparison between caller-selected surface identifiers.
5. **L5 MovementFeasibilityAnalyzer:** heuristic comparison against a caller-supplied movement envelope.

The exact bounds and defaults are defined in ArenaAnalysisConfig and the individual source modules. They should not be duplicated as constants in this document.

## Pipeline interface

ArenaAnalysisPipeline exposes:

- new(worldRoot, overrides?)
- Observe(origin, characterToExclude?, stores?)
- Compare(startSurfaceId, goalSurfaceId, movementEnvelope?, stores?)
- GetLatest()
- ClearLatest()
- GetCounts()
- Destroy()

It owns its L1-L5 components. Supplied evidence stores remain caller-owned.

## Behavior integration

BehaviorComposition optionally constructs ArenaAnalysisPipeline and ArenaEscapeCandidateAdapter.

- If both are available, Escape can request bounded candidate generation.
- If either fails, Pursue analysis remains available.
- Escape returns an explicit candidate-generation failure when the adapter is unavailable.
- Escape requires an explicit movement envelope.
- Provisional destinations remain blocked unless explicitly approved.

NavigationCore reports ArenaAnalysis as a separate capability.

## Limits

- A raycast sample does not prove an entire region is clear.
- Candidate edges do not prove physical reachability.
- Route alternatives are not exhaustive unless the returned result says so.
- Confidence is not a calibrated probability.
- Movement-envelope feasibility is heuristic.
- No analysis output guarantees safety or successful movement.

## Verification

Source structure has been reviewed. Unit, Roblox runtime and integrated tests remain outstanding.