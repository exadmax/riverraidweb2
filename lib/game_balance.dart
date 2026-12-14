import 'dart:math';

/// Pure, testable difficulty curve. Speed and spawn pressure grow quickly at
/// first and then level off, so a long run stays challenging but playable.
class GameBalance {
  static const double baseSpeed = 105;
  static const double maxSpeed = 255;

  static double speedForElapsed(double elapsedSeconds) {
    final t = max(0.0, elapsedSeconds);
    // Asymptotic curve: ~155 at 30s, ~195 at 90s, never above maxSpeed.
    return baseSpeed + (maxSpeed - baseSpeed) * (1 - exp(-t / 75));
  }

  static int levelForElapsed(double elapsedSeconds) =>
      1 + (max(0.0, elapsedSeconds) / 30).floor();

  /// Seconds between enemy spawns; tightens with level but has a floor.
  static double enemyIntervalForLevel(int level) =>
      max(0.85, 2.1 - (level - 1) * 0.18);

  /// Fuel burn per second; slightly higher at speed, capped for fairness.
  static double fuelBurnPerSecond(double speed) => min(5.8,
      4.2 + ((speed - baseSpeed) / (maxSpeed - baseSpeed)).clamp(0, 1) * 1.6);

  /// Chance weights [ship, helicopter, jet] shifting toward faster enemies.
  static List<double> enemyWeightsForLevel(int level) {
    final jet = min(0.42, 0.14 + (level - 1) * 0.045);
    final heli = min(0.38, 0.28 + (level - 1) * 0.015);
    return [1 - jet - heli, heli, jet];
  }
}
