import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Settings')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Make the daily check-in feel right for you.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Preferences',
                child: SwitchListTile(
                  value: store.hapticsEnabled,
                  onChanged: (value) {
                    store.setHaptics(value);
                    if (value) HapticFeedback.selectionClick();
                  },
                  secondary: Icon(
                    Icons.vibration_rounded,
                    color: scheme.primary,
                  ),
                  title: const Text('Haptic feedback'),
                  subtitle: const Text('A gentle tap when you check a habit.'),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Daily checklist',
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.restart_alt_rounded,
                        color: scheme.primary,
                      ),
                      title: const Text('Reset today'),
                      subtitle: const Text(
                        'Clear today\'s checkmarks and start again.',
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmReset(context),
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Reset today\'s checklist'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'Appearance',
                child: ListTile(
                  leading: Icon(
                    Icons.brightness_auto_rounded,
                    color: scheme.primary,
                  ),
                  title: const Text('Follows your device theme'),
                  subtitle: const Text('Light and dark are both supported.'),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                title: 'About',
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.checklist_rounded,
                        color: scheme.primary,
                      ),
                      title: const Text('Load 14-1'),
                      subtitle: const Text('A calm daily habit tracker.'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(
                        Icons.memory_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      title: const Text('This session only'),
                      subtitle: const Text(
                        'Habits stay in memory and reset when the app restarts.',
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Reset today?'),
          content: const Text(
            'This clears today\'s checkmarks. Your habits and past days stay.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    store.resetToday();
    if (store.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Today\'s checklist is fresh again.')),
        );
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ],
    );
  }
}
