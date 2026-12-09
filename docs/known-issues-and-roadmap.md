# Known Limitations and Roadmap

Engineering trade-offs and next milestones recorded at the time active development entered a seasonal pause.

## Product Direction

Gidon helps casual, non-professional riders track rides easily and gives children and game-motivated cyclists a playful way to enjoy riding. Child accounts, parental controls, and cloud sync/accounts remain out of scope to keep the app local-first and privacy-friendly.

## Known Limitations & Trade-offs

- **Orphan GPS points:** If the app is killed mid-ride, GPS points without a `RideMeta` stay in Isar and slow down history loading. Planned fix: detect unfinished rides on startup and offer recovery or cleanup.
- **Elevation inconsistency:** Post-ride XP uses terrain-corrected elevation (Open-Meteo), whereas rides reopened from history recompute elevation from raw GPS altitude, so displayed values can differ from save time.
- **Android-only background tracking:** Foreground service GPS recording is implemented and tested on Android; iOS background location lifecycle is not yet validated.
- **In-memory stats & history scaling:** Live stats are recomputed from all ride points every second, and ride history loads points into memory rather than reading persisted ride summaries.
- **Isar 3.x maintenance status:** Isar 3.x is no longer actively maintained (an AGP namespace workaround is in place in `android/build.gradle.kts`).
- **Runtime font fetching:** `google_fonts` fetches fonts over the network on first run instead of bundling them offline.

## Roadmap (Priority Order)

1. **Persist computed summary in `RideMeta`** (distance, duration, speeds, terrain-corrected elevation, `xpEarned`) to resolve elevation inconsistency, speed up history loading, and keep profile and summary screens consistent.
2. **Expand automated testing beyond unit tests:** Core pure-Dart logic (`RoutePlanLogic`, `BikeRoutingService`, `RideStatsCalculator`, `ScoreCalculator`, `ProfileService.computeProgression`) is covered by unit tests and GitHub Actions CI; next add widget and persistence/integration tests.
3. **Rebalance scoring for child safety:** Replace or cap the high-speed XP multipliers (`>= 20 km/h`) with rewards centered on exploration, distance, and consistency.
4. **Bundle fonts as local assets** for 100% offline UI rendering.
5. **Implement game modes & resume summer field testing:** Build out the modes in [game-modes-concept.md](game-modes-concept.md) alongside `Ghost Map` / `Blind Ride` and validate on real outdoor rides in summer.

## Release Checklist

- Replace `applicationId` (`com.example.gidon`) and configure release signing (release builds currently use the debug key).
- Remove `ACCESS_BACKGROUND_LOCATION` if foreground-service location remains sufficient.
- Review Google Play Families policy and KVKK/GDPR compliance for on-device location storage.
- Review tile/routing/geocoding usage policies for OSM, CyclOSM, Bike OSRM, and Nominatim, or switch to dedicated providers for production traffic.
