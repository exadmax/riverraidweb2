import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_balance.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'effects.dart';
import 'pixel_sprites.dart';

enum EnemyType { ship, helicopter, jet }

class Enemy extends PositionComponent
    with HasGameRef<RiverRaidGame>, CollisionCallbacks {
  /// Kept for API compatibility; movement uses the live game speed so
  /// already-spawned enemies accelerate together with the river.
  final double gameSpeed;
  final EnemyType type;
  final double enemySize;
  final int scoreValue;
  final double speedMultiplier;
  int hitPoints;
  double _timer = 0;
  double _baseX = 0;
  double _flash = 0;

  Enemy({required this.gameSpeed, required this.type})
      : enemySize = _sizeFor(type),
        scoreValue = _scoreFor(type),
        speedMultiplier = _speedFor(type),
        hitPoints = type == EnemyType.jet ? 1 : 2;

  factory Enemy.random(
      {required double gameSpeed, required Random random, int level = 1}) {
    final weights = GameBalance.enemyWeightsForLevel(level);
    final roll = random.nextDouble();
    final type = roll < weights[0]
        ? EnemyType.ship
        : (roll < weights[0] + weights[1]
            ? EnemyType.helicopter
            : EnemyType.jet);
    return Enemy(gameSpeed: gameSpeed, type: type);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    width = enemySize;
    height = enemySize;
    anchor = Anchor.center;
    _baseX = position.x;
    add(RectangleHitbox(
      size: Vector2(enemySize * 0.78, enemySize * 0.78),
      position: Vector2(enemySize * 0.11, enemySize * 0.11),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;
    if (_flash > 0) _flash -= dt;
    position.y += gameRef.gameSpeed * speedMultiplier * dt;
    if (type == EnemyType.helicopter) {
      position.x = _baseX + sin(_timer * 2.6) * 26;
    } else if (type == EnemyType.jet) {
      position.x = _baseX + sin(_timer * 1.4) * 10;
    }
    if (position.y > gameRef.size.y + 100) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final s = enemySize;
    switch (type) {
      case EnemyType.ship:
        // Pixel wake: stepped foam chevrons behind the stern.
        final foam = Paint()..color = ArcadePalette.foam;
        for (var i = 0; i < 3; i++) {
          final y = -s * 0.55 - i * 7;
          final w = 8.0 + i * 7;
          canvas.drawRect(Rect.fromLTWH(-w, y, 6, 3), foam);
          canvas.drawRect(Rect.fromLTWH(w - 6, y, 6, 3), foam);
        }
        drawPixelMap(canvas, shipSprite, planePalette,
            width: s * 1.05, flash: _flash > 0);
        break;
      case EnemyType.helicopter:
        drawPixelMap(canvas, helicopterSprite, planePalette,
            width: s * 1.15, flash: _flash > 0);
        // Rotor as pixel blades alternating frames (no smooth spin).
        final rotor = Paint()..color = ArcadePalette.ink;
        final frame = (_timer * 20).floor() % 4;
        final reach = [s * 0.72, s * 0.5, s * 0.3, s * 0.5][frame];
        canvas.drawRect(Rect.fromLTWH(-reach, -s * 0.52, reach * 2, 3), rotor);
        canvas.drawRect(Rect.fromLTWH(-2, -s * 0.56, 4, 4),
            Paint()..color = ArcadePalette.red);
        break;
      case EnemyType.jet:
        // Pixel exhaust flicker above the tail.
        if ((_timer * 18).floor().isEven) {
          canvas.drawRect(Rect.fromLTWH(-2, -s * 0.72, 4, 8),
              Paint()..color = ArcadePalette.orange);
        }
        drawPixelMap(canvas, enemyPlaneSprite, planePalette,
            width: s * 1.3, flash: _flash > 0);
        break;
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet) {
      other.removeFromParent();
      hitPoints -= 1;
      _flash = 0.08;
      if (hitPoints <= 0) {
        gameRef.addScore(scoreValue);
        gameRef.add(
            Explosion(color: _colorFor(type))..position = position.clone());
        gameRef.add(FloatingScore('+$scoreValue')..position = position.clone());
        removeFromParent();
      }
    }
  }
}

double _sizeFor(EnemyType type) {
  switch (type) {
    case EnemyType.ship:
      return 40;
    case EnemyType.helicopter:
      return 38;
    case EnemyType.jet:
      return 34;
  }
}

int _scoreFor(EnemyType type) {
  switch (type) {
    case EnemyType.ship:
      return 100;
    case EnemyType.helicopter:
      return 150;
    case EnemyType.jet:
      return 200;
  }
}

double _speedFor(EnemyType type) {
  switch (type) {
    case EnemyType.ship:
      return 0.92;
    case EnemyType.helicopter:
      return 0.85;
    case EnemyType.jet:
      return 1.28;
  }
}

Color _colorFor(EnemyType type) {
  switch (type) {
    case EnemyType.ship:
      return const Color(0xFFD32F2F);
    case EnemyType.helicopter:
      return const Color(0xFFFFA000);
    case EnemyType.jet:
      return const Color(0xFF7B1FA2);
  }
}
