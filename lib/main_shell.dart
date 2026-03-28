import 'package:flutter/material.dart';

import 'services/hive_service.dart';
import 'widgets/grove_nav_bar.dart';
import 'features/home/screens/home_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/transactions/screens/transactions_screen.dart';
import 'features/goals/screens/goals_screen.dart';
import 'features/analytics/screens/analytics_screen.dart';

class MainShell extends StatefulWidget {
  final HiveService hive;

  const MainShell({super.key, required this.hive});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(hive: widget.hive),
          DashboardScreen(hive: widget.hive),
          TransactionsScreen(hive: widget.hive),
          GoalsScreen(hive: widget.hive),
          AnalyticsScreen(hive: widget.hive),
        ],
      ),
      // Nav bar siempre visible — sin animación de scroll
      bottomNavigationBar: GroveNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
