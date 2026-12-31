import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../models.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({super.key, required this.controller});

  void _setLevel(ExperienceLevel level) {
    if (controller.haptics) HapticFeedback.selectionClick();
    controller.setLevel(level);
  }

  void _setPalette(int index) {
    if (controller.haptics) HapticFeedback.selectionClick();
    controller.setPaletteIndex(index);
  }

  void _setDetail(DetailLevel level) {
    if (controller.haptics) HapticFeedback.selectionClick();
    controller.setDetailLevel(level);
  }

  void _reset(BuildContext context) {
    controller.resetPreferences();
    if (controller.haptics) HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت استعادة الإعدادات الافتراضية.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tune_rounded, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'خصّص تجربة BuildAI حسب دورك وذوقك. تبقى تفضيلاتك محفوظة خلال هذه الجلسة.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionIntro(
            title: 'من أنت؟',
            subtitle: 'تتكيّف الاقتراحات وتفاصيل الخطة مع احتياجك.',
          ),
          const SizedBox(height: 12),
          for (final level in ExperienceLevel.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _RoleCard(
                level: level,
                selected: controller.level == level,
                onTap: () => _setLevel(level),
              ),
            ),
          const SizedBox(height: 16),
          const _SectionIntro(
            title: 'لوحة الألوان',
            subtitle:
                'اختر لونًا أساسيًا يناسب ذوقك. يتكيّف الوضع الفاتح والداكن تلقائيًا مع النظام.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < appPalettes.length; i++)
                _PaletteChip(
                  option: appPalettes[i],
                  selected: controller.paletteIndex == i,
                  onTap: () => _setPalette(i),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionIntro(
            title: 'تفاصيل الرد',
            subtitle: 'اختر مستوى التفصيل في خطة التطبيق التي يجهّزها المنشئ.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in DetailLevel.values)
                ChoiceChip(
                  label: Text(level.label),
                  selected: controller.detailLevel == level,
                  onSelected: (_) => _setDetail(level),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'المختصر يعرض 4 مزايا و3 شاشات، والمفصّل يضيف مزايا وشاشات أكثر.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const _SectionIntro(
            title: 'التفضيلات',
            subtitle: 'لمسات صغيرة تجعل الاستخدام أكثر راحة.',
          ),
          const SizedBox(height: 12),
          Card(
            color: scheme.surfaceContainerLow,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: const Text('الاهتزاز عند الإجراءات'),
                  subtitle: const Text('ردّ فعل لمسي خفيف عند الحفظ والتنقل.'),
                  value: controller.haptics,
                  onChanged: (value) {
                    controller.setHaptics(value);
                    if (value) HapticFeedback.selectionClick();
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(),
                ),
                const ListTile(
                  leading: Icon(Icons.brightness_auto_outlined),
                  title: Text('المظهر'),
                  subtitle: Text('يتبع إعداد النظام: فاتح أو داكن تلقائيًا.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionIntro(
            title: 'حول BuildAI',
            subtitle: 'فكرة بسيطة لكل من يريد بناء تطبيق.',
          ),
          const SizedBox(height: 12),
          Card(
            color: scheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandTitle(),
                  const SizedBox(height: 12),
                  Text(
                    'يحوّل BuildAI فكرتك إلى خطة تطبيق واضحة تشمل الاسم والمزايا والشاشات واللمسة البصرية. مناسب للمبتدئين والمصممين والمطورين وأصحاب المشاريع الصغيرة.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'الإصدار 1.0.0',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _reset(context),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('استعادة الإعدادات الافتراضية'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionIntro extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionIntro({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final ExperienceLevel level;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onSecondaryContainer : scheme.onSurface;
    final secondary =
        selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.6),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.onSecondaryContainer.withValues(alpha: 0.12)
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    level.icon,
                    color: selected ? scheme.onSecondaryContainer : scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        level.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 24,
                    color: selected ? scheme.onSecondaryContainer : scheme.outline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteChip extends StatelessWidget {
  final AppPaletteOption option;
  final bool selected;
  final VoidCallback onTap;

  const _PaletteChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: 'لوحة ${option.name}',
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: option.seed,
                    shape: BoxShape.circle,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Text(
                  option.name,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? scheme.onSecondaryContainer
                        : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
