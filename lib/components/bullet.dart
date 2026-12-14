import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';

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
    // Glow halo + bright tracer core.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 10, height: 22),
        const Radius.circular(5),
      ),
      Paint()..color = Colors.amber.withOpacity(0.28),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero, width: bulletWidth, height: bulletHeight),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.yellowAccent,
    );
    canvas.drawCircle(const Offset(0, -6), 2.2, Paint()..color = Colors.white);
  }
}
