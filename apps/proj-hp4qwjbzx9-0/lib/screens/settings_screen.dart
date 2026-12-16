import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/article.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_format.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<({String label, double scale})> _readerOptions = [
    (label: 'مضغوط', scale: 0.9),
    (label: 'مريح', scale: 1.0),
    (label: 'كبير', scale: 1.15),
    (label: 'كبير جدًا', scale: 1.35),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final systemScale = MediaQuery.textScalerOf(context).scale(100) / 100;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.xl,
          AppSpace.xl,
          AppSpace.xxl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text('الإعدادات', style: theme.textTheme.displayMedium),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'خصّص موجزك وطريقة قراءتك بما يناسبك.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpace.xl),
          _SectionLabel(title: 'المظهر'),
          const SizedBox(height: AppSpace.sm),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر الوضع الذي يريح عينيك.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpace.md),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text('تلقائي'),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text('فاتح'),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text('داكن'),
                    ),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (selection) {
                    HapticFeedback.selectionClick();
                    state.setThemeMode(selection.first);
                  },
                  style: const ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(Size(48, 48)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          _SectionLabel(
            title: 'حجم نص المقال',
            description: 'يُطبّق داخل شاشة القراءة فقط.',
          ),
          const SizedBox(height: AppSpace.sm),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    for (final option in _readerOptions)
                      ChoiceChip(
                        label: Text(option.label),
                        selected:
                            (state.readerScale - option.scale).abs() < 0.01,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          state.setReaderScale(option.scale);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.md),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(
                        systemScale * state.readerScale,
                      ),
                    ),
                    child: Text(
                      'هكذا سيبدو نص المقال أثناء القراءة.',
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          _SectionLabel(
            title: 'أقسام موجزك',
            description: 'تظهر قصص هذه الأقسام في موجزك اليومي.',
          ),
          const SizedBox(height: AppSpace.sm),
          _Panel(
            child: Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                ChoiceChip(
                  label: const Text('كل الأقسام'),
                  selected: state.allTopicsSelected,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    state.selectAllTopics();
                  },
                ),
                for (final topic in SampleDigest.topics)
                  FilterChip(
                    label: Text(topic),
                    selected: state.isTopicSelected(topic),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      state.toggleTopic(topic);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          _SectionLabel(title: 'حصيلتك'),
          const SizedBox(height: AppSpace.sm),
          _Panel(
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    icon: Icons.bookmark_rounded,
                    value: arabicDigits(state.savedCount),
                    label: 'قصة محفوظة',
                  ),
                ),
                Container(
                  width: 1,
                  height: 52,
                  color: scheme.outlineVariant,
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.check_circle_rounded,
                    value: arabicDigits(state.readCount),
                    label: 'قصة قرأتها',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          _SectionLabel(title: 'عن موجز'),
          const SizedBox(height: AppSpace.sm),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'موجز',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'نسختك اليومية من الأخبار، بقراءة هادئة وحفظ سهل.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  'هذه النسخة التجريبية تعمل بمحتوى محلي دون اتصال بالإنترنت، وتُحفظ اختياراتك أثناء الجلسة فقط.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        if (description != null) ...[
          const SizedBox(height: 2),
          Text(description!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: child,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: scheme.primary),
            const SizedBox(width: AppSpace.sm),
            Text(value, style: theme.textTheme.headlineSmall),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium,
        ),
      ],
    );
  }
}
