import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'effects.dart';
import 'pixel_sprites.dart';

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
    final flash = _flash > 0;
    // Pixel steel deck: plank tiles with rivets, truss rails top/bottom.
    final deck = Paint()
      ..color = flash ? ArcadePalette.white : ArcadePalette.wood;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, bridgeHeight), deck);
    final plankLine = Paint()..color = ArcadePalette.woodDark;
    for (double x = 0; x < width; x += 16) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, bridgeHeight), plankLine);
      canvas.drawRect(Rect.fromLTWH(x + 6, 6, 3, 3), plankLine);
      canvas.drawRect(Rect.fromLTWH(x + 6, bridgeHeight - 9, 3, 3), plankLine);
    }
    final steel = Paint()..color = ArcadePalette.steelDark;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, 5), steel);
    canvas.drawRect(Rect.fromLTWH(0, bridgeHeight - 5, width, 5), steel);
    final rivet = Paint()..color = ArcadePalette.silver;
    for (double x = 6; x < width; x += 16) {
      canvas.drawRect(Rect.fromLTWH(x, 1, 3, 3), rivet);
      canvas.drawRect(Rect.fromLTWH(x, bridgeHeight - 4, 3, 3), rivet);
    }
    // Hazard pixels in the middle + stepped damage cracks as HP drops.
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(width / 2 - 36 + i * 12, bridgeHeight / 2 - 4, 7, 8),
        Paint()..color = i.isEven ? ArcadePalette.yellow : ArcadePalette.ink,
      );
    }
    if (hitPoints < 3) {
      final crack = Paint()..color = ArcadePalette.ink;
      for (var i = 0; i < 5; i++) {
        canvas.drawRect(
            Rect.fromLTWH(width * 0.3 + i * 4, 3 + i * 5, 4, 4), crack);
        if (hitPoints < 2) {
          canvas.drawRect(
              Rect.fromLTWH(width * 0.68 - i * 4, 3 + i * 5, 4, 4), crack);
        }
      }
    }
    // End towers with red pixel caps.
    for (final x in [0.0, width - 16]) {
      canvas.drawRect(Rect.fromLTWH(x, -6, 16, bridgeHeight + 12),
          Paint()..color = ArcadePalette.steel);
      canvas.drawRect(
          Rect.fromLTWH(x, -6, 16, 6), Paint()..color = ArcadePalette.red);
      canvas.drawRect(
          Rect.fromLTWH(x + 3, 8, 4, 4), Paint()..color = ArcadePalette.ink);
      canvas.drawRect(
          Rect.fromLTWH(x + 9, 18, 4, 4), Paint()..color = ArcadePalette.ink);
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
        gameRef.add(
            FloatingScore('+500')..position = position + Vector2(width / 2, 0));
        removeFromParent();
      }
    }
  }
}
