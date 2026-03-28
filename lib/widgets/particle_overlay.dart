import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Full-screen particle burst overlay. Place in a Stack above the Scaffold.
/// Fades out and becomes invisible after ~900 ms. Wrap in a conditional to
/// remove it from the tree after the animation completes.
class ParticleOverlay extends StatefulWidget {
  const ParticleOverlay({super.key});

  @override
  State<ParticleOverlay> createState() => _ParticleOverlayState();
}

class _ParticleOverlayState extends State<ParticleOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = math.Random();
    _particles = List.generate(36, (_) => _Particle.random(rng));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final origin = Offset(size.width / 2, size.height * 0.44);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(
          painter: _ParticlePainter(_particles, _ctrl.value, origin),
          size: Size.infinite,
        ),
      ),
    );
  }
}

// ── Particle data ─────────────────────────────────────────────────────────────

enum _Shape { circle, leaf, sparkle }

class _Particle {
  final double angle;
  final double speed;
  final double radius;
  final Color color;
  final _Shape shape;
  final double spin;
  final double delay;

  const _Particle({
    required this.angle,
    required this.speed,
    required this.radius,
    required this.color,
    required this.shape,
    required this.spin,
    required this.delay,
  });

  static const _colors = [
    Color(0xFF3da666),
    Color(0xFF1a5c3a),
    Color(0xFF6fcf8e),
    Color(0xFF2d7a4f),
    Color(0xFFb8e6c8),
    Color(0xFFc9a84c),
    Color(0xFFe8c96a),
    Color(0xFF4a6741),
  ];

  factory _Particle.random(math.Random rng) {
    final shapeIdx = rng.nextInt(10);
    return _Particle(
      angle: rng.nextDouble() * math.pi * 2,
      speed: 90 + rng.nextDouble() * 240,
      radius: 3.5 + rng.nextDouble() * 6,
      color: _colors[rng.nextInt(_colors.length)],
      shape: shapeIdx < 4
          ? _Shape.circle
          : shapeIdx < 8
              ? _Shape.leaf
              : _Shape.sparkle,
      spin: (rng.nextDouble() - 0.5) * 8,
      delay: rng.nextDouble() * 0.18,
    );
  }
}

// ── Painter ───────────────────────────────────────────────────────────────────

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Offset origin;

  const _ParticlePainter(this.particles, this.progress, this.origin);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final eased = Curves.easeOut.transform(t);
      final traveled = eased * p.speed;
      final x = origin.dx + math.cos(p.angle) * traveled;
      final y = origin.dy + math.sin(p.angle) * traveled;
      final opacity =
          t < 0.65 ? 1.0 : (1.0 - (t - 0.65) / 0.35).clamp(0.0, 1.0);
      if (opacity <= 0.01) continue;

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.angle + t * p.spin * math.pi);

      switch (p.shape) {
        case _Shape.circle:
          canvas.drawCircle(Offset.zero, p.radius * (1 - t * 0.25), paint);
        case _Shape.leaf:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.radius * 1.4,
              height: p.radius * 2.8,
            ),
            paint,
          );
        case _Shape.sparkle:
          final r = p.radius;
          final path = Path()
            ..moveTo(0, -r * 2)
            ..lineTo(r * 0.4, -r * 0.4)
            ..lineTo(r * 2, 0)
            ..lineTo(r * 0.4, r * 0.4)
            ..lineTo(0, r * 2)
            ..lineTo(-r * 0.4, r * 0.4)
            ..lineTo(-r * 2, 0)
            ..lineTo(-r * 0.4, -r * 0.4)
            ..close();
          canvas.drawPath(path, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}
