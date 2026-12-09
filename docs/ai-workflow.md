# AI-Assisted Development Workflow & Case Study

**Gidon** started with a clear personal goal: I had **no prior Flutter or Dart background**, and I wanted to learn how to take an original product idea and visual design from zero to a working Android application by orchestrating AI tools intentionally — rather than relying on unstructured "vibe coding".

---

## Human vs. AI Responsibilities

| Stage | Human Owner (Product, Design & QA) | AI Tools (Multi-Stage Execution) |
| :--- | :--- | :--- |
| **Product Vision** | Defined the target audience (casual riders & game-motivated/younger cyclists), studied **Komoot** and **Cycler**, and intentionally stripped away pro-training analytics clutter. | Helped structure raw ideas into clear feature specs, edge-case checklists, and data model drafts. |
| **Visual & UX Design** | Designed the high-contrast outdoor palette (`#111620`, `#DB9F15`, `#FCFDFF`), map-first layout, and the one-handed draggable radial navigation menu. | Translated visual descriptions and layout refinements into Flutter widgets and centralized theme tokens. |
| **Stage 1: Bootstrap** | Wrote initial specifications first, then built the project step-by-step via copy-paste chat sessions so every folder and feature remained understandable. | Generated incremental Dart modules, Isar models, and Android foreground service configuration from the specs. |
| **Stage 2: Agent Governance** | Authored and maintained [`AGENTS.md`](../AGENTS.md) and [`CODEX.md`](../CODEX.md) to enforce architecture boundaries, local-first constraints, and explicit non-goals. | Coding agents implemented larger features (such as the OSRM route planner), bug fixes, and documentation sync within those guardrails. |
| **Stage 3: QA & Verification** | Tested every increment on real rides and devices, spotted real-world GPS issues, and prioritized the roadmap in [`known-issues-and-roadmap.md`](known-issues-and-roadmap.md). | Added pure-Dart unit tests (`flutter_test`) and GitHub Actions CI (`flutter analyze` + `flutter test`) to verify core logic automatically. |

---

## Real-World Problems Caught Through On-Device QA

AI-generated code often looks right in isolation and breaks on real hardware. Testing Gidon on actual bike rides caught several concrete engineering issues:

1. **Consumer GPS Altitude Drift:** Phone GPS altitude without a barometric sensor fluctuates wildly. This led to integrating `TerrainElevationService` (chunked Open-Meteo elevation lookups with graceful offline fallback).
2. **Background Isolate Startup Race:** Starting a ride immediately after launching the Android foreground service caused missed commands until a `ready` handshake signal was added between the background isolate and the UI.
3. **Auto-Pause & GPS Jitter:** Stationary readings and traffic-light stops inflated distance and skewed speed averages, leading to `RideStatsCalculator`'s `15m` accuracy filter, `3m` jitter threshold, and `5 km/h` / `30s` auto-pause rule.
4. **Child-Safety Trade-off in Scoring:** Early XP multipliers rewarded riding at `>= 20 km/h`. Product review flagged this as misaligned with younger riders' safety, placing a scoring rebalance at the top of the roadmap.

---

## Key Lessons Learned

- **Documentation before code prevents drift:** Writing product boundaries and architecture rules upfront kept multi-session AI output coherent across months.
- **Explicit "Do Not" rules matter as much as feature prompts:** Prohibiting out-of-scope additions (cloud auth, subscriptions, unnecessary frameworks, pro-analytics dashboards) stopped agents from over-engineering.
- **Move from copy-paste to agents gradually:** Bootstrapping manually via chat first built enough mental model of the codebase (`lib/features/` vs `lib/services/`) to supervise autonomous coding agents effectively later.
- **Pair human field testing with automated unit tests:** Pure-Dart calculators (`RideStatsCalculator`, `ScoreCalculator`, `RoutePlanLogic`, `ProfileService.computeProgression`) can and should be locked down with fast unit tests + CI even when outdoor GPS testing is paused.
