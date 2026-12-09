# Gidon — AI-Assisted Cycling App (Idea to Working MVP)

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Workflow](https://img.shields.io/badge/Built%20With-Human%20Spec%20%2B%20Multi--AI-111620)
![Status](https://img.shields.io/badge/Status-MVP%20Complete%20%7C%20Seasonal%20Pause-DB9F15)
![CI](https://github.com/yavuzDev55/gidon/actions/workflows/ci.yml/badge.svg)
![License](https://img.shields.io/badge/License-MIT-blue)

**Gidon** is a local-first Flutter cycling app built for casual riders and game-motivated / younger cyclists — combining map-first GPS ride tracking and multi-stop bicycle route planning with lightweight RPG-style progression (XP, levels, and gold), with no account or cloud backend required.

> **Why This Project Exists:** I started this project with **no prior Flutter or Dart experience**. Inspired by apps like **Komoot** and **Cycler**, I owned the product vision, visual/interaction design, specifications, and real-device ride testing, while learning how to take an idea to a working mobile app using a multi-stage AI workflow (documentation-first copy-paste LLM sessions → repo-governed coding agents via `AGENTS.md` and `CODEX.md`).

> **Current Status:** Core MVP is implemented and tested. Outdoor GPS field validation and the upcoming game modes are on a **seasonal pause until summer**, when cycling weather allows real-world road testing.

---

## Screenshots

| Map & Place Search | Satellite Layer & Controls | Saved Ride Detail & Trail | Ride History & Sorting |
| :---: | :---: | :---: | :---: |
| ![Map and place search](docs/screenshots/searching_location.jpg) | ![Satellite layer and controls](docs/screenshots/different_layers.jpg) | ![Saved ride detail](docs/screenshots/ride_history.jpg) | ![All rides history](docs/screenshots/rides.jpg) |

---

## Human vs. AI Division of Work

| Area | Owner | Details |
| :--- | :--- | :--- |
| **Product Idea & Positioning** | Human | Inspired by **Komoot** and **Cycler**, intentionally simplified for casual riders and gamified for kids/game-motivated cyclists |
| **Visual & Interaction Design** | Human | High-contrast outdoor palette (`#111620` / `#DB9F15` / `#FCFDFF`), map-first layout, one-handed draggable radial navigation menu |
| **Specs & Agent Governance** | Human | Authored product specs first, then maintained [`AGENTS.md`](AGENTS.md) and [`CODEX.md`](CODEX.md) to constrain architecture, scope, and safety rules |
| **Implementation (Flutter/Dart)** | AI (Multi-Stage) | Bootstrapped step-by-step via copy-paste LLM sessions from docs, then iterated with autonomous coding agents |
| **Testing & Iteration (QA)** | Human + AI Tests | Tested each increment on real rides/devices, identified GPS/UX edge cases, and locked down core domain logic with unit tests + CI |

---

## What Works Today (MVP)

- **Map-First Live Tracking:** Real-time speed, distance, moving duration, elevation gain, and gradient route trail over switchable map layers (CyclOSM, Terrain, Satellite) with Nominatim place search.
- **Android Background Tracking:** Dedicated foreground service isolate records GPS coordinates with a live speed notification while the screen is locked or backgrounded.
- **Smart GPS & Elevation Processing:** Filters noisy fixes (`>15m` accuracy and `<3m` jitter), auto-pauses when stopped (`<5 km/h` for `>=30s`), and corrects barometer-less phone altitude drift via Open-Meteo terrain elevation lookups with offline fallback.
- **Bicycle Route Planner:** Multi-stop bike routing via public OSM Bike OSRM, drag-to-reorder waypoints, automatic stop completion on arrival, distance/time-throttled rerouting, and local saved routes.
- **Gamified Progression & Local History:** Earn XP, level up, and collect gold; inspect, sort, and delete past rides stored 100% locally in Isar NoSQL.
- **Custom Interaction Design:** Draggable radial navigation menu (`DraggableRadialNavMenu`) and compact stat overlays tailored for glanceable outdoor use.

---

## Architecture & Engineering Highlights

```mermaid
flowchart LR
    UI["Feature Screens\n(LiveTracking, RoutePlanner, Profile, History)"]
    BG["Android Background Isolate\n(flutter_background_service)"]
    ISAR[("Isar Local DB\nGpsPoint · RideMeta · PlannedRoute · UserProfile")]
    CALC["Pure Domain Services\nRideStatsCalculator · ScoreCalculator · RoutePlanLogic"]
    EXT["Open APIs\nOSM Bike OSRM · Open-Meteo · Nominatim"]

    UI <-->|"ready / startRide / stopRide"| BG
    BG -->|"Writes raw GPS points"| ISAR
    UI <--> ISAR
    UI --> CALC
    UI --> EXT
```

- **Cross-Isolate Startup Handshake:** The Android background service boots in a separate Dart isolate with its own Isar connection and signals `ready` before accepting `startRide`, preventing startup race conditions.
- **Testable Pure-Dart Domain Logic:** Route planning (`RoutePlanLogic`), OSRM parsing (`BikeRoutingService`), GPS filtering & stats (`RideStatsCalculator`), XP evaluation (`ScoreCalculator`), and level rollover (`ProfileService.computeProgression`) live outside widgets and are verified by automated unit tests.
- **Graceful Offline Degradation:** Terrain elevation lookup chunks requests (100 points/call) and falls back to raw GPS altitude when offline; all rides, routes, and profile progression stay on-device.

---

## AI Workflow & Project Documentation

- [`docs/ai-workflow.md`](docs/ai-workflow.md) — How the project went from idea & specs to a working app across copy-paste LLM sessions and coding agents, plus lessons learned from real-device QA
- [`AGENTS.md`](AGENTS.md) & [`CODEX.md`](CODEX.md) — Guardrails, architecture boundaries, and project memory used to direct coding agents
- [`docs/game-modes-concept.md`](docs/game-modes-concept.md) — Design concepts for upcoming GPS game modes (*Compass*, *Exploration*, *Chase*)
- [`docs/known-issues-and-roadmap.md`](docs/known-issues-and-roadmap.md) — Known engineering trade-offs, release checklist, and prioritized roadmap

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| Framework | Flutter / Dart (`^3.12`) |
| Local Persistence | Isar (`GpsPoint`, `RideMeta`, `PlannedRoute`, `UserProfile`) |
| Location & Background | `geolocator`, `flutter_background_service`, `flutter_local_notifications`, `wakelock_plus` |
| Maps & Open APIs | `flutter_map`, `latlong2`, OpenStreetMap / CyclOSM, Bike OSRM, Nominatim, Open-Meteo |
| Testing & CI | `flutter_test`, `flutter_lints`, `build_runner`, GitHub Actions |

---

## Platform Support

| Platform | Status |
| :--- | :--- |
| **Android** | Supported (including foreground background GPS tracking) |
| **iOS** | Builds; background tracking lifecycle not yet field-validated |

---

## Getting Started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Run static analysis and unit tests:

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

---

## Project Structure

```text
lib/
├── main.dart                  # App bootstrap (Isar, permissions, background service)
├── core/permissions/          # Location & notification permission handling
├── features/                  # Feature-first UI (live_tracking, route_planner, map,
│                              # navigation, progression, ride_history, profile, games)
├── services/
│   ├── background/            # Android foreground isolate & notification updates
│   ├── location/              # Isar models, GPS stream, noise filtering, stats, elevation
│   ├── routing/               # Bike OSRM client, RoutePlanController, pure RoutePlanLogic
│   └── scoring/               # XP, multipliers, level curves, UserProfile persistence
└── theme/                     # Centralized brand palette & typography
```

---

## Roadmap

Tracked in detail in [`docs/known-issues-and-roadmap.md`](docs/known-issues-and-roadmap.md):

1. Persist computed ride summaries in `RideMeta` (consistent elevation & faster history loading)
2. Expand widget & persistence integration tests on top of the current unit test + CI suite
3. Rebalance scoring for child safety (reward exploration & consistency over high speed)
4. Bundle fonts offline instead of fetching via `google_fonts`
5. Implement GPS game modes and resume outdoor field testing in summer
