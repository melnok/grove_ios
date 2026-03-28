import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/expense_category.dart';

/// Displays the SVG icon for an [ExpenseCategory] inside a rounded container.
///
/// Usage:
///   CategoryIcon(category: transaction.category)
///   CategoryIcon(category: transaction.category, size: 16, iconColor: Colors.white)
class CategoryIcon extends StatelessWidget {
  final ExpenseCategory category;
  final double size;
  final Color iconColor;

  /// If null, uses [category.tintColor].
  final Color? backgroundColor;

  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 20,
    this.iconColor = const Color(0xFF3da666),
    this.backgroundColor,
  });

  /// Returns the asset path for the given [ExpenseCategory].
  static String iconPath(ExpenseCategory category) {
    return switch (category) {
      ExpenseCategory.food          => 'assets/icons/utensils.svg',
      ExpenseCategory.transport     => 'assets/icons/car.svg',
      ExpenseCategory.home          => 'assets/icons/house.svg',
      ExpenseCategory.entertainment => 'assets/icons/tv.svg',
      ExpenseCategory.health        => 'assets/icons/heart-pulse.svg',
      ExpenseCategory.clothing      => 'assets/icons/shirt.svg',
      ExpenseCategory.travel        => 'assets/icons/plane.svg',
      _                             => 'assets/icons/tag.svg',
    };
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? category.tintColor;
    return Container(
      width: size + 20,
      height: size + 20,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        iconPath(category),
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      ),
    );
  }
}
