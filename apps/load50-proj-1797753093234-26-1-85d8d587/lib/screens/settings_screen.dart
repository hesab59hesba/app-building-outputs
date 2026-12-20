import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_settings.dart';
import '../state/habit_store.dart';
import '../widgets/confirm_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.settings,
  });

  final HabitStore store;
  final AppSettings settings;

  Future<void> _resetToday(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.restart_alt_rounded,
      title: "Reset today's checklist?",
      message:
          'This unchecks every habit for today. Past days stay as they are.',
      confirmLabel: 'Reset',
      cancelLabel: 'Keep checks',
    );
    if (!confirmed) return;

    HapticFeedback.mediumImpact();
    store.resetDay();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Today's checklist is fresh again.")),
      );
    }
  }

  Future<void> _clearAll(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_sweep_outlined,
      title: 'Delete all habits?',
      message:
          'Every habit and its check-in history will be removed. This cannot be undone.',
      confirmLabel: 'Delete all',
      cancelLabel: 'Keep them',
      destructive: true,
    );
    if (!confirmed) return;

    HapticFeedback.mediumImpact();
    store.clearAll();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All habits deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, settings]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return CustomScrollView(
          primary: false,
          slivers: [
            const SliverAppBar.large(title: Text('Settings')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _SectionLabel('Appearance'),
                    _Panel(
                      children: [
                        _ThemeOption(
                          mode: ThemeMode.system,
                          settings: settings,
                          icon: Icons.brightness_auto_rounded,
                          title: 'System default',
                          subtitle: 'Follows your device setting',
                        ),
                        const _PanelDivider(),
                        _ThemeOption(
                          mode: ThemeMode.light,
                          settings: settings,
                          icon: Icons.light_mode_rounded,
                          title: 'Light',
                          subtitle: 'Bright surfaces all day',
                        ),
                        const _PanelDivider(),
                        _ThemeOption(
                          mode: ThemeMode.dark,
                          settings: settings,
                          icon: Icons.dark_mode_rounded,
                          title: 'Dark',
                          subtitle: 'Dim surfaces for low light',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const _SectionLabel('Daily checklist'),
                    _Panel(
                      children: [
                        _ActionTile(
                          icon: Icons.restart_alt_rounded,
                          title: 'Reset today',
                          subtitle: 'Uncheck every habit for today',
                          onTap: store.isEmpty
                              ? null
                              : () => _resetToday(context),
                        ),
                        const _PanelDivider(),
                        _ActionTile(
                          icon: Icons.delete_sweep_outlined,
                          title: 'Delete all habits',
                          subtitle: 'Clear every habit and its history',
                          onTap:
                              store.isEmpty ? null : () => _clearAll(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const _SectionLabel('About'),
                    _Panel(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.auto_awesome_rounded,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Load 26-1',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          'Version 1.0.0',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'A calm daily checklist for the habits you want to keep. This build holds your habits in memory for the current session.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class _PanelDivider extends StatelessWidget {
  const _PanelDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context)
          .colorScheme
          .outlineVariant
          .withValues(alpha: 0.5),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.mode,
    required this.settings,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final ThemeMode mode;
  final AppSettings settings;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = settings.themeMode == mode;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(
        icon,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: selected ? scheme.primary : scheme.outline,
      ),
      selected: selected,
      selectedColor: scheme.onSurface,
      selectedTileColor: scheme.secondaryContainer.withValues(alpha: 0.4),
      onTap: () {
        HapticFeedback.selectionClick();
        settings.setThemeMode(mode);
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      enabled: onTap != null,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: onTap == null ? scheme.onSurface.withValues(alpha: 0.38) : null,
      ),
      onTap: onTap,
    );
  }
}
