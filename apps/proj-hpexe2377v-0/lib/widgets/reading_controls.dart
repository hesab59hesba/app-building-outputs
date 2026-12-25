import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/reading_preferences.dart';
import '../theme/reader_palette.dart';

class ReadingControls extends StatelessWidget {
  const ReadingControls({
    super.key,
    required this.preferences,
    required this.onChanged,
    this.showPreview = true,
  });

  final ReadingPreferences preferences;
  final ValueChanged<ReadingPreferences> onChanged;
  final bool showPreview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = ReaderPalette.resolve(preferences.tone, theme.brightness);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showPreview) ...<Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.divider),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              style: TextStyle(
                color: palette.foreground,
                fontSize: preferences.fontSize,
                height: preferences.lineHeight,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.1,
              ),
              child: Text(
                'القراءة الهادئة تبدأ بخطٍّ مريح، ومساحة تتنفّس فيها الكلمات.',
                textAlign: TextAlign.start,
                textDirection: TextDirection.rtl,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        _SliderBlock(
          icon: Icons.format_size_rounded,
          title: 'حجم الخط',
          valueLabel: '${preferences.fontSize.round()}',
          value: preferences.fontSize,
          min: 16,
          max: 32,
          divisions: 16,
          onChanged: (value) =>
              onChanged(preferences.copyWith(fontSize: value.roundToDouble())),
          onChangeEnd: (_) => HapticFeedback.selectionClick(),
        ),
        const SizedBox(height: 8),
        _SliderBlock(
          icon: Icons.format_line_spacing_rounded,
          title: 'تباعد الأسطر',
          valueLabel: preferences.lineHeight.toStringAsFixed(1),
          value: preferences.lineHeight,
          min: 1.5,
          max: 2.3,
          divisions: 8,
          onChanged: (value) => onChanged(
            preferences.copyWith(
              lineHeight: (value * 10).roundToDouble() / 10,
            ),
          ),
          onChangeEnd: (_) => HapticFeedback.selectionClick(),
        ),
        const SizedBox(height: 16),
        Text(
          'لون الصفحة',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ReaderTone.values.map((tone) {
            final selected = preferences.tone == tone;
            return ChoiceChip(
              selected: selected,
              showCheckmark: false,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                onChanged(preferences.copyWith(tone: tone));
              },
              avatar: _ToneSwatch(tone: tone, brightness: theme.brightness),
              label: Text(_toneLabel(tone)),
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
              selectedColor: scheme.primaryContainer,
              backgroundColor: scheme.surfaceContainerHigh,
              side: BorderSide.none,
              shape: const StadiumBorder(),
            );
          }).toList(growable: false),
        ),
        if (!preferences.isDefault) ...<Widget>[
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                onChanged(const ReadingPreferences());
              },
              icon: const Icon(Icons.restart_alt_rounded, size: 20),
              label: const Text('إعادة الضبط'),
            ),
          ),
        ],
      ],
    );
  }

  static String _toneLabel(ReaderTone tone) {
    switch (tone) {
      case ReaderTone.auto:
        return 'تلقائي';
      case ReaderTone.paper:
        return 'ورقي';
      case ReaderTone.light:
        return 'فاتح';
      case ReaderTone.dark:
        return 'داكن';
    }
  }
}

class _ToneSwatch extends StatelessWidget {
  const _ToneSwatch({required this.tone, required this.brightness});

  final ReaderTone tone;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAuto = tone == ReaderTone.auto;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isAuto ? null : ReaderPalette.swatchFor(tone, brightness),
        gradient: isAuto
            ? LinearGradient(
                colors: <Color>[
                  ReaderPalette.paper.background,
                  ReaderPalette.dark.background,
                ],
              )
            : null,
        border: Border.all(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _SliderBlock extends StatelessWidget {
  const _SliderBlock({
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final IconData icon;
  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 20, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
          semanticFormatterCallback: (_) => '$title $valueLabel',
        ),
      ],
    );
  }
}
