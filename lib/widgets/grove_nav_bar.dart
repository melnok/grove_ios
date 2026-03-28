import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/grove_colors.dart';
import '../services/sound_service.dart';

class GroveNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GroveNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<GroveNavBar> createState() => _GroveNavBarState();
}

class _GroveNavBarState extends State<GroveNavBar> {
  static const _items = [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Inicio'),
    _NavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Resumen'),
    _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: 'Gastos'),
    _NavItem(icon: Icons.track_changes_outlined, activeIcon: Icons.track_changes_rounded, label: 'Metas'),
    _NavItem(icon: Icons.insights_outlined, activeIcon: Icons.insights_rounded, label: 'Análisis'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      // Fondo: verde profundo
      color: GroveColors.darkGreen,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Stack(
            children: [
              // Indicador deslizante con animación spring
              _SpringIndicator(
                index: widget.currentIndex,
                itemCount: _items.length,
              ),
              // Tabs
              Row(
                children: List.generate(_items.length, (i) {
                  return Expanded(
                    child: _NavTile(
                      item: _items[i],
                      selected: widget.currentIndex == i,
                      onTap: () {
                        SoundService().playTap();
                        HapticFeedback.lightImpact();
                        widget.onTap(i);
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Indicador deslizante con animación spring ─────────────────────────────────

class _SpringIndicator extends StatelessWidget {
  final int index;
  final int itemCount;

  const _SpringIndicator({required this.index, required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(itemCount, (i) {
        final selected = i == index;
        return Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              // TweenAnimationBuilder permite clampear el valor antes de que
              // se convierta en un BoxConstraint. AnimatedContainer con
              // Curves.easeOutBack produce valores negativos durante el
              // overshoot (e.g. -1.7) lo que lanza BoxConstraints error.
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: selected ? 24.0 : 0.0),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                builder: (_, v, child) => Container(
                  width: v.clamp(0.0, double.infinity),
                  height: 3,
                  decoration: BoxDecoration(
                    color: GroveColors.lightGreen,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── Tab individual ────────────────────────────────────────────────────────────

class _NavTile extends StatefulWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile> with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedScale(
          // Tab activo: 1.1x; inactivo: 1.0x
          scale: selected ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            // Inactivos al 50% de opacidad
            opacity: selected ? 1.0 : 0.5,
            duration: const Duration(milliseconds: 200),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      selected ? widget.item.activeIcon : widget.item.icon,
                      key: ValueKey(selected),
                      // Icono en beige (sobre fondo verde profundo)
                      color: GroveColors.bg,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.item.label,
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: GroveColors.bg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Datos del item ────────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
