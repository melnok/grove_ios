import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/user_profile.dart';
import '../../../models/expense_category.dart';
import '../../../services/hive_service.dart';
import '../../../main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  final HiveService hive;

  const OnboardingScreen({super.key, required this.hive});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  // Form state
  final _nameCtrl = TextEditingController();
  String _currency = 'MXN';
  double _monthlyIncome = 10000.0;
  double _savingsPercent = 20.0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 3) {
      HapticFeedback.lightImpact();
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    HapticFeedback.mediumImpact();
    final name = _nameCtrl.text.trim();

    // Save name to SharedPreferences (used in home greeting)
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
    } catch (_) {}

    final profile = UserProfile(
      name: name,
      monthlyIncome: _monthlyIncome.clamp(0.0, 9999999.0),
      favoriteCategories: const [ExpenseCategory.food, ExpenseCategory.transport],
      savingsGoalPercent: _savingsPercent,
    );

    await widget.hive.saveProfile(profile);
    await widget.hive.setOnboardingComplete();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainShell(hive: widget.hive)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated background color per page
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            color: _page == 0 ? GroveColors.darkGreen : GroveColors.bg,
          ),
          Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageCtrl,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _WelcomePage(onNext: _next),
                    _NamePage(controller: _nameCtrl, onNext: _next),
                    _IncomePage(
                      currency: _currency,
                      monthlyIncome: _monthlyIncome,
                      onCurrencyChanged: (v) => setState(() => _currency = v),
                      onIncomeChanged: (v) => setState(() => _monthlyIncome = v),
                      onNext: _next,
                    ),
                    _SavingsPage(
                      savingsPercent: _savingsPercent,
                      onSavingsChanged: (v) => setState(() => _savingsPercent = v),
                      onFinish: _finish,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: _PageDots(current: _page, total: 4, dark: _page == 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Welcome Page (green) ─────────────────────────────────────────────────────

class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;

  const _WelcomePage({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 44),
            )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                ),
            const SizedBox(height: 36),
            Text(
              'Grove',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 52,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
            const SizedBox(height: 12),
            Text(
              AppStrings.onboardingWelcomeSubtitle,
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.75),
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
            const Spacer(),
            _PrimaryButton(
              label: AppStrings.onboardingContinue,
              onTap: onNext,
              light: true,
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Name Page (beige) ────────────────────────────────────────────────────────

class _NamePage extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onNext;

  const _NamePage({required this.controller, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 72),
            Text(
              AppStrings.onboardingNameTitle,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                color: GroveColors.text,
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.15),
            const SizedBox(height: 8),
            Text(
              AppStrings.onboardingNameSubtitle,
              style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.textMid),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 44),
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: GroveColors.text,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.onboardingNameHint,
                counterText: '',
                hintStyle: GoogleFonts.outfit(
                  fontSize: 20,
                  color: GroveColors.textSoft,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: GroveColors.border, width: 2),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: GroveColors.darkGreen, width: 2),
                ),
              ),
              onSubmitted: (_) => onNext(),
            ).animate().fadeIn(delay: 200.ms),
            const Spacer(),
            _PrimaryButton(label: AppStrings.onboardingContinue, onTap: onNext),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Income + Currency Page (beige) ───────────────────────────────────────────

class _IncomePage extends StatelessWidget {
  final String currency;
  final double monthlyIncome;
  final ValueChanged<String> onCurrencyChanged;
  final ValueChanged<double> onIncomeChanged;
  final VoidCallback onNext;

  const _IncomePage({
    required this.currency,
    required this.monthlyIncome,
    required this.onCurrencyChanged,
    required this.onIncomeChanged,
    required this.onNext,
  });

