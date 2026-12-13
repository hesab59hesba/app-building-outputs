import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const LoadTestB2load12App());
}

class LoadTestB2load12App extends StatelessWidget {
  const LoadTestB2load12App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load12',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const NapTimerScreen(),
    );
  }
}

class NapTimerScreen extends StatefulWidget {
  const NapTimerScreen({super.key});

  @override
  State<NapTimerScreen> createState() => _NapTimerScreenState();
}

class _NapTimerScreenState extends State<NapTimerScreen> {
  static const List<int> _presetMinutes = [15, 20, 30, 45];
  static const int _defaultMinutes = 20;

  Timer? _ticker;
  int _selectedMinutes = _defaultMinutes;
  int _remainingSeconds = _defaultMinutes * 60;
  bool _running = false;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    if (_running || _remainingSeconds == 0) return;
    setState(() => _running = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _finish();
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _running = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _finish() {
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _running = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Wake up! Your nap is over.')),
      );
  }

  void _selectPreset(int minutes) {
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  String get _timeLabel {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Nap Timer')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _running ? Icons.bedtime : Icons.snooze,
              size: 72,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              _timeLabel,
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              children: [
                for (final minutes in _presetMinutes)
                  FilterChip(
                    label: Text('$minutes min'),
                    selected: _selectedMinutes == minutes,
                    onSelected:
                        _running ? null : (_) => _selectPreset(minutes),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _running ? null : _start,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: _running ? _stop : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
