import 'package:flutter/material.dart';

import 'core/theme/grove_theme.dart';
import 'services/hive_service.dart';
import 'features/splash/splash_screen.dart';

/// Scroll behavior global: BouncingScrollPhysics en toda la app
class _GroveScrollBehavior extends MaterialScrollBehavior {
  const _GroveScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}

class GroveApp extends StatelessWidget {
  final HiveService hive;

  const GroveApp({super.key, required this.hive});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grove',
      debugShowCheckedModeBanner: false,
      theme: GroveTheme.theme,
      // BouncingScrollPhysics aplicado globalmente
      scrollBehavior: const _GroveScrollBehavior(),
      home: SplashScreen(hive: hive),
    );
  }
}
