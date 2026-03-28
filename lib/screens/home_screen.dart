import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/expense.dart';
import '../repositories/expense_repository.dart';
import '../theme/grove_colors.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_item.dart';
import '../widgets/particle_overlay.dart';

// ── Home screen ───────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  final ExpenseRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  bool _showParticles = false;
  bool _hasError = false;

  late final AnimationController _blobCtrl;
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();

    _blobCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 11),
    )..repeat(reverse: true);

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    // Auto-focus the input after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _blobCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  void _handleSubmit(String value) {
    final expense = Expense.parse(value);

    if (expense == null) {
      setState(() => _hasError = true);
      _shakeCtrl.forward(from: 0);
      HapticFeedback.heavyImpact();
      Future.delayed(
        const Duration(milliseconds: 700),
        () {
          if (mounted) setState(() => _hasError = false);
        },
      );
      return;
    }

    widget.repository.add(expense);

    _ctrl.clear();
    HapticFeedback.mediumImpact();
    setState(() => _showParticles = true);

    // Re-focus for rapid consecutive entries
    Future.delayed(
      const Duration(milliseconds: 80),
      () {
        if (mounted) _focus.requestFocus();
      },
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GroveColors.bg,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          _BackgroundBlobs(animation: _blobCtrl),
          SafeArea(
            child: Column(
              children: [
                _GroveHeader(onClear: () => _confirmClear(context)),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: widget.repository.listenable,
                    builder: (context, box, _) {
                      final expenses =
                          widget.repository.getForDate(DateTime.now());
                      final total =
                          expenses.fold(0.0, (sum, e) => sum + e.amount);
                      return _Body(
                        expenses: expenses,
                        total: total,
                        repository: widget.repository,
                        ctrl: _ctrl,
                        focus: _focus,
                        hasError: _hasError,
                        shakeAnim: _shakeAnim,
                        onSubmitted: _handleSubmit,
                        onClear: () => _confirmClear(context),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (_showParticles)
            const Positioned.fill(child: ParticleOverlay()),
        ],
      ),
    );
  }

  // ── Clear dialog ──────────────────────────────────────────────────────────

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GroveColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GroveColors.border),
        ),
        title: Text(
          'Limpiar historial',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            color: GroveColors.text,
          ),
        ),
        content: Text(
          'Se borrarán todos los gastos guardados.',
          style: GoogleFonts.outfit(
            fontSize: 14,
            color: GroveColors.textMid,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                color: GroveColors.textSoft,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              widget.repository.clearAll();
              Navigator.pop(ctx);
            },
            child: Text(
              'Borrar todo',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700,
                color: GroveColors.errorText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Grove header ──────────────────────────────────────────────────────────────

class _GroveHeader extends StatelessWidget {
  final VoidCallback onClear;

  const _GroveHeader({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Wordmark
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'grove',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: GroveColors.darkGreen,
                  letterSpacing: -1,
                  height: 1,
                ),
              ),
              const SizedBox(width: 3),
              const _SwayingLeaf(),
            ],
          ),
          // Avatar
          GestureDetector(
            onTap: onClear,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [GroveColors.midGreen, GroveColors.darkGreen],
                ),
                border: Border.all(color: GroveColors.paleGreen, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: GroveColors.darkGreen.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'G',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: -0.3, end: 0, duration: 600.ms, curve: Curves.easeOut);
  }
}

// ── Scrollable body ───────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  final List<Expense> expenses;
  final double total;
  final ExpenseRepository repository;
  final TextEditingController ctrl;
  final FocusNode focus;
  final bool hasError;
  final Animation<double> shakeAnim;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _Body({
    required this.expenses,
    required this.total,
    required this.repository,
    required this.ctrl,
    required this.focus,
    required this.hasError,
    required this.shakeAnim,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          _DayCard(total: total, count: expenses.length)
              .animate()
              .fadeIn(delay: 100.ms, duration: 600.ms, curve: Curves.easeOut)
              .slideY(
                  begin: 0.14,
                  end: 0,
                  delay: 100.ms,
                  duration: 600.ms,
                  curve: Curves.easeOut),
          const SizedBox(height: 22),
          _InputSection(
            controller: ctrl,
            focusNode: focus,
            hasError: hasError,
            shakeAnim: shakeAnim,
            onSubmitted: onSubmitted,
          )
              .animate()
              .fadeIn(delay: 180.ms, duration: 700.ms, curve: Curves.easeOut)
              .slideY(
                  begin: 0.1,
                  end: 0,
                  delay: 180.ms,
                  duration: 700.ms,
                  curve: Curves.easeOut),
          const SizedBox(height: 28),
          if (expenses.isEmpty)
            const EmptyState().animate().fadeIn(delay: 280.ms, duration: 600.ms)
          else ...[
            _SectionHeader(count: expenses.length, onClear: onClear),
            const SizedBox(height: 14),
            ...expenses.asMap().entries.map((entry) {
              final idx = entry.key;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ExpenseItem(
                  key: ValueKey(entry.value.id),
                  expense: entry.value,
                  repository: repository,
                )
                    .animate(key: ValueKey('anim-${entry.value.id}'))
                    .fadeIn(
                      delay: Duration(milliseconds: 45 * idx),
                      duration: 320.ms,
                      curve: Curves.easeOut,
                    )
                    .slideX(
                      begin: 0.04,
                      end: 0,
                      delay: Duration(milliseconds: 45 * idx),
                      duration: 320.ms,
                      curve: Curves.easeOut,
                    ),
              );
            }),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

// ── Day summary card ──────────────────────────────────────────────────────────

class _DayCard extends StatelessWidget {
  final double total;
  final int count;

  const _DayCard({required this.total, required this.count});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];
    const days = [
      'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [GroveColors.darkGreen, Color(0xFF0f3d27)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: GroveColors.darkGreen.withValues(alpha: 0.36),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: GroveColors.darkGreen.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative radial glows
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GroveColors.lightGreen.withValues(alpha: 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -24,
            left: 20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    GroveColors.gold.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL HOY',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: GroveColors.paleGreen.withValues(alpha: 0.60),
                      letterSpacing: 2.5,
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      key: ValueKey(count),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: GroveColors.lightGreen.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: GroveColors.lightGreen.withValues(alpha: 0.28),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '$count ${count == 1 ? 'gasto' : 'gastos'}',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: GroveColors.lightGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Animated total counter
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: total),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOut,
                builder: (context, value, _) {
                  final intPart = value.toInt();
                  final hasCents = total != total.truncateToDouble();
                  final centsVal =
                      ((value - value.truncateToDouble()) * 100).toInt();
                  final centsStr = centsVal.toString().padLeft(2, '0');

                  return RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '\$',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.50),
                            height: 1,
                          ),
                        ),
                        TextSpan(
                          text: intPart.toString(),
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 58,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1,
                            letterSpacing: -2,
                          ),
                        ),
                        if (hasCents)
                          TextSpan(
                            text: '.$centsStr',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.42),
                              height: 1,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                '${days[now.weekday - 1]}, ${now.day} de ${months[now.month - 1]}',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withValues(alpha: 0.38),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Input section ─────────────────────────────────────────────────────────────

