import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'bullet.dart';
import 'pixel_sprites.dart';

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
    // Pixel-tile grass: 8px checker dither in two arcade greens.
    const tile = 8.0;
    final dark = Paint()..color = ArcadePalette.grassDark;
    final light = Paint()..color = ArcadePalette.grass;
    for (double y = 0; y < terrainHeight; y += tile) {
      for (double x = 0; x < width; x += tile) {
        final checker = ((x / tile).floor() + (y / tile).floor() + seed).isEven;
        canvas.drawRect(Rect.fromLTWH(x, y, tile + 0.6, tile + 0.6),
            checker ? dark : light);
      }
    }
    // Stepped sandy bank + foam pixels along the river edge.
    final bankX = isLeft ? width - 10 : 0.0;
    canvas.drawRect(Rect.fromLTWH(bankX, 0, 10, terrainHeight),
        Paint()..color = ArcadePalette.sand);
    final sandDark = Paint()..color = ArcadePalette.sandDark;
    for (double y = (seed % 3) * 6.0; y < terrainHeight; y += 18) {
      canvas.drawRect(Rect.fromLTWH(bankX + 2, y, 4, 4), sandDark);
    }
    final foam = Paint()..color = ArcadePalette.foam;
    for (double y = (seed % 2) * 8.0; y < terrainHeight; y += 16) {
      canvas.drawRect(Rect.fromLTWH(isLeft ? width - 3 : 0, y, 3, 7), foam);
    }
    // Deterministic pixel trees/rocks from the segment seed.
    final rng = Random(seed * 7919 + (isLeft ? 13 : 29));
    final usable = max(10.0, width - 30);
    for (var i = 0; i < 4; i++) {
      final x = 10 + rng.nextDouble() * usable + (isLeft ? 0 : 12);
      final y = 10 + rng.nextDouble() * (terrainHeight - 20);
      if (rng.nextDouble() < 0.25) {
        drawPixelMap(canvas, rockSprite, naturePalette,
            width: 18, center: Offset(x, y));
      } else {
        drawPixelMap(canvas, treeSprite, naturePalette,
            width: 20, center: Offset(x, y));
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
