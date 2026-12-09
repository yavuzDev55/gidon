# Planned Game Modes Concept

This document outlines the GPS-based mini-game concepts planned for **Gidon**, designed primarily for riders aged 7–16 and game-motivated cyclists. In the current MVP, these modes appear as placeholder cards in [`GamesScreen`](../lib/features/games/games_screen.dart) (`Ghost Map`, `Blind Ride`, and `Leaderboard` will evolve alongside or align with the three core play loops below) and are scheduled for implementation and outdoor field testing in summer.

> **Architecture Note:** An early brainstorming draft referenced GetX and Google Maps. The production codebase standardized on `flutter_map` (OpenStreetMap / CyclOSM), `geolocator`, Isar local persistence, and lightweight Flutter state without adding external state-management frameworks. All game modes must reuse the shared GPS, session, and XP pipeline.

---

## Core Modes

### 1. Compass (`Pusula`) — Hidden Target Navigation
- **Mechanic:** Generates a hidden GPS target within a selected distance band from the rider's starting location:
  - Easy: `1–5 km`
  - Medium: `5–10 km`
  - Hard: `10–15 km`
- **HUD:** Shows only target bearing (large compass), approximate distance, proximity tier (*"Try to find the target" → "Getting closer!" → "Very close!" → "Target found!"*), and elapsed timer. The target pin is intentionally **not** shown on the map.
- **Safety & Guidance:** Gently alerts the rider if they travel in the wrong direction for too long without forcing specific roads or sudden turns.
- **Rewards:** XP scaled by difficulty, completion time, and approach accuracy.

### 2. Exploration (`Keşif`) — Fog-of-War Map Discovery
- **Mechanic:** Covers the map in an unexplored overlay at the start of play. As the rider pedals, an area around their GPS trail (not just a thin polyline) is permanently revealed and persisted locally.
- **Hidden Bonus Zones:** Optional discovery zones placed off the main trail reward curiosity and new neighborhood exploration with bonus XP.
- **Completion:** Ends after reaching a minimum ride distance, summarizing newly revealed area, bonus zones found, and XP earned.

### 3. Chase (`Takip`) — Dynamic Virtual Target
- **Mechanic:** Spawns a virtual target ahead in the rider's current heading and displays direction, approximate distance, and proximity state. Each time the rider reaches the target's capture radius, a new target is placed smoothly further ahead.
- **Timed & Combo Loop:** Supports fixed-duration sessions (e.g., 5 minutes) where staying near targets builds a combo streak and bonus XP.
- **Safety Constraints:** Virtual targets must project smoothly along the rider's movement vector, avoid abrupt direction reversals or hazardous routing, tolerate temporary GPS dropouts, and never pressure unsafe high-speed riding.

---

## Shared Data & Engineering Principles

- **Offline-First Persistence (Isar):** Planned models extend the existing local database with a shared `GameSession` collection (`sessionId`, `gameMode`, `startTime`, `endTime`, `distance`, `duration`, `xpEarned`, `isCompleted`) alongside mode-specific state (e.g., `CompassChallenge`, `ExplorationMap`, and a chase session record).
- **Unified GPS Pipeline:** Reuse existing accuracy filtering (`<= 15m`), noise thresholds, and Android foreground background tracking so screen-off recording continues reliably.
- **Child-Safe Gamification:** Prioritize exploration, consistency, and completion over raw speed, avoiding incentives that encourage risky riding.
