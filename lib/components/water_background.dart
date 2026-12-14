import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';
import 'pixel_sprites.dart';

/// 1942-style river: flat arcade blue with scrolling pixel wave dashes and
/// sparkle dither, moving at the live game speed.
class WaterBackground extends PositionComponent with HasGameRef<RiverRaidGame> {
  double _offset = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _offset = (_offset + gameRef.gameSpeed * dt) % 48;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, gameRef.size.x, gameRef.size.y),
      Paint()..color = ArcadePalette.water,
    );
    // Darker pixel bands for depth, scrolling with the river.
    final band = Paint()..color = ArcadePalette.waterDark;
    for (double y = -48 + _offset; y < gameRef.size.y + 48; y += 48) {
      canvas.drawRect(Rect.fromLTWH(0, y, gameRef.size.x, 10), band);
    }
    // Wave dashes: short hard-edged pixel strokes, offset per row.
    final wave = Paint()..color = ArcadePalette.waterLight;
    final foam = Paint()..color = ArcadePalette.foam;
    var row = 0;
    for (double y = -48 + _offset; y < gameRef.size.y + 48; y += 24, row++) {
      for (double x = (row.isEven ? 18 : 54); x < gameRef.size.x; x += 72) {
        canvas.drawRect(Rect.fromLTWH(x, y, 16, 3), wave);
        canvas.drawRect(Rect.fromLTWH(x + 4, y + 5, 8, 3), foam);
      }
    }
  }
}
