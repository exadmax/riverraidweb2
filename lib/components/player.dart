import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'enemy.dart';
import 'fuel_depot.dart';
import 'terrain.dart';
import 'bridge.dart';

class Player extends PositionComponent
    with HasGameRef<RiverRaidGame>, CollisionCallbacks {
  static const double speed = 320.0;
  static const double playerSize = 42.0;

  double fuel = 100.0;
  bool moveLeft = false;
  bool moveRight = false;
  bool moveUp = false;
  bool moveDown = false;

  double shootCooldown = 0;
  static const double shootInterval = 0.18;
  double _tilt = 0;
  double _flameTimer = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    width = playerSize;
    height = playerSize;
    anchor = Anchor.center;
    // Forgiving hitbox: fuselage only, wingtips can graze obstacles.
    add(RectangleHitbox(
      size: Vector2(playerSize * 0.45, playerSize * 0.8),
      position: Vector2(playerSize * 0.275, playerSize * 0.1),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (shootCooldown > 0) shootCooldown -= dt;
    _flameTimer += dt;

    final dx = (moveRight ? 1 : 0) - (moveLeft ? 1 : 0);
    final dy = (moveDown ? 1 : 0) - (moveUp ? 1 : 0);
    if (dx != 0 && dy != 0) {
      position.x += dx * speed * 0.7071 * dt;
      position.y += dy * speed * 0.7071 * dt;
    } else {
      position.x += dx * speed * dt;
      position.y += dy * speed * dt;
    }
    _tilt += ((dx * 0.28) - _tilt) * min(1, dt * 10);
    position.x = position.x.clamp(playerSize / 2, gameRef.size.x - playerSize / 2);
    position.y = position.y.clamp(playerSize / 2, gameRef.size.y - playerSize / 2);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Blink while invulnerable after a hit.
    if (gameRef.isPlayerInvulnerable &&
        (_flameTimer * 12).floor().isEven) {
      canvas.saveLayer(null, Paint()..color = Colors.white.withOpacity(0.35));
      _drawJet(canvas);
      canvas.restore();
      return;
    }
    _drawJet(canvas);
  }

  void _drawJet(Canvas canvas) {
    canvas.save();
    canvas.rotate(_tilt);
    const s = playerSize;
    // Engine flame (flickers, longer when climbing).
    final flame = 10 + sin(_flameTimer * 40) * 4 + (moveUp ? 8 : 0);
    final flamePath = Path()
      ..moveTo(-5, s * 0.42)
      ..lineTo(0, s * 0.42 + flame)
      ..lineTo(5, s * 0.42)
      ..close();
    canvas.drawPath(flamePath, Paint()..color = Colors.orangeAccent);
    canvas.drawPath(
      Path()
        ..moveTo(-2.5, s * 0.42)
        ..lineTo(0, s * 0.42 + flame * 0.6)
        ..lineTo(2.5, s * 0.42)
        ..close(),
      Paint()..color = Colors.yellowAccent,
    );
    // Swept wings.
    final wing = Paint()..color = const Color(0xFF2E7D32);
    for (final sign in [-1, 1]) {
      canvas.drawPath(
        Path()
          ..moveTo(sign * 4, 0)
          ..lineTo(sign * s * 0.52, s * 0.34)
          ..lineTo(sign * s * 0.52, s * 0.46)
          ..lineTo(sign * 5, s * 0.34)
          ..close(),
        wing,
      );
      canvas.drawCircle(
          Offset(sign * s * 0.46, s * 0.36), 3, Paint()..color = Colors.redAccent);
    }
    // Fuselage with shading stripe.
    canvas.drawPath(
      Path()
        ..moveTo(0, -s * 0.55)
        ..quadraticBezierTo(s * 0.2, -s * 0.1, s * 0.16, s * 0.45)
        ..lineTo(-s * 0.16, s * 0.45)
        ..quadraticBezierTo(-s * 0.2, -s * 0.1, 0, -s * 0.55)
        ..close(),
      Paint()..color = const Color(0xFF43A047),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -s * 0.55)
        ..quadraticBezierTo(s * 0.08, 0, s * 0.05, s * 0.45)
        ..lineTo(-s * 0.05, s * 0.45)
        ..quadraticBezierTo(-s * 0.08, 0, 0, -s * 0.55)
        ..close(),
      Paint()..color = const Color(0xFF66BB6A),
    );
    // Cockpit canopy.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -s * 0.18), width: 11, height: 20),
      Paint()..color = const Color(0xFF81D4FA),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-2, -s * 0.24), width: 4, height: 9),
      Paint()..color = Colors.white.withOpacity(0.75),
    );
    canvas.restore();
  }

  void shoot() {
    if (shootCooldown > 0) return;
    shootCooldown = shootInterval;
    gameRef.add(Bullet()..position = position + Vector2(0, -playerSize * 0.55));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Enemy ||
        other is FuelDepot ||
        other is Terrain ||
        other is Bridge) {
      gameRef.handlePlayerCollision(other);
    }
  }
}
