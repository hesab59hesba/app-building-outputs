import 'dart:async';

import 'package:flutter/material.dart';

import '../controller.dart';
import '../models.dart';

class _Phase {
  final bool isRest;
  final String title;
  final String emoji;
  final int seconds;
  final String? nextExerciseName;

  const _Phase({
    required this.isRest,
    required this.title,
    required this.emoji,
    required this.seconds,
    this.nextExerciseName,
  });
}

class TimerScreen extends StatefulWidget {
  final String title;
  final List<WorkoutItem> items;

  const TimerScreen({super.key, required this.title, required this.items});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const int restSeconds = 15;

  late final List<_Phase> _phases;
  int _index = 0;
  int _remaining = 0;
  bool _running = true;
  bool _finished = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _phases = _buildPhases(widget.items);
    if (_phases.isNotEmpty) {
      _remaining = _phases.first.seconds;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  static List<_Phase> _buildPhases(List<WorkoutItem> items) {
    final phases = <_Phase>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      phases.add(
        _Phase(
          isRest: false,
          title: item.exercise.name,
          emoji: item.exercise.emoji,
          seconds: item.seconds,
        ),
      );
      if (i < items.length - 1) {
        phases.add(
          _Phase(
            isRest: true,
            title: 'استراحة',
            emoji: '⏳',
            seconds: restSeconds,
            nextExerciseName: items[i + 1].exercise.name,
          ),
        );
      }
    }
    return phases;
  }

  int get _totalSeconds => widget.items
      .fold(0, (sum, item) => sum + item.seconds);

  int get _totalKcal => widget.items.fold(
      0,
      (sum, item) =>
          sum + (item.seconds * item.exercise.kcalPerMinute / 60).round());

  double get _overallProgress {
    if (_phases.isEmpty) return 1;
    var progress = 0.0;
    for (var i = 0; i < _index; i++) {
      progress += _phases[i].seconds;
    }
    progress += _phases[_index].seconds - _remaining;
    return (progress / _phases.fold<int>(0, (sum, p) => sum + p.seconds))
        .clamp(0.0, 1.0);
  }

  String _format(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  void _tick() {
    if (!_running || _finished || !mounted) return;
    if (_remaining > 1) {
      setState(() => _remaining--);
    } else {
      _nextPhase();
    }
  }

  void _nextPhase() {
    if (_index >= _phases.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _remaining = _phases[_index].seconds;
    });
  }

  void _finish() {
    _ticker?.cancel();
    appController.completeWorkout(
      WorkoutLog(
        date: DateTime.now(),
        title: widget.title,
        seconds: _totalSeconds,
        kcal: _totalKcal,
        exercises: widget.items.length,
      ),
    );
    setState(() => _finished = true);
  }

  void _restart() {
    setState(() {
      _index = 0;
      _remaining = _phases.first.seconds;
      _running = true;
      _finished = false;
    });
  }

  void _togglePause() => setState(() => _running = !_running);

  void _skipForward() {
    if (_finished) return;
    _nextPhase();
  }

  void _skipBackward() {
    setState(() {
      _finished = false;
      if (_index > 0) _index--;
      _remaining = _phases[_index].seconds;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return _buildFinished(context);
    }
    final phase = _phases[_index];
    final scheme = Theme.of(context).colorScheme;
    final ringProgress = 1 - _remaining / phase.seconds;
    final doneWork =
        _phases.take(_index + 1).where((p) => !p.isRest).length;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Chip(
              avatar: Icon(
                phase.isRest ? Icons.timer : Icons.fitness_center,
                size: 18,
              ),
              label: Text(phase.isRest ? 'استراحة' : 'تمرين'),
            ),
            const SizedBox(height: 12),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 230,
                  height: 230,
                  child: CircularProgressIndicator(
                    value: ringProgress,
                    strokeWidth: 12,
                    color: phase.isRest ? scheme.tertiary : scheme.primary,
                    backgroundColor:
                        scheme.surfaceContainerHighest.withAlpha(120),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(phase.emoji, style: const TextStyle(fontSize: 44)),
                    const SizedBox(height: 4),
                    Text(
                      _format(_remaining),
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phase.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (phase.isRest && phase.nextExerciseName != null)
                      Text('التالي: ${phase.nextExerciseName}',
                          style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _skipBackward,
                  icon: const Icon(Icons.skip_previous),
                  iconSize: 40,
                  tooltip: 'المرحلة السابقة',
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _togglePause,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(_running ? 'إيقاف مؤقت' : 'متابعة'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _skipForward,
                  icon: const Icon(Icons.skip_next),
                  iconSize: 40,
                  tooltip: 'المرحلة التالية',
                ),
              ],
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'أُنجز $doneWork من ${widget.items.length} تمارين',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '${(_overallProgress * 100).round()}%',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: _overallProgress),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFinished(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 12),
              Text(
                'أحسنت!',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('أكملت "${widget.title}" بنجاح',
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.timer, size: 18),
                    label: Text('${_totalSeconds ~/ 60} دقيقة'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.local_fire_department, size: 18),
                    label: Text('$_totalKcal سعرة'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.fitness_center, size: 18),
                    label: Text('${widget.items.length} مجموعات'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('تم'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة التمرين'),
                onPressed: _restart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
