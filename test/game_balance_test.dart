import 'package:flutter_test/flutter_test.dart';
import 'package:riverraidweb2/game_balance.dart';

void main() {
  group('GameBalance', () {
    test('speed grows but never exceeds the cap', () {
      expect(GameBalance.speedForElapsed(0), GameBalance.baseSpeed);
      expect(GameBalance.speedForElapsed(60),
          greaterThan(GameBalance.speedForElapsed(10)));
      expect(GameBalance.speedForElapsed(100000),
          lessThanOrEqualTo(GameBalance.maxSpeed));
    });

    test('enemy interval tightens with a floor', () {
      expect(GameBalance.enemyIntervalForLevel(5),
          lessThan(GameBalance.enemyIntervalForLevel(1)));
      expect(GameBalance.enemyIntervalForLevel(100), greaterThanOrEqualTo(0.85));
    });

    test('enemy weights always sum to 1 and jets get more common', () {
      for (final level in [1, 3, 6, 20]) {
        final w = GameBalance.enemyWeightsForLevel(level);
        expect(w.fold<double>(0, (a, b) => a + b), closeTo(1, 0.001));
      }
      expect(GameBalance.enemyWeightsForLevel(8)[2],
          greaterThan(GameBalance.enemyWeightsForLevel(1)[2]));
    });

    test('fuel burn stays in a fair band', () {
      expect(GameBalance.fuelBurnPerSecond(GameBalance.baseSpeed),
          closeTo(4.2, 0.01));
      expect(GameBalance.fuelBurnPerSecond(GameBalance.maxSpeed),
          lessThanOrEqualTo(5.8));
    });

    test('level advances every 30 seconds', () {
      expect(GameBalance.levelForElapsed(0), 1);
      expect(GameBalance.levelForElapsed(29), 1);
      expect(GameBalance.levelForElapsed(30), 2);
      expect(GameBalance.levelForElapsed(95), 4);
    });
  });
}
