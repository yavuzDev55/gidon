import 'package:flutter_test/flutter_test.dart';
import 'package:gidon/services/location/gps_point.dart';
import 'package:gidon/services/location/ride_stats_calculator.dart';
import 'package:gidon/services/scoring/level_calculator.dart';
import 'package:gidon/services/scoring/profile_service.dart';
import 'package:gidon/services/scoring/score_calculator.dart';

GpsPoint _point({
  required double lat,
  double lng = 29.0,
  double speedMs = 3.5,
  double accuracy = 5,
  required DateTime time,
}) {
  return GpsPoint()
    ..rideId = 'score-test'
    ..latitude = lat
    ..longitude = lng
    ..altitude = 0
    ..speed = speedMs
    ..accuracy = accuracy
    ..timestamp = time.toUtc();
}

void main() {
  final t0 = DateTime.utc(2026, 6, 1, 10, 0, 0);

  group('ScoreCalculator', () {
    test('returns empty result when fewer than 2 accurate points exist', () {
      final points = [
        _point(lat: 41.0, time: t0),
        _point(lat: 41.01, accuracy: 25, time: t0.add(const Duration(seconds: 5))),
      ];

      final result = ScoreCalculator.evaluate(points);
      expect(result.totalXp, 0);
      expect(result.currentCombinedMultiplier, 1);
      expect(result.currentActiveMultipliers, isEmpty);
    });

    test('computes base distance, elevation, and duration XP without multipliers', () {
      // 0.009 deg latitude is ~1000.75m; 12.6 km/h (3.5 m/s) stays below
      // both consistency (15 km/h) and high-speed (20 km/h) thresholds.
      final points = [
        _point(lat: 41.000, speedMs: 3.5, time: t0),
        _point(
          lat: 41.009,
          speedMs: 3.5,
          time: t0.add(const Duration(minutes: 20)),
        ),
      ];

      final distKm = RideStatsCalculator.distanceBetweenMeters(
        points[0],
        points[1],
      ) / 1000;
      final result = ScoreCalculator.evaluate(
        points,
        elevationGainMetersOverride: 50,
      );

      expect(result.distanceXp, (distKm * 25).round());
      expect(result.elevationXp, 40); // (50 / 10) * 8
      expect(result.durationXp, 6); // (20 / 10) * 3
      expect(result.averageMultiplier, closeTo(1.0, 0.001));
      expect(result.currentActiveMultipliers, isEmpty);
    });

    test('applies High Speed x3 multiplier at >= 20 km/h', () {
      final points = [
        _point(lat: 41.000, speedMs: 6.0, time: t0), // 21.6 km/h
        _point(
          lat: 41.0045, // ~500m (< 1000m consistency threshold)
          speedMs: 6.0,
          time: t0.add(const Duration(minutes: 2)),
        ),
      ];

      final result = ScoreCalculator.evaluate(points, elevationGainMetersOverride: 0);

      expect(result.averageMultiplier, closeTo(3.0, 0.001));
      expect(result.currentCombinedMultiplier, 3.0);
      expect(result.currentActiveMultipliers.map((m) => m.id), ['high_speed']);
    });

    test('applies Consistency x2 and combines with High Speed for x6', () {
      // Three ~556m segments:
      // 1) >= 15 km/h (556m streak < 1000m) -> x1
      // 2) >= 15 km/h (1112m streak >= 1000m) -> Consistency x2
      // 3) >= 20 km/h (1668m streak >= 1000m) -> High Speed x3 * Consistency x2 = x6
      final points = [
        _point(lat: 41.000, speedMs: 4.5, time: t0),
        _point(
          lat: 41.005,
          speedMs: 4.5,
          time: t0.add(const Duration(minutes: 2)),
        ),
        _point(
          lat: 41.010,
          speedMs: 4.5,
          time: t0.add(const Duration(minutes: 4)),
        ),
        _point(
          lat: 41.015,
          speedMs: 6.0,
          time: t0.add(const Duration(minutes: 6)),
        ),
      ];

      final result = ScoreCalculator.evaluate(points, elevationGainMetersOverride: 0);

      expect(result.currentCombinedMultiplier, 6.0);
      expect(
        result.currentActiveMultipliers.map((m) => m.id).toSet(),
        {'high_speed', 'consistency'},
      );
      expect(result.averageMultiplier, closeTo(3.0, 0.05));
    });
  });

  group('LevelCalculator & ProfileService.computeProgression', () {
    test('xpRequiredForLevel scales linearly by 50 XP per level', () {
      expect(LevelCalculator.xpRequiredForLevel(1), 100);
      expect(LevelCalculator.xpRequiredForLevel(2), 150);
      expect(LevelCalculator.xpRequiredForLevel(3), 200);
    });

    test('stays on current level when XP is below threshold', () {
      final res = ProfileService.computeProgression(
        currentLevel: 1,
        currentXp: 30,
        xpToAdd: 50,
      );

      expect(res.level, 1);
      expect(res.xp, 80);
      expect(res.levelsGained, 0);
    });

    test('advances exact level boundary with zero remainder', () {
      final res = ProfileService.computeProgression(
        currentLevel: 1,
        currentXp: 40,
        xpToAdd: 60,
      );

      expect(res.level, 2);
      expect(res.xp, 0);
      expect(res.levelsGained, 1);
    });

    test('rolls over across multiple levels', () {
      // Level 1 needs 100, Level 2 needs 150 -> 20 + 250 = 270 -> Level 3 with 20 XP
      final res = ProfileService.computeProgression(
        currentLevel: 1,
        currentXp: 20,
        xpToAdd: 250,
      );

      expect(res.level, 3);
      expect(res.xp, 20);
      expect(res.levelsGained, 2);
    });
  });
}
