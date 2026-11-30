import 'dart:math';

import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../models/drink_type.dart';
import '../models/water_entry.dart';

/// Summary of one day of hydration.
class DaySummary {
  const DaySummary({
    required this.date,
    required this.totalMl,
    required this.progress,
  });

  final DateTime date;
  final int totalMl;
  final double progress;
}

/// In-memory hydration tracker state.
///
/// Everything lives in memory (offline-first): drink types with hydration
/// factors, daily entries, a weight-based smart goal, streak, and badges.
class HydrationState extends ChangeNotifier {
  HydrationState() {
    _seedHistory();
  }

  final List<DrinkType> drinkTypes = const [
    DrinkType(
      id: 'water',
      name: 'ماء',
      icon: Icons.water_drop,
      color: Colors.blue,
      hydrationFactor: 1.0,
      defaultAmountMl: 250,
    ),
    DrinkType(
      id: 'milk',
      name: 'حليب',
      icon: Icons.local_drink,
      color: Colors.blueGrey,
      hydrationFactor: 0.9,
      defaultAmountMl: 200,
    ),
    DrinkType(
      id: 'juice',
      name: 'عصير',
      icon: Icons.local_bar,
      color: Colors.orange,
      hydrationFactor: 0.85,
      defaultAmountMl: 200,
    ),
    DrinkType(
      id: 'tea',
      name: 'شاي',
      icon: Icons.emoji_food_beverage,
      color: Colors.green,
      hydrationFactor: 0.9,
      defaultAmountMl: 200,
    ),
    DrinkType(
      id: 'coffee',
      name: 'قهوة',
      icon: Icons.coffee,
      color: Colors.brown,
      hydrationFactor: 0.8,
      defaultAmountMl: 150,
    ),
    DrinkType(
      id: 'soda',
      name: 'مشروب غازي',
      icon: Icons.sports_bar,
      color: Colors.deepPurple,
      hydrationFactor: 0.7,
      defaultAmountMl: 330,
    ),
  ];

  double _weightKg = 70;
  bool reminderEnabled = true;
  int reminderIntervalMinutes = 60;

  final Map<String, List<WaterEntry>> _entries = <String, List<WaterEntry>>{};

  /// Daily hydration goal: 35 ml per kilogram of body weight.
  int get goalMl => (_weightKg * 35).round();

  double get weightKg => _weightKg;

  int get todayHydrationMl => totalFor(dayKey(DateTime.now()));

  double get todayProgress =>
      goalMl <= 0 ? 0 : todayHydrationMl / goalMl;

  List<WaterEntry> get todayEntries =>
      List<WaterEntry>.unmodifiable(_entries[dayKey(DateTime.now())] ?? const <WaterEntry>[]);

  /// Number of distinct days with at least one logged drink.
  int get loggedDays => _entries.values.where((list) => list.isNotEmpty).length;

  /// Consecutive days (ending today or yesterday) that reached the goal.
  int get streak {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var day =
        todayHydrationMl >= goalMl ? today : today.subtract(const Duration(days: 1));
    var count = 0;
    while (totalFor(dayKey(day)) >= goalMl) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  /// The last [count] days (oldest first), ending today.
  List<DaySummary> recentDays(int count) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List<DaySummary>.generate(count, (i) {
      final date = today.subtract(Duration(days: count - 1 - i));
      final total = totalFor(dayKey(date));
      return DaySummary(
        date: date,
        totalMl: total,
        progress: goalMl <= 0 ? 0 : total / goalMl,
      );
    });
  }

  List<DaySummary> get last7Days => recentDays(7);

