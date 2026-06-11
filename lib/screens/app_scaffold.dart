import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';
import 'dashboard_screen.dart';
import 'analytics_screen.dart';
import 'add_subscription_screen.dart';
import 'history_screen.dart';
import 'reminders_screen.dart';

class AppScaffold extends StatefulWidget {
  final int initialIndex;
  const AppScaffold({super.key, this.initialIndex = 0});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  Widget get _currentScreen {
    switch (_currentIndex) {
      case 0: return const DashboardScreen();
      case 1: return const AnalyticsScreen();
      case 2: return const AddSubscriptionScreen();
      case 3: return const HistoryScreen();
      case 4: return const RemindersScreen();
      default: return const DashboardScreen();
    }
  }

  void _navigate(BuildContext context, int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Stack(
        children: [
          _currentScreen,
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: BottomNavBar(
              currentIndex: _currentIndex,
              onTap: (i) => _navigate(context, i),
            ),
          ),
        ],
      ),
    );
  }
}
