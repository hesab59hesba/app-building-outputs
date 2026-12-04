import 'package:flutter/foundation.dart';

import 'models.dart';

/// حالة التطبيق: سجل التمارين المكتملة (في الذاكرة، يعمل أوفلاين).
class AppController extends ChangeNotifier {
  final List<WorkoutLog> _logs = [];

  List<WorkoutLog> get logs => List.unmodifiable(_logs);

  int get totalWorkouts => _logs.length;

  int get totalSeconds => _logs.fold(0, (sum, log) => sum + log.seconds);

  int get totalKcal => _logs.fold(0, (sum, log) => sum + log.kcal);

  int secondsOnDay(DateTime day) => _logs
      .where(
        (log) =>
            log.date.year == day.year &&
            log.date.month == day.month &&
            log.date.day == day.day,
      )
      .fold(0, (sum, log) => sum + log.seconds);

  void completeWorkout(WorkoutLog log) {
    _logs.add(log);
    notifyListeners();
  }
}

final AppController appController = AppController();