  List<Achievement> get achievements {
    final today = todayHydrationMl;
    final goal = goalMl;
    final streakDays = streak;
    return [
      Achievement(
        id: 'first_drink',
        title: 'أول رشفة',
        description: 'سجّلت أول مشروب لك',
        icon: Icons.emoji_food_beverage,
        earned: loggedDays > 0,
      ),
      Achievement(
        id: 'half_today',
        title: 'منتصف الطريق',
        description: 'بلغت 50% من هدف اليوم',
        icon: Icons.timelapse,
        earned: goal > 0 && today >= goal / 2,
      ),
      Achievement(
        id: 'daily_goal',
        title: 'هدف اليوم',
        description: 'أكملت هدف الترطيب اليومي',
        icon: Icons.flag,
        earned: goal > 0 && today >= goal,
      ),
      Achievement(
        id: 'streak_3',
        title: 'ثلاثة أيام',
        description: 'سلسلة 3 أيام متتالية',
        icon: Icons.local_fire_department,
        earned: streakDays >= 3,
      ),
      Achievement(
        id: 'streak_7',
        title: 'أسبوع كامل',
        description: 'سلسلة 7 أيام متتالية',
        icon: Icons.emoji_events,
        earned: streakDays >= 7,
      ),
      Achievement(
        id: 'logged_7',
        title: 'موثّق جيدًا',
        description: 'سجّلت مشروبات في 7 أيام مختلفة',
        icon: Icons.calendar_month,
        earned: loggedDays >= 7,
      ),
    ];
  }

  DrinkType typeById(String id) =>
      drinkTypes.firstWhere((type) => type.id == id, orElse: () => drinkTypes.first);

  int totalFor(String key) =>
      _entries[key]?.fold<int>(0, (sum, entry) => sum + entry.hydrationMl) ?? 0;

  void addDrink(DrinkType type) {
    final now = DateTime.now();
    _entries
        .putIfAbsent(dayKey(now), () => <WaterEntry>[])
        .add(WaterEntry(
          drinkTypeId: type.id,
          amountMl: type.defaultAmountMl,
          hydrationMl: type.hydrationMl(type.defaultAmountMl),
          time: now,
        ));
    notifyListeners();
  }

  void removeTodayEntry(WaterEntry entry) {
    _entries[dayKey(DateTime.now())]?.remove(entry);
    notifyListeners();
  }

  void setWeight(double kg) {
    if (kg == _weightKg) return;
    _weightKg = kg;
    notifyListeners();
  }

  void setReminderEnabled(bool value) {
    if (value == reminderEnabled) return;
    reminderEnabled = value;
    notifyListeners();
  }

  void setReminderInterval(int minutes) {
    if (minutes == reminderIntervalMinutes) return;
    reminderIntervalMinutes = minutes;
    notifyListeners();
  }

  /// `yyyy-MM-dd` key for a [DateTime].
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Deterministic demo history for the past two weeks so the charts, streak
  /// and badges have data to show. Today intentionally starts empty.
  void _seedHistory() {
    const dayFactors = <double>[
      1.0, 1.2, 0.9, 1.1, 0.0, 0.0, 1.05, //
      1.0, 1.1, 1.0, 1.15, 1.0, 1.05,
    ];
    final random = Random(7);
    final now = DateTime.now();
    final goal = goalMl;
    for (var daysAgo = dayFactors.length; daysAgo >= 1; daysAgo--) {
      final factor = dayFactors[dayFactors.length - daysAgo];
      if (factor <= 0) continue;
      final day = DateTime(now.year, now.month, now.day - daysAgo);
      var total = 0;
      final target = (goal * factor).round();
      while (total < target) {
        final type = drinkTypes[random.nextInt(drinkTypes.length)];
        final time = DateTime(
          day.year,
          day.month,
          day.day,
          7 + random.nextInt(15),
          random.nextInt(60),
        );
        _entries
            .putIfAbsent(dayKey(time), () => <WaterEntry>[])
            .add(WaterEntry(
              drinkTypeId: type.id,
              amountMl: type.defaultAmountMl,
              hydrationMl: type.hydrationMl(type.defaultAmountMl),
              time: time,
            ));
        total += type.hydrationMl(type.defaultAmountMl);
      }
    }
  }
}
