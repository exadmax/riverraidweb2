import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_balance.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'effects.dart';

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

  Paint _body(Color c) =>
      Paint()..color = _flash > 0 ? Colors.white : c;

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final s = enemySize;
    switch (type) {
      case EnemyType.ship:
        // Wake.
        canvas.drawPath(
          Path()
            ..moveTo(-s * 0.3, -s * 0.4)
            ..lineTo(0, -s * 0.85)
            ..lineTo(s * 0.3, -s * 0.4)
            ..close(),
          Paint()..color = Colors.white.withOpacity(0.25),
        );
        // Hull + deck + cabin + mast.
        canvas.drawPath(
          Path()
            ..moveTo(0, s * 0.52)
            ..lineTo(s * 0.42, s * 0.1)
            ..lineTo(s * 0.34, -s * 0.45)
            ..lineTo(-s * 0.34, -s * 0.45)
            ..lineTo(-s * 0.42, s * 0.1)
            ..close(),
          _body(const Color(0xFFB71C1C)),
        );
        canvas.drawRect(
            Rect.fromCenter(
                center: Offset(0, -s * 0.05), width: s * 0.5, height: s * 0.55),
            _body(const Color(0xFFEF5350)));
        canvas.drawRect(
            Rect.fromCenter(
                center: Offset(0, -s * 0.18), width: s * 0.34, height: s * 0.26),
            Paint()..color = const Color(0xFFFFECB3));
        canvas.drawCircle(Offset(0, s * 0.22), 4,
            Paint()..color = const Color(0xFF37474F));
        break;
      case EnemyType.helicopter:
        // Tail + body + canopy.
        canvas.drawRect(
            Rect.fromCenter(
                center: Offset(0, -s * 0.42), width: 7, height: s * 0.5),
            _body(const Color(0xFFF57F17)));
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: s * 0.72, height: s),
            _body(const Color(0xFFFFA000)));
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(0, s * 0.18), width: s * 0.44, height: s * 0.5),
            Paint()..color = const Color(0xFF4FC3F7));
        // Spinning main rotor (angle from timer) + tail rotor.
        final rotor = Paint()
          ..color = Colors.white.withOpacity(0.85)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        final a = _timer * 28;
        canvas.drawLine(Offset(cos(a) * -s * 0.62, sin(a) * -s * 0.18),
            Offset(cos(a) * s * 0.62, sin(a) * s * 0.18), rotor);
        canvas.drawCircle(Offset.zero, 4, Paint()..color = Colors.black54);
        break;
      case EnemyType.jet:
        // Enemy jet pointing down (toward the player), swept wings.
        final wing = _body(const Color(0xFF6A1B9A));
        for (final sign in [-1, 1]) {
          canvas.drawPath(
            Path()
              ..moveTo(sign * 3, -s * 0.05)
              ..lineTo(sign * s * 0.55, -s * 0.38)
              ..lineTo(sign * s * 0.55, -s * 0.22)
              ..lineTo(sign * 4, s * 0.12)
              ..close(),
            wing,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(0, s * 0.58)
            ..quadraticBezierTo(s * 0.2, 0, s * 0.15, -s * 0.45)
            ..lineTo(-s * 0.15, -s * 0.45)
            ..quadraticBezierTo(-s * 0.2, 0, 0, s * 0.58)
            ..close(),
          _body(const Color(0xFF8E24AA)),
        );
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(0, s * 0.16), width: 10, height: 18),
            Paint()..color = const Color(0xFFFFCC80));
        // Exhaust flames.
        final flicker = 6 + sin(_timer * 42) * 3;
        canvas.drawPath(
          Path()
            ..moveTo(-4, -s * 0.45)
            ..lineTo(0, -s * 0.45 - flicker)
            ..lineTo(4, -s * 0.45)
            ..close(),
          Paint()..color = Colors.deepOrangeAccent,
        );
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
        gameRef.add(Explosion(color: _colorFor(type))
          ..position = position.clone());
        gameRef.add(FloatingScore('+$scoreValue')
          ..position = position.clone());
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
