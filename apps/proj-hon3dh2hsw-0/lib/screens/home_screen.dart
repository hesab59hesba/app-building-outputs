import 'dart:async';

import 'package:flutter/material.dart';

import 'achievements_tab.dart';
import 'history_tab.dart';
import 'home_tab.dart';
import 'settings_tab.dart';
import '../state/hydration_state.dart';

/// App shell: tabbed scaffold that owns the shared [HydrationState] and the
/// in-app reminder timer.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HydrationState _state = HydrationState();
  int _tab = 0;
  DateTime _lastReminderAt = DateTime.now();
  Timer? _reminderTicker;

  static const List<String> _titles = [
    'عدّاد الماء 💧',
    'السجل الأسبوعي',
    'الشارات',
    'الإعدادات',
  ];

  @override
  void initState() {
    super.initState();
    _reminderTicker =
        Timer.periodic(const Duration(seconds: 30), (_) => _maybeRemind());
  }

  @override
  void dispose() {
    _reminderTicker?.cancel();
    super.dispose();
  }

  void _maybeRemind() {
    if (!_state.reminderEnabled) return;
    final due = DateTime.now()
            .difference(_lastReminderAt)
            .inMinutes >=
        _state.reminderIntervalMinutes;
    if (!due || !mounted) return;
    _lastReminderAt = DateTime.now();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('حان وقت شرب الماء 💧'),
        duration: Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab]), centerTitle: true),
      body: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => IndexedStack(
          index: _tab,
          children: [
            HomeTab(state: _state),
            HistoryTab(state: _state),
            AchievementsTab(state: _state),
            SettingsTab(state: _state),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'السجل',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'الشارات',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}
