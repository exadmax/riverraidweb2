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
import 'pixel_sprites.dart';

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
    position.x =
        position.x.clamp(playerSize / 2, gameRef.size.x - playerSize / 2);
    position.y =
        position.y.clamp(playerSize / 2, gameRef.size.y - playerSize / 2);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Blink while invulnerable after a hit.
    if (gameRef.isPlayerInvulnerable && (_flameTimer * 12).floor().isEven) {
      canvas.saveLayer(
          null, Paint()..color = Colors.white.withValues(alpha: 0.35));
      _drawJet(canvas);
      canvas.restore();
      return;
    }
    _drawJet(canvas);
  }

  void _drawJet(Canvas canvas) {
    canvas.save();
    // Stepped banking, like a sprite swapping frames instead of rotating
    // smoothly: tilt snaps to fixed arcade angles.
    final steppedTilt = (_tilt / 0.09).round() * 0.09;
    canvas.rotate(steppedTilt);
    // Pixel exhaust flames under the twin booms, flickering in 2 frames.
    final flameOn = (_flameTimer * 18).floor().isEven;
    final flamePaint = Paint()
      ..color = flameOn ? ArcadePalette.orange : ArcadePalette.yellow;
    for (final x in [-9.0, 9.0]) {
      canvas.drawRect(
          Rect.fromLTWH(x - 2, playerSize * 0.42, 4, flameOn ? 10 : 6),
          flamePaint);
      canvas.drawRect(
          Rect.fromLTWH(x - 1, playerSize * 0.42, 2, flameOn ? 6 : 4),
          Paint()..color = ArcadePalette.white);
    }
    drawPixelMap(canvas, playerSprite, planePalette, width: playerSize * 1.25);
    // Spinning propeller: alternating pixel blade frames at the nose.
    final prop = Paint()..color = ArcadePalette.ink;
    final blade = (_flameTimer * 24).floor().isEven;
    if (blade) {
      canvas.drawRect(Rect.fromLTWH(-16, -playerSize * 0.62, 32, 3), prop);
    } else {
      canvas.drawRect(Rect.fromLTWH(-10, -playerSize * 0.62, 20, 3),
          Paint()..color = ArcadePalette.steel);
    }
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
