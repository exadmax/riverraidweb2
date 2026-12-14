import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'pixel_sprites.dart';

class Bullet extends PositionComponent
    with HasGameRef<RiverRaidGame>, CollisionCallbacks {
  static const double speed = 560.0;
  static const double bulletWidth = 4.0;
  static const double bulletHeight = 16.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(bulletWidth, bulletHeight);
    anchor = Anchor.center;
    add(RectangleHitbox(size: Vector2(bulletWidth, bulletHeight)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= speed * dt;
    if (position.y < -50) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Arcade tracer: white-hot pixel core, yellow body, orange tail.
    canvas.drawRect(Rect.fromLTWH(-2, -9, 4, 6),
        Paint()..color = ArcadePalette.white);
    canvas.drawRect(Rect.fromLTWH(-2, -3, 4, 8),
        Paint()..color = ArcadePalette.yellow);
    canvas.drawRect(Rect.fromLTWH(-1, 5, 2, 5),
        Paint()..color = ArcadePalette.orange);
  }

}
