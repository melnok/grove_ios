import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/grove_colors.dart';

/// Displayed when there are no expenses for today.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          // Floating leaf illustration
          SizedBox(
            width: 60,
            height: 76,
            child: CustomPaint(painter: const _LeafPainter()),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: 0,
                end: -8,
                duration: 2800.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 22),
          Text(
            'Sin gastos aún',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: GroveColors.textSoft,
            ),
          ).animate().fadeIn(delay: 150.ms, duration: 500.ms),
          const SizedBox(height: 6),
          Text(
            'Escribe lo que gastaste y presiona enter',
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: GroveColors.textSoft.withValues(alpha: 0.65),
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ).animate().fadeIn(delay: 250.ms, duration: 500.ms),
        ],
      ),
    );
  }
}

// ── Leaf painter ─────────────────────────────────────────────────────────────

class _LeafPainter extends CustomPainter {
  const _LeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Leaf body
    final fillPaint = Paint()
      ..color = GroveColors.brightGreen.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = GroveColors.darkGreen.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final path = Path()
      ..moveTo(w * 0.5, 0)
      ..cubicTo(w * 0.95, h * 0.06, w * 0.96, h * 0.44, w * 0.5, h * 0.54)
      ..cubicTo(w * 0.04, h * 0.64, w * 0.04, h * 0.94, w * 0.5, h)
      ..cubicTo(w * 0.18, h * 0.64, w * 0.04, h * 0.24, w * 0.5, 0)
      ..close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Central vein
    final veinPaint = Paint()
      ..color = GroveColors.darkGreen.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.5, h * 0.06),
      Offset(w * 0.5, h * 0.88),
      veinPaint,
    );

    // Side veins
    final sideVein = Paint()
      ..color = GroveColors.darkGreen.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;

    for (final frac in [0.24, 0.44, 0.62]) {
      canvas
        ..drawLine(
          Offset(w * 0.5, h * frac),
          Offset(w * 0.76, h * (frac + 0.10)),
          sideVein,
        )
        ..drawLine(
          Offset(w * 0.5, h * frac),
          Offset(w * 0.24, h * (frac + 0.10)),
          sideVein,
        );
    }
  }

  @override
  bool shouldRepaint(_LeafPainter old) => false;
}
