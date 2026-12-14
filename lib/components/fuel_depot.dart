import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'effects.dart';
import 'pixel_sprites.dart';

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
    // Blinking pixel outline so players spot fuel early, arcade style.
    if ((_timer * 4).floor().isEven) {
      final outline = Paint()
        ..color = ArcadePalette.yellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset.zero,
            width: depotWidth + 12,
            height: depotHeight + 12),
        outline,
      );
    }
    drawPixelMap(canvas, fuelSprite, fuelPalette, width: depotWidth + 8);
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