  static const _currencies = ['MXN', 'USD', 'COP', 'ARS', 'EUR'];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 72),
            Text(
              AppStrings.onboardingIncomeTitle,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                color: GroveColors.text,
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.15),
            const SizedBox(height: 8),
            Text(
              AppStrings.onboardingIncomeSubtitle,
              style: GoogleFonts.outfit(
                fontSize: 15,
                color: GroveColors.textMid,
                height: 1.5,
              ),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 32),

            // Currency selector
            Text(
              'Moneda',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: GroveColors.textSoft,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _currencies.map((c) {
                  final selected = c == currency;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onCurrencyChanged(c);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? GroveColors.darkGreen : GroveColors.cream,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: selected
                              ? GroveColors.darkGreen
                              : GroveColors.border,
                        ),
                      ),
                      child: Text(
                        c,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : GroveColors.textMid,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ).animate().fadeIn(delay: 150.ms),

            const SizedBox(height: 36),

            // Income slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ingreso mensual',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: GroveColors.textSoft,
                  ),
                ),
                Text(
                  '$currency ${_fmt(monthlyIncome)}',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: GroveColors.text,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: GroveColors.darkGreen,
                inactiveTrackColor: GroveColors.border,
                thumbColor: GroveColors.darkGreen,
                overlayColor: GroveColors.darkGreen.withValues(alpha: 0.12),
                trackHeight: 4,
              ),
              child: Slider(
                value: monthlyIncome,
                min: 0,
                max: 100000,
                divisions: 200,
                onChanged: onIncomeChanged,
              ),
            ).animate().fadeIn(delay: 200.ms),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0',
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: GroveColors.textSoft)),
                Text('100,000',
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: GroveColors.textSoft)),
              ],
            ),

            const Spacer(),
            _PrimaryButton(label: AppStrings.onboardingContinue, onTap: onNext),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1000) {
      return '${(v / 1000).toStringAsFixed(0)}k';
    }
    return v.toStringAsFixed(0);
  }
}

// ── Savings Page (beige) ─────────────────────────────────────────────────────

class _SavingsPage extends StatelessWidget {
  final double savingsPercent;
  final ValueChanged<double> onSavingsChanged;
  final VoidCallback onFinish;

  const _SavingsPage({
    required this.savingsPercent,
    required this.onSavingsChanged,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 72),
            Text(
              '¿Cuánto quieres\nahorrar?',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                color: GroveColors.text,
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.15),
            const SizedBox(height: 8),
            Text(
              'Define tu meta de ahorro mensual. Puedes cambiarlo después.',
              style: GoogleFonts.outfit(
                fontSize: 15,
                color: GroveColors.textMid,
                height: 1.5,
              ),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 60),

            // Big percentage display
            Center(
              child: Text(
                '${savingsPercent.round()}%',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 80,
                  fontWeight: FontWeight.w600,
                  color: GroveColors.darkGreen,
                  height: 1.0,
                ),
              ).animate().fadeIn(delay: 150.ms),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'de tus ingresos',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: GroveColors.textSoft,
                ),
              ),
            ),
            const SizedBox(height: 36),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: GroveColors.darkGreen,
                inactiveTrackColor: GroveColors.border,
                thumbColor: GroveColors.darkGreen,
                overlayColor: GroveColors.darkGreen.withValues(alpha: 0.12),
                trackHeight: 4,
              ),
              child: Slider(
                value: savingsPercent,
                min: 0,
                max: 50,
                divisions: 10,
                onChanged: onSavingsChanged,
              ),
            ).animate().fadeIn(delay: 200.ms),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0%',
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: GroveColors.textSoft)),
                Text('50%',
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: GroveColors.textSoft)),
              ],
            ),

            const Spacer(),
            _PrimaryButton(label: AppStrings.onboardingFinish, onTap: onFinish),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Page Dots ─────────────────────────────────────────────────────────────────

class _PageDots extends StatelessWidget {
  final int current;
  final int total;
  final bool dark;

  const _PageDots({required this.current, required this.total, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: active ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: dark
                ? (active
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.35))
                : (active ? GroveColors.darkGreen : GroveColors.border),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ── Primary Button ────────────────────────────────────────────────────────────

class _PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool light;

  const _PrimaryButton({
    required this.label,
    required this.onTap,
    this.light = false,
  });

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.96).animate(
          CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
        ),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: widget.light ? Colors.white : GroveColors.darkGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: widget.light ? GroveColors.darkGreen : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
