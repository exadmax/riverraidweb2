import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'effects.dart';

/// Classic River Raid behaviour: fly over it to refuel gradually,
/// shoot it (carefully!) for points and lose the fuel.
class FuelDepot extends PositionComponent
    with HasGameRef<RiverRaidGame>, CollisionCallbacks {
  final double gameSpeed; // kept for API compatibility; live speed is used
  static const double depotWidth = 58.0;
  static const double depotHeight = 42.0;
  double _timer = 0;

  FuelDepot({required this.gameSpeed});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(depotWidth, depotHeight);
    anchor = Anchor.center;
    add(RectangleHitbox(size: Vector2(depotWidth, depotHeight)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;
    position.y += gameRef.gameSpeed * dt;
    if (position.y > gameRef.size.y + 100) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final pulse = 0.5 + 0.5 * sin(_timer * 5);
    // Glow so players spot fuel early.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero,
            width: depotWidth + 10 + pulse * 6,
            height: depotHeight + 10 + pulse * 6),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.orange.withOpacity(0.18 + pulse * 0.12),
    );
    // Tank body with rounded ends, bands and a cap.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero, width: depotWidth, height: depotHeight),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFFEF6C00),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: const Offset(0, -8), width: depotWidth - 8, height: 12),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFFA726),
    );
    final band = Paint()..color = Colors.black87;
    canvas.drawRect(
        Rect.fromCenter(center: const Offset(-16, 0), width: 5, height: depotHeight),
        band);
    canvas.drawRect(
        Rect.fromCenter(center: const Offset(16, 0), width: 5, height: depotHeight),
        band);
    final painter = TextPainter(
      text: const TextSpan(
        text: 'FUEL',
        style: TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2 + 4));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet) {
      other.removeFromParent();
      gameRef.addScore(80);
      gameRef.add(Explosion(color: Colors.deepOrange, count: 28)
        ..position = position.clone());
      gameRef.add(FloatingScore('+80')..position = position.clone());
      removeFromParent();
    }
  }
}
