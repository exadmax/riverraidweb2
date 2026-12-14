import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Lightweight particle explosion (no assets, capped particle count).
class Explosion extends PositionComponent {
  final Color color;
  final Random _random = Random();
  final List<_Particle> _particles = [];
  double _age = 0;
  static const double _life = 0.55;

  Explosion({required this.color, int count = 22}) {
    for (var i = 0; i < count; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final speed = 40 + _random.nextDouble() * 150;
      _particles.add(_Particle(
        velocity: Offset(cos(angle) * speed, sin(angle) * speed),
        radius: 2 + _random.nextDouble() * 4,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    for (final p in _particles) {
      p.offset += p.velocity * dt;
      p.velocity *= (1 - dt * 2.2).clamp(0, 1);
    }
    if (_age >= _life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final fade = (1 - _age / _life).clamp(0.0, 1.0);
    final paint = Paint()..color = color.withOpacity(fade);
    final core = Paint()..color = Colors.white.withOpacity(fade * 0.9);
    canvas.drawCircle(Offset.zero, 16 * (1 - fade) + 6, core);
    for (final p in _particles) {
      canvas.drawCircle(p.offset, p.radius * fade + 0.5, paint);
    }
  }
}

class _Particle {
  Offset offset = Offset.zero;
  Offset velocity;
  final double radius;
  _Particle({required this.velocity, required this.radius});
}

/// Score popup that floats up and fades.
class FloatingScore extends PositionComponent {
  final String text;
  double _age = 0;
  FloatingScore(this.text);

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    position.y -= 42 * dt;
    if (_age > 0.8) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final fade = (1 - _age / 0.8).clamp(0.0, 1.0);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.amberAccent.withOpacity(fade),
          fontSize: 16,
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  }
}
