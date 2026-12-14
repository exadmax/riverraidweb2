import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../river_raid_game.dart';

/// Animated river: vertical gradient plus drifting wave strokes whose speed
/// follows the current game speed, giving a real sense of forward motion.
class WaterBackground extends PositionComponent with HasGameRef<RiverRaidGame> {
  double _offset = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _offset = (_offset + gameRef.gameSpeed * dt) % 64;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, gameRef.size.x, gameRef.size.y);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D47A1), Color(0xFF1565C0), Color(0xFF1E88E5)],
        ).createShader(rect),
    );
    final wave = Paint()
      ..color = Colors.white.withOpacity(0.13)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (double y = -64 + _offset; y < gameRef.size.y + 64; y += 64) {
      for (double x = 24; x < gameRef.size.x; x += 92) {
        final sway = ((x + y) % 3) * 6;
        final path = Path()
          ..moveTo(x + sway, y)
          ..quadraticBezierTo(x + 14 + sway, y - 7, x + 28 + sway, y)
          ..quadraticBezierTo(x + 42 + sway, y + 7, x + 56 + sway, y);
        canvas.drawPath(path, wave);
      }
    }
  }
}
