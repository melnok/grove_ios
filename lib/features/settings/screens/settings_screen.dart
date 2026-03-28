import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/grove_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../services/hive_service.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  final HiveService hive;

  const SettingsScreen({super.key, required this.hive});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _incomeCtrl;
  late double _savingsPercent;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.hive.getProfile();
    _nameCtrl = TextEditingController(text: profile.name);
    _incomeCtrl = TextEditingController(
      text: profile.monthlyIncome > 0 ? profile.monthlyIncome.toStringAsFixed(2) : '',
    );
    _savingsPercent = profile.savingsGoalPercent;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _incomeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final income = double.tryParse(
        _incomeCtrl.text.trim().replaceAll(',', '.'),
      ) ?? 0.0;
      final current = widget.hive.getProfile();
      final updated = current.copyWith(
        name: _nameCtrl.text.trim(),
        monthlyIncome: income.clamp(0.0, 9999999.0),
        savingsGoalPercent: _savingsPercent,
      );
      await widget.hive.saveProfile(updated);
      setState(() => _saved = true);
      await Future<void>.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _saved = false);
    } catch (_) {}
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GroveColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppStrings.settingsClear,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22, fontWeight: FontWeight.w600, color: GroveColors.text,
          ),
        ),
        content: Text(
          AppStrings.settingsClearConfirm,
          style: GoogleFonts.outfit(fontSize: 14, color: GroveColors.textMid),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppStrings.cancel,
              style: GoogleFonts.outfit(color: GroveColors.textMid),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppStrings.delete,
              style: GoogleFonts.outfit(
                color: GroveColors.errorText, fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await widget.hive.clearAllTransactions();
      } catch (_) {}
    }
  }

  void _mostrarDialogoBorrar() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFf0ebe0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '¿Borrar todo?',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1a5c3a),
          ),
        ),
        content: Text(
          'Se borrará tu cuenta, gastos y metas. '
          'Volverás al inicio como usuario nuevo.',
          style: GoogleFonts.outfit(
            fontSize: 14,
            color: const Color(0xFF4a7c59),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.outfit(color: const Color(0xFF4a7c59)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _borrarCuenta();
            },
            child: Text(
              'Sí, borrar todo',
              style: GoogleFonts.outfit(
                color: const Color(0xFFc4724a),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _borrarCuenta() async {
    try {
      await Hive.box('transactions').clear();
      await Hive.box('goals').clear();
      await Hive.box('profile').clear();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => OnboardingScreen(hive: widget.hive),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('Error al borrar cuenta: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GroveColors.bg,
      // AppBar con fondo verde profundo y botón de regreso beige
      appBar: AppBar(
        title: Text(
          AppStrings.settingsTitle,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: GroveColors.bg,
          ),
        ),
        leading: _BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 80),
        children: [
          // ── Perfil ──────────────────────────────────────────────────
          _SectionTitle(AppStrings.settingsProfile),
          _SettingsCard(
            children: [
              _FieldRow(
                label: AppStrings.settingsName,
                child: TextField(
                  controller: _nameCtrl,
                  textAlign: TextAlign.end,
                  style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.text),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Tu nombre',
                    hintStyle: GoogleFonts.outfit(
                      fontSize: 15, color: GroveColors.textSoft,
                    ),
                  ),
                ),
              ),
              _Divider(),
              _FieldRow(
                label: AppStrings.settingsIncome,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '\$ ',
                      style: GoogleFonts.outfit(
                        fontSize: 15, color: GroveColors.textMid,
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _incomeCtrl,
                        textAlign: TextAlign.end,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                        ],
                        style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.text),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: '0.00',
                          hintStyle: GoogleFonts.outfit(
                            fontSize: 15, color: GroveColors.textSoft,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.settingsSavingsGoal,
                          style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.text),
                        ),
                        Text(
                          '${_savingsPercent.round()}%',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: GroveColors.brightGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: GroveColors.brightGreen,
                        inactiveTrackColor: GroveColors.border,
                        thumbColor: GroveColors.darkGreen,
                        overlayColor: GroveColors.darkGreen.withValues(alpha: 0.12),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _savingsPercent,
                        min: 0,
                        max: 50,
                        divisions: 10,
                        onChanged: (v) => setState(() => _savingsPercent = v),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Datos ────────────────────────────────────────────────────
          _SectionTitle(AppStrings.settingsData),
          _SettingsCard(
            children: [
              _ActionRow(
                label: AppStrings.settingsClear,
                icon: Icons.delete_outline_rounded,
                color: GroveColors.errorText,
                onTap: _confirmClear,
              ),
            ],
          ),
          const SizedBox(height: 32),

          // ── Guardar ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SaveButton(saved: _saved, onTap: _save),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '${AppStrings.settingsVersion} 2.0',
              style: GoogleFonts.outfit(fontSize: 12, color: GroveColors.textSoft),
            ),
          ),
          const SizedBox(height: 32),
          const Divider(
            color: GroveColors.divider,
            indent: 20,
            endIndent: 20,
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              _ActionRow(
                label: 'Borrar datos y cuenta',
                icon: Icons.delete_outline_rounded,
                color: const Color(0xFFc4724a),
                subtitle: 'Regresa al onboarding',
                onTap: _mostrarDialogoBorrar,
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Back Button estilizado ────────────────────────────────────────────────────

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
      // Color beige sobre fondo verde del AppBar
      color: GroveColors.bg,
      tooltip: 'Regresar',
      onPressed: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).pop();
      },
    );
  }
}

// ── Botón guardar animado ─────────────────────────────────────────────────────

class _SaveButton extends StatefulWidget {
  final bool saved;
  final VoidCallback onTap;

  const _SaveButton({required this.saved, required this.onTap});

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 200),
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
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.95).animate(
          CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 54,
          decoration: BoxDecoration(
            color: widget.saved ? GroveColors.brightGreen : GroveColors.darkGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              widget.saved ? '✓ Guardado' : AppStrings.settingsSave,
              key: ValueKey(widget.saved),
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: GroveColors.textSoft,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Settings Card ─────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: GroveColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GroveColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _FieldRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.outfit(fontSize: 15, color: GroveColors.text)),
          const Spacer(),
          Expanded(flex: 2, child: child),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? subtitle;

  const _ActionRow({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: color.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: GroveColors.textSoft),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(color: GroveColors.divider, height: 1, indent: 16, endIndent: 16);
  }
}
