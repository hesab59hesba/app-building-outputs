import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all habits?'),
        content: const Text(
          'This removes every habit and its history. This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    store.clearAll();
    if (store.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('All habits deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = dateOnly(DateTime.now());
        final hasHabits = !store.isEmpty;
        final canReset = store.doneCount(today) > 0;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Settings')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  _SectionLabel(text: 'Preferences'),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: <Widget>[
                        SwitchListTile(
                          secondary: const Icon(Icons.vibration_rounded),
                          title: const Text('Haptic feedback'),
                          subtitle: const Text(
                            'A light tap when you check off a habit',
                          ),
                          value: store.hapticsEnabled,
                          onChanged: (value) {
                            store.setHaptics(value);
                            if (value) HapticFeedback.selectionClick();
                          },
                        ),
                        const Divider(height: 1),
                        const ListTile(
                          leading: Icon(Icons.brightness_auto_rounded),
                          title: Text('Appearance'),
                          subtitle: Text(
                            'Follows your system light or dark setting',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(text: 'Data'),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          leading: const Icon(Icons.restart_alt_rounded),
                          title: const Text('Reset today'),
                          subtitle: const Text(
                            'Uncheck every habit for today',
                          ),
                          trailing: TextButton(
                            onPressed: canReset
                                ? () {
                                    store.resetDay(today);
                                    if (store.hapticsEnabled) {
                                      HapticFeedback.lightImpact();
                                    }
                                    ScaffoldMessenger.of(context)
                                      ..clearSnackBars()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text('Today reset'),
                                        ),
                                      );
                                  }
                                : null,
                            child: const Text('Reset'),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          enabled: hasHabits,
                          leading: Icon(
                            Icons.delete_sweep_outlined,
                            color: hasHabits ? scheme.error : null,
                          ),
                          title: Text(
                            'Delete all habits',
                            style: TextStyle(
                              color: hasHabits ? scheme.error : null,
                            ),
                          ),
                          subtitle: const Text(
                            'Removes every habit and its history',
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: hasHabits ? scheme.onSurfaceVariant : null,
                          ),
                          onTap: hasHabits
                              ? () => _confirmDeleteAll(context)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(text: 'About'),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.spa_rounded,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      title: const Text('Stress 51'),
                      subtitle: const Text(
                        'A calm daily habit tracker. Version 1.0.0.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Built with Flutter and Material 3.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
