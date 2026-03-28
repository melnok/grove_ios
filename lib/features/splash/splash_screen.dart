import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/grove_colors.dart';
import '../../services/hive_service.dart';
import '../../main_shell.dart';
import '../onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  final HiveService hive;

  const SplashScreen({super.key, required this.hive});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _particleCtrl;
  late final AnimationController _fadeOutCtrl;
  bool _showParticles = false;

  @override
  void initState() {
    super.initState();

    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeOutCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    // Wait for leaf animation to settle
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    // Burst particles
    setState(() => _showParticles = true);
    _particleCtrl.forward();

    // Hold for 1.2s more
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;

    // Fade out splash
    await _fadeOutCtrl.forward();
    if (!mounted) return;

    // Navigate
    final target = widget.hive.isOnboardingComplete
        ? MainShell(hive: widget.hive)
        : OnboardingScreen(hive: widget.hive);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => target,
        transitionDuration: Duration.zero,
      ),
    );
  }

  @override
  void dispose() {
    _particleCtrl.dispose();
    _fadeOutCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnimatedBuilder(
      animation: _fadeOutCtrl,
      builder: (context, child) => Opacity(
        opacity: (1.0 - _fadeOutCtrl.value).clamp(0.0, 1.0),
        child: child,
      ),
      child: Scaffold(
        backgroundColor: GroveColors.darkGreen,
        body: Stack(
          children: [
            // Subtle radial gradient behind the leaf
            Center(
              child: Container(
                width: size.width * 0.8,
                height: size.width * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      GroveColors.midGreen.withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Particles
            if (_showParticles)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _particleCtrl,
                  builder: (_, child) => CustomPaint(
                    painter: _SplashParticlePainter(
                      _particleCtrl.value,
                      Offset(size.width / 2, size.height / 2),
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),

            // Leaf + app name
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 56,
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.3, 0.3),
                        end: const Offset(1.0, 1.0),
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 400.ms),
                  const SizedBox(height: 20),
                  Text(
                    'Grove',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 42,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 500.ms)
                      .slideY(begin: 0.3, end: 0, delay: 300.ms, duration: 500.ms),
                  const SizedBox(height: 8),
                  Text(
                    'Tu dinero, con calma',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 500.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Splash Particles ──────────────────────────────────────────────────────────

class _SplashParticlePainter extends CustomPainter {
  final double progress;
  final Offset origin;

  static final _particles = List.generate(48, (i) {
    final rng = math.Random(i * 7 + 13);
    return _SP(
      angle: rng.nextDouble() * math.pi * 2,
      speed: 80 + rng.nextDouble() * 280,
      radius: 3.0 + rng.nextDouble() * 7,
      color: _colors[rng.nextInt(_colors.length)],
      delay: rng.nextDouble() * 0.15,
      spin: (rng.nextDouble() - 0.5) * 10,
    );
  });

  static const _colors = [
    Color(0xFF6fcf8e),
    Color(0xFFb8e6c8),
    Color(0xFF3da666),
    Color(0xFFe8d4a0),
    Color(0xFFc9a84c),
    Color(0xFF4a9e68),
    Colors.white,
  ];

  const _SplashParticlePainter(this.progress, this.origin);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final t = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final eased = Curves.easeOut.transform(t);
      final x = origin.dx + math.cos(p.angle) * eased * p.speed;
      final y = origin.dy + math.sin(p.angle) * eased * p.speed;
      final opacity =
          t < 0.6 ? 1.0 : (1.0 - (t - 0.6) / 0.4).clamp(0.0, 1.0);
      if (opacity <= 0.01) continue;

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.angle + t * p.spin * math.pi);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.radius * 1.3,
          height: p.radius * 2.6,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SplashParticlePainter old) => old.progress != progress;
}

class _SP {
  final double angle;
  final double speed;
  final double radius;
  final Color color;
  final double delay;
  final double spin;

  const _SP({
    required this.angle,
    required this.speed,
    required this.radius,
    required this.color,
    required this.delay,
    required this.spin,
  });
}
