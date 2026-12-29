# Navigation Architecture

A modular, client-side Roblox navigation and environmental-analysis system.

The repository combines Foundations A-K, Arena Analysis L1-L5, a client composition root, behavior coordination, and a capability-reporting Navigation Core.

## Current architecture

- **ClientInitializer** constructs modules, injects dependencies, records optional construction failures, and owns shutdown registration.
- **NavigationCore** validates public interfaces, calculates capability availability, exposes modules, and reports initialization errors.
- **Foundations A-K** provide configuration, discovery, observation, sampling, presentation, pathfinding, waypoint tracking, movement, recovery, threat analysis, and bounded evidence stores.
- **BehaviorComposition** composes explicit Pursue/Escape decision and route workflows.
- **ArenaAnalysisPipeline** coordinates bounded environmental observation and hypothetical route analysis through L1-L5.

Construction does not start sampling, process behavior, request paths, or move a character. Those operations require explicit calls and their configured gates.

## Safety boundaries

- Navigation, pathfinding, and movement are separate capabilities.
- Movement defaults to disabled and requires navigation, pathfinding, movement configuration, and an explicit start call.
- Analysis is provisional. It does not prove physical reachability or safety.
- Escape routing requires a fresh decision, destination evaluation, and explicit movement-envelope input. Provisional escape routing remains blocked unless separately approved.
- Optional analysis and behavior composition failures are reported without automatically discarding unrelated foundations.

## Repository map

- [Architecture overview](docs/ARCHITECTURE_OVERVIEW.md)
- [Dependency map](docs/DEPENDENCY_MAP.md)
- [Project status](docs/PROJECT_STATUS.md)
- [Foundation catalog](docs/FOUNDATION_CATALOG.md)
- [Arena Analysis L1-L5](docs/ARENA_ANALYSIS_L1_L5.md)
- [Interfaces and dependencies](docs/INTERFACES_AND_DEPENDENCIES.md)
- [Controller integration contract](docs/CONTROLLER_INTEGRATION_CONTRACT.md)
- [Testing and verification](docs/TESTING_AND_VERIFICATION.md)
- [Roadmap](docs/ROADMAP.md)
- [Decision log](docs/DECISION_LOG.md)

## Verification status

Source review and repository-level static inspection are not Roblox runtime verification. Test specs are provided for a TestEZ host, but they have not been executed in this environment. See the verification document for exact limits.

## Development conventions

New standalone Luau code and tests use two-space indentation, compact formatting, explicit ownership and bounded work. Legacy files retain their local indentation until a substantive refactor; avoid cosmetic mass-reformatting.