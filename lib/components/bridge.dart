import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'effects.dart';

class Bridge extends PositionComponent
    with HasGameRef<RiverRaidGame>, CollisionCallbacks {
  final double gameSpeed; // kept for API compatibility; live speed is used
  final double width;
  static const double bridgeHeight = 30.0;
  int hitPoints = 3;
  double _flash = 0;

  Bridge({required this.gameSpeed, required this.width});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(width, bridgeHeight);
    anchor = Anchor.topLeft;
    add(RectangleHitbox(size: Vector2(width, bridgeHeight)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_flash > 0) _flash -= dt;
    position.y += gameRef.gameSpeed * dt;
    if (position.y > gameRef.size.y + 100) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final deck = Paint()
      ..color = _flash > 0 ? Colors.white : const Color(0xFF795548);
    canvas.drawRect(Rect.fromLTWH(0, 0, width, bridgeHeight), deck);
    // Planks.
    final plank = Paint()
      ..color = const Color(0xFF4E342E)
      ..strokeWidth = 2;
    for (double x = 8; x < width; x += 18) {
      canvas.drawLine(Offset(x, 2), Offset(x, bridgeHeight - 2), plank);
    }
    // Rails + posts.
    final rail = Paint()
      ..color = const Color(0xFF3E2723)
      ..strokeWidth = 4;
    canvas.drawLine(const Offset(0, 4), Offset(width, 4), rail);
    canvas.drawLine(
        Offset(0, bridgeHeight - 4), Offset(width, bridgeHeight - 4), rail);
    // Hazard stripes in the middle + damage cracks as HP drops.
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(width / 2 - 36 + i * 12, bridgeHeight / 2 - 4, 6, 8),
        Paint()..color = i.isEven ? Colors.amber : Colors.black87,
      );
    }
    if (hitPoints < 3) {
      final crack = Paint()
        ..color = Colors.black54
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(width * 0.3, 2), Offset(width * 0.36, bridgeHeight - 2), crack);
      if (hitPoints < 2) {
        canvas.drawLine(Offset(width * 0.68, 2), Offset(width * 0.6, bridgeHeight - 2), crack);
      }
    }
    // End towers.
    for (final x in [0.0, width - 16]) {
      canvas.drawRect(Rect.fromLTWH(x, -6, 16, bridgeHeight + 12),
          Paint()..color = const Color(0xFF616161));
      canvas.drawRect(Rect.fromLTWH(x, -6, 16, 6),
          Paint()..color = const Color(0xFFB71C1C));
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
        gameRef.addScore(500);
        gameRef.add(Explosion(color: Colors.brown, count: 34)
          ..position = position + Vector2(width / 2, bridgeHeight / 2));
        gameRef.add(FloatingScore('+500')
          ..position = position + Vector2(width / 2, 0));
        removeFromParent();
      }
    }
  }
}
