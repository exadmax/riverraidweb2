import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';

class Terrain extends PositionComponent
    with HasGameRef<RiverRaidGame>, CollisionCallbacks {
  final double width;
  final double gameSpeed; // kept for API compatibility; live speed is used
  final bool isLeft;
  final int seed;

  static const double terrainHeight = 72.0;

  Terrain({
    required this.width,
    required this.gameSpeed,
    required this.isLeft,
    this.seed = 0,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(width, terrainHeight);
    anchor = Anchor.topLeft;
    add(RectangleHitbox(size: Vector2(width, terrainHeight)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += gameRef.gameSpeed * dt;
    if (position.y > gameRef.size.y + 100) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final rect = Rect.fromLTWH(0, 0, width, terrainHeight);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
          end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
          colors: const [Color(0xFF1B5E20), Color(0xFF388E3C)],
        ).createShader(rect),
    );
    // Sandy bank along the river edge.
    final bankX = isLeft ? width - 9 : 0.0;
    canvas.drawRect(Rect.fromLTWH(bankX, 0, 9, terrainHeight),
        Paint()..color = const Color(0xFFD7B98A));
    canvas.drawRect(
        Rect.fromLTWH(isLeft ? width - 3 : 0, 0, 3, terrainHeight),
        Paint()..color = Colors.white.withOpacity(0.35));

    // Deterministic trees/rocks from the segment seed (stable, cheap).
    final rng = Random(seed * 7919 + (isLeft ? 13 : 29));
    final trunk = Paint()..color = const Color(0xFF5D4037);
    final canopy = Paint()..color = const Color(0xFF2E7D32);
    final canopyLight = Paint()..color = const Color(0xFF66BB6A);
    final rock = Paint()..color = const Color(0xFF90A4AE);
    final usable = max(10.0, width - 26);
    for (var i = 0; i < 4; i++) {
      final x = 8 + rng.nextDouble() * usable + (isLeft ? 0 : 14);
      final y = 8 + rng.nextDouble() * (terrainHeight - 16);
      if (rng.nextDouble() < 0.25) {
        canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 14, height: 9), rock);
      } else {
        canvas.drawRect(Rect.fromLTWH(x - 1.5, y, 3, 7), trunk);
        canvas.drawCircle(Offset(x, y - 4), 8, canopy);
        canvas.drawCircle(Offset(x - 3, y - 8), 5, canopyLight);
      }
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet) other.removeFromParent();
  }
}
