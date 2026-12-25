import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/reader_controller.dart';
import '../widgets/app_sheet.dart';
import '../widgets/reading_controls.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final ReaderController controller;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showAppSheet<bool>(
      context: context,
      initialSize: 0.5,
      minSize: 0.42,
      maxSize: 0.72,
      builder: (sheetContext, scrollController) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SheetHandle(),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.restart_alt_rounded,
                    size: 36,
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'إعادة تعيين المكتبة؟',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'ستعود الملفات التجريبية الأساسية إلى مكتبتك، وستُحذف الملفات التي أضفتها والتقدم المحفوظ. لا يمكن التراجع عن هذه الخطوة.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(sheetContext).pop(true);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('نعم، أعد التعيين'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(false),
                child: const Text('إلغاء'),
              ),
            ],
          ),
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    controller.resetLibrary();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('أُعيدت مكتبتك إلى البداية')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return CustomScrollView(
          primary: false,
          slivers: <Widget>[
            const SliverAppBar.large(
              pinned: true,
              automaticallyImplyLeading: false,
              title: Text('الإعدادات'),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const _SectionTitle(
                          title: 'المظهر',
                          subtitle:
                              'اختر ما يريح عينيك، أو دع التطبيق يتبع إعداد جهازك.',
                        ),
                        _SettingsCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  _SettingsIcon(
                                    icon: Icons.contrast_rounded,
                                    background: scheme.primaryContainer,
                                    foreground: scheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'سمة التطبيق',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '«تلقائي» يتبع الوضع الفاتح أو الداكن في جهازك.',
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
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: <Widget>[
                                  _ThemeChoice(
                                    label: 'تلقائي',
                                    icon: Icons.brightness_auto_rounded,
                                    selected: controller.themeMode ==
                                        ThemeMode.system,
                                    onSelected: () => controller.setThemeMode(
                                      ThemeMode.system,
                                    ),
                                  ),
                                  _ThemeChoice(
                                    label: 'فاتح',
                                    icon: Icons.light_mode_rounded,
                                    selected:
                                        controller.themeMode == ThemeMode.light,
                                    onSelected: () => controller.setThemeMode(
                                      ThemeMode.light,
                                    ),
                                  ),
                                  _ThemeChoice(
                                    label: 'داكن',
                                    icon: Icons.dark_mode_rounded,
                                    selected:
                                        controller.themeMode == ThemeMode.dark,
                                    onSelected: () => controller.setThemeMode(
                                      ThemeMode.dark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        const _SectionTitle(
                          title: 'القراءة',
                          subtitle:
                              'تُطبَّق هذه الإعدادات مباشرة على نص القارئ.',
                        ),
                        _SettingsCard(
                          child: ReadingControls(
                            preferences: controller.preferences,
                            onChanged: controller.updatePreferences,
                            showPreview: false,
                          ),
                        ),
                        const SizedBox(height: 26),
                        const _SectionTitle(
                          title: 'المكتبة',
                          subtitle: 'تحكم في الملفات المحفوظة داخل التطبيق.',
                        ),
                        _SettingsCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  _SettingsIcon(
                                    icon: Icons.library_books_rounded,
                                    background: scheme.secondaryContainer,
                                    foreground: scheme.onSecondaryContainer,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'إعادة تعيين المكتبة',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'استعد الملفات التجريبية الأساسية، واحذف الملفات المضافة وتقدم القراءة.',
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
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    _confirmReset(context);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: scheme.error,
                                    side: BorderSide(
                                      color: scheme.error.withValues(
                                        alpha: 0.55,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.restart_alt_rounded,
                                    size: 20,
                                  ),
                                  label: const Text('إعادة تعيين المكتبة'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        const _SectionTitle(title: 'عن التطبيق'),
                        _SettingsCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: <Color>[
                                          scheme.primaryContainer,
                                          Color.lerp(
                                            scheme.primaryContainer,
                                            scheme.tertiaryContainer,
                                            0.6,
                                          )!,
                                        ],
                                        begin: AlignmentDirectional.topStart,
                                        end: AlignmentDirectional.bottomEnd,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.auto_stories_rounded,
                                      color: scheme.onPrimaryContainer,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'قارئي المريح',
                                          style: theme.textTheme.titleLarge,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'الإصدار 1.0 • قراءة بلا تشتيت',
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
                              const SizedBox(height: 16),
                              Text(
                                'تطبيق يحوّل ملفات PDF إلى نص هادئ ومرتب، ويحفظ لك ملفاتك وتقدمك في مكان واحد، بواجهة عربية داكنة أو فاتحة.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.7,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: const <Widget>[
                                  _FeaturePill(
                                    icon: Icons.lock_outline_rounded,
                                    label: 'تحويل على جهازك',
                                  ),
                                  _FeaturePill(
                                    icon: Icons.wifi_off_rounded,
                                    label: 'بلا إنترنت',
                                  ),
                                  _FeaturePill(
                                    icon: Icons.contrast_rounded,
                                    label: 'داكن وفاتح',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        Center(
                          child: Text(
                            'صُمّم ليمنح عينيك مساحة للراحة.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: theme.textTheme.titleLarge),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: foreground, size: 24),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 18,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
      ),
      label: Text(label),
      onSelected: (_) {
        HapticFeedback.selectionClick();
        onSelected();
      },
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
