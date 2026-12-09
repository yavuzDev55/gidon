import 'package:flutter_test/flutter_test.dart';
import 'package:gidon/services/location/gps_point.dart';
import 'package:gidon/services/location/ride_stats_calculator.dart';

GpsPoint _point({
  required double lat,
  required double lng,
  double alt = 10,
  double speedMs = 5,
  double accuracy = 5,
  required DateTime time,
}) {
  return GpsPoint()
    ..rideId = 'test-ride'
    ..latitude = lat
    ..longitude = lng
    ..altitude = alt
    ..speed = speedMs
    ..accuracy = accuracy
    ..timestamp = time.toUtc();
}

void main() {
  final t0 = DateTime.utc(2026, 6, 1, 9, 0, 0);

  group('RideStatsCalculator', () {
    test('distanceBetweenMeters computes haversine distance accurately', () {
      final a = _point(lat: 41.000, lng: 29.000, time: t0);
      final same = _point(lat: 41.000, lng: 29.000, time: t0);
      final north = _point(lat: 41.001, lng: 29.000, time: t0);

      expect(RideStatsCalculator.distanceBetweenMeters(a, same), 0);
      expect(
        RideStatsCalculator.distanceBetweenMeters(a, north),
        closeTo(111.2, 0.5),
      );
    });

    test('totalDistanceMeters ignores inaccurate readings and <3m jitter', () {
      final points = [
        _point(lat: 41.00000, lng: 29.00000, time: t0),
        // ~1.1m jitter — below the 3m noise threshold
        _point(
          lat: 41.00001,
          lng: 29.00000,
          time: t0.add(const Duration(seconds: 2)),
        ),
        // Poor accuracy (> 15m) — ignored completely
        _point(
          lat: 41.00500,
          lng: 29.00000,
          accuracy: 25,
          time: t0.add(const Duration(seconds: 4)),
        ),
        // Valid ~111.2m move from the first accepted point
        _point(
          lat: 41.00100,
          lng: 29.00000,
          time: t0.add(const Duration(seconds: 20)),
        ),
      ];

      expect(
        RideStatsCalculator.totalDistanceMeters(points),
        closeTo(111.2, 0.5),
      );
    });

    test('movingDuration excludes stretches <5 km/h lasting 30s or longer', () {
      final points = [
        _point(lat: 41.000, lng: 29.0, speedMs: 5.0, time: t0),
        _point(
          lat: 41.001,
          lng: 29.0,
          speedMs: 0.5, // 1.8 km/h (slow streak starts from t0)
          time: t0.add(const Duration(seconds: 10)),
        ),
        _point(
          lat: 41.001,
          lng: 29.0,
          speedMs: 0.5,
          time: t0.add(const Duration(seconds: 20)),
        ),
        _point(
          lat: 41.001,
          lng: 29.0,
          speedMs: 0.5, // 30s slow -> excluded
          time: t0.add(const Duration(seconds: 30)),
        ),
        _point(
          lat: 41.001,
          lng: 29.0,
          speedMs: 0.5, // 45s slow -> excluded
          time: t0.add(const Duration(seconds: 45)),
        ),
        _point(
          lat: 41.002,
          lng: 29.0,
          speedMs: 5.0, // resumes moving (+10s)
          time: t0.add(const Duration(seconds: 55)),
        ),
      ];

      expect(
        RideStatsCalculator.movingDuration(points),
        const Duration(seconds: 30),
      );
    });

    test('movingDuration keeps brief slowdowns shorter than 30 seconds', () {
      final points = [
        _point(lat: 41.000, lng: 29.0, speedMs: 5.0, time: t0),
        _point(
          lat: 41.001,
          lng: 29.0,
          speedMs: 1.0,
          time: t0.add(const Duration(seconds: 10)),
        ),
        _point(
          lat: 41.001,
          lng: 29.0,
          speedMs: 1.0,
          time: t0.add(const Duration(seconds: 20)),
        ),
        _point(
          lat: 41.002,
          lng: 29.0,
          speedMs: 5.0,
          time: t0.add(const Duration(seconds: 29)),
        ),
      ];

      expect(
        RideStatsCalculator.movingDuration(points),
        const Duration(seconds: 29),
      );
    });

    test('elevationGainFromValues applies 3m hysteresis and ignores descents', () {
      // +2m (noise), -2m (noise), +5m (counted), -6m (descent updates ref),
      // +4m (counted) -> total gain = 9m
      final gain = RideStatsCalculator.elevationGainFromValues([
        100,
        102,
        100,
        105,
        99,
        103,
      ]);

      expect(gain, 9);
    });

    test('sampleRouteForElevation spaces points and keeps endpoints', () {
      final points = [
        _point(lat: 41.0000, lng: 29.0, time: t0),
        // ~22m from start (< 50m interval)
        _point(
          lat: 41.0002,
          lng: 29.0,
          time: t0.add(const Duration(seconds: 5)),
        ),
        // ~66m from start (>= 50m interval -> kept)
        _point(
          lat: 41.0006,
          lng: 29.0,
          time: t0.add(const Duration(seconds: 10)),
        ),
        // ~89m from start (< 50m from previous kept, but last endpoint -> kept)
        _point(
          lat: 41.0008,
          lng: 29.0,
          time: t0.add(const Duration(seconds: 15)),
        ),
      ];

      final sampled = RideStatsCalculator.sampleRouteForElevation(
        points,
        intervalMeters: 50,
      );

      expect(sampled.length, 3);
      expect(sampled.first.latitude, 41.0000);
      expect(sampled[1].latitude, 41.0006);
      expect(sampled.last.latitude, 41.0008);
    });

    test('filterForDisplay removes poor accuracy and <3m jitter', () {
      final points = [
        _point(lat: 41.00000, lng: 29.0, time: t0),
        _point(
          lat: 41.00001,
          lng: 29.0,
          time: t0.add(const Duration(seconds: 2)),
        ),
        _point(
          lat: 41.00100,
          lng: 29.0,
          accuracy: 30,
          time: t0.add(const Duration(seconds: 4)),
        ),
        _point(
          lat: 41.00050,
          lng: 29.0,
          time: t0.add(const Duration(seconds: 6)),
        ),
      ];

      final filtered = RideStatsCalculator.filterForDisplay(points);
      expect(filtered.map((p) => p.latitude).toList(), [41.00000, 41.00050]);
    });

    test('RideSummary.fromPoints honors terrain elevation override', () {
      final points = [
        _point(lat: 41.000, lng: 29.0, alt: 10, speedMs: 5, time: t0),
        _point(
          lat: 41.005,
          lng: 29.0,
          alt: 50, // raw GPS gain = 40m
          speedMs: 5,
          time: t0.add(const Duration(minutes: 2)),
        ),
      ];

      final withOverride = RideSummary.fromPoints(
        points,
        elevationGainOverrideMeters: 12.5,
      );
      expect(withOverride.elevationGainMeters, 12.5);

      final withoutOverride = RideSummary.fromPoints(points);
      expect(withoutOverride.elevationGainMeters, 40.0);
    });
  });
}
