import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../theme/app_theme.dart';
import 'brand_mark.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const SettingsSheet(),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text('الإعدادات', style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'المظهر',
              style: theme.textTheme.titleMedium?.copyWith(
                color: palette.muted,
              ),
            ),
            const SizedBox(height: 10),
            _ThemeOption(
              label: 'حسب النظام',
              icon: Icons.brightness_auto_rounded,
              selected: state.themeMode == ThemeMode.system,
              onTap: () {
                HapticFeedback.selectionClick();
                state.setThemeMode(ThemeMode.system);
              },
            ),
            const SizedBox(height: 8),
            _ThemeOption(
              label: 'فاتح',
              icon: Icons.light_mode_rounded,
              selected: state.themeMode == ThemeMode.light,
              onTap: () {
                HapticFeedback.selectionClick();
                state.setThemeMode(ThemeMode.light);
              },
            ),
            const SizedBox(height: 8),
            _ThemeOption(
              label: 'داكن',
              icon: Icons.dark_mode_rounded,
              selected: state.themeMode == ThemeMode.dark,
              onTap: () {
                HapticFeedback.selectionClick();
                state.setThemeMode(ThemeMode.dark);
              },
            ),
            const SizedBox(height: 18),
            Material(
              color: palette.surfaceAlt,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: palette.border),
              ),
              child: SwitchListTile(
                value: state.reduceMotion,
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  state.setReduceMotion(value);
                },
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                secondary: Icon(
                  Icons.motion_photos_off_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                title: Text(
                  'تقليل الحركة',
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  'نوقف الانتقالات والاحتفالات البصرية.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const BrandMark(size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'أكواد ومشاركات',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'النسخة ١٫٠',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'هذه النسخة تحتفظ بالمشاركات والمحفوظات داخل الجلسة الحالية فقط.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final duration = context.motion(const Duration(milliseconds: 220));

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: duration,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: selected ? scheme.primaryContainer : palette.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? scheme.primary.withValues(alpha: 0.45)
                    : palette.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? scheme.primary : palette.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
