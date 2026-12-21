import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                _Section(
                  title: 'Checklist',
                  children: <Widget>[
                    SwitchListTile(
                      value: store.hideCompleted,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        store.setHideCompleted(value);
                      },
                      secondary: const Icon(Icons.visibility_off_outlined),
                      title: const Text('Hide completed habits'),
                      subtitle: const Text('Focus on what is left for today'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Section(
                  title: 'Your data',
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.restart_alt_rounded),
                      title: const Text("Reset today's checklist"),
                      subtitle: const Text('Uncheck every habit for today'),
                      onTap: store.totalCount == 0
                          ? null
                          : () => _resetToday(context, store),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.delete_sweep_outlined,
                        color: store.totalCount == 0 ? null : scheme.error,
                      ),
                      title: const Text('Delete all habits'),
                      subtitle:
                          const Text('Clear every habit, streak and check-in'),
                      onTap: store.totalCount == 0
                          ? null
                          : () => _resetAll(context, store),
                    ),
                    if (store.totalCount == 0) ...<Widget>[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.auto_awesome_outlined),
                        title: const Text('Restore sample habits'),
                        subtitle:
                            const Text('Start again with a small example set'),
                        onTap: () {
                          store.restoreSamples();
                          _showMessage(context, 'Sample habits restored');
                        },
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                const _Section(
                  title: 'About',
                  children: <Widget>[
                    ListTile(
                      leading: Icon(Icons.spa_outlined),
                      title: Text('Stress 77'),
                      subtitle: Text(
                        'A calm daily checklist for small habits. Everything stays on this device.',
                      ),
                      isThreeLine: true,
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.brightness_auto_outlined),
                      title: Text('Appearance'),
                      subtitle: Text('Follows your system light or dark theme'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _resetToday(BuildContext context, HabitStore store) async {
    final confirmed = await _confirm(
      context,
      title: 'Reset today?',
      message: 'Every habit will be unchecked for today. Past days stay saved.',
      action: 'Reset',
      destructive: false,
    );
    if (confirmed == true) {
      store.resetToday();
      if (context.mounted) {
        _showMessage(context, 'Today reset');
      }
    }
  }

  Future<void> _resetAll(BuildContext context, HabitStore store) async {
    final confirmed = await _confirm(
      context,
      title: 'Delete all habits?',
      message: 'Every habit, streak and check-in will be removed.',
      action: 'Delete all',
      destructive: true,
    );
    if (confirmed == true) {
      store.resetAll();
      if (context.mounted) {
        _showMessage(context, 'All habits deleted');
      }
    }
  }

  Future<bool?> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    required bool destructive,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: destructive ? scheme.error : scheme.primary,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(action),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}