class _InputSection extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final Animation<double> shakeAnim;
  final ValueChanged<String> onSubmitted;

  const _InputSection({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.shakeAnim,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shakeAnim,
      builder: (context, child) => Transform.translate(
        offset: Offset(shakeAnim.value, 0),
        child: child,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        decoration: BoxDecoration(
          color: GroveColors.cream,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: hasError
                ? GroveColors.errorOrange.withValues(alpha: 0.80)
                : GroveColors.border,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: hasError
                  ? GroveColors.errorOrange.withValues(alpha: 0.11)
                  : GroveColors.darkGreen.withValues(alpha: 0.06),
              blurRadius: hasError ? 18 : 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: hasError ? GroveColors.errorText : GroveColors.textSoft,
                letterSpacing: 2,
              ),
              child: const Text('¿EN QUÉ GASTASTE?'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.sentences,
              maxLength: Expense.maxRawInputLength,
              // Hide the character counter
              buildCounter: (
                context, {
                required currentLength,
                required isFocused,
                maxLength,
              }) =>
                  null,
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: GroveColors.text,
                height: 1.3,
              ),
              decoration: InputDecoration(
                hintText: 'café 45',
                hintStyle: GoogleFonts.cormorantGaramond(
                  fontSize: 26,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                  color: GroveColors.textSoft.withValues(alpha: 0.52),
                  height: 1.2,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: onSubmitted,
            ),
            // Error hint — collapses when not shown
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: hasError
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Incluye un monto  •  ej: "almuerzo 120"',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: GroveColors.errorText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final int count;
  final VoidCallback onClear;

  const _SectionHeader({required this.count, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'Hoy',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            color: GroveColors.text,
          ),
        ),
        // Swipe hint (shown when there are items)
        Row(
          children: [
            Icon(
              Icons.swipe_left_rounded,
              size: 13,
              color: GroveColors.textSoft.withValues(alpha: 0.55),
            ),
            const SizedBox(width: 4),
            Text(
              'desliza para borrar',
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: GroveColors.textSoft.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Animated background blobs ─────────────────────────────────────────────────

class _BackgroundBlobs extends StatelessWidget {
  final Animation<double> animation;

  const _BackgroundBlobs({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Stack(
          children: [
            Positioned(
              top: -80 + t * 24,
              right: -70,
              child: const _GlowBlob(
                  size: 300, color: GroveColors.brightGreen, opacity: 0.11),
            ),
            Positioned(
              top: 280 - t * 20,
              left: -90,
              child: const _GlowBlob(
                  size: 220, color: GroveColors.midGreen, opacity: 0.08),
            ),
            Positioned(
              bottom: 160 + t * 16,
              right: -50,
              child: const _GlowBlob(
                  size: 180, color: GroveColors.gold, opacity: 0.07),
            ),
          ],
        );
      },
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;

  const _GlowBlob({
    required this.size,
    required this.color,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: opacity),
            blurRadius: size * 0.55,
            spreadRadius: size * 0.15,
          ),
        ],
      ),
    );
  }
}

// ── Swaying leaf ──────────────────────────────────────────────────────────────

class _SwayingLeaf extends StatelessWidget {
  const _SwayingLeaf();

  @override
  Widget build(BuildContext context) {
    return const Text('🌿', style: TextStyle(fontSize: 18))
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .rotate(
          begin: -0.14,
          end: 0.14,
          duration: 2800.ms,
          curve: Curves.easeInOut,
        );
  }
}
