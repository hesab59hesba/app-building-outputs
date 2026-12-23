import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../scope.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/shared.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _monthOffset = 0;

  @override
  Widget build(BuildContext context) {
    final store = ExpenseScope.of(context);
    final scheme = context.colors;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final now = store.now;
    final isCurrent = _monthOffset == 0;
    final month = DateTime(now.year, now.month + _monthOffset, 1);
    final monthExpenses = store.expensesInMonth(month);
    final total = store.spentInMonth(month);
    final categories = store.sortedCategoryTotals(month);
    final previousBase = store.previousComparisonBase(month);
    final dayCount = isCurrent ? now.day : daysInMonth(month);
    final dailyAverage = total / (dayCount <= 0 ? 1 : dayCount);
    final chartEnd = isCurrent
        ? now
        : DateTime(month.year, month.month + 1, 0);
    final chartDays = store.sevenDaysEnding(chartEnd);

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'نظرة على إنفاقك',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'التحليل',
                      style: textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: <Widget>[
                          IconButton(
                            tooltip: 'الشهر السابق',
                            onPressed: () => setState(() => _monthOffset -= 1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                monthLabel(month),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'الشهر التالي',
                            onPressed: isCurrent
                                ? null
                                : () => setState(() => _monthOffset += 1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 136),
                  children: <Widget>[
                    if (monthExpenses.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 28),
                        child: EmptyState(
                          icon: Icons.insights_rounded,
                          title: isCurrent
                              ? 'لا بيانات هذا الشهر بعد'
                              : 'لا مصروفات في ${monthLabel(month)}',
                          message: isCurrent
                              ? 'أضف أول مصروف هذا الشهر لتظهر لك الفئات والاتجاهات هنا.'
                              : 'اختر شهراً آخر أو ارجع إلى الشهر الحالي لعرض ملخصاته.',
                          actionLabel:
                              isCurrent ? 'إضافة مصروف' : 'العودة للشهر الحالي',
                          actionIcon: isCurrent
                              ? Icons.add_rounded
                              : Icons.today_rounded,
                          onAction: isCurrent
                              ? () => showExpenseSheet(context)
                              : () => setState(() => _monthOffset = 0),
                        ),
                      )
                    else ...<Widget>[
                      SurfaceCard(
                        radius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'إجمالي الإنفاق',
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                money(total),
                                style: textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 34,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _MiniMetric(
                                    icon: Icons.calendar_view_day_rounded,
                                    label: 'متوسط اليوم',
                                    value: money(dailyAverage),
                                    color: scheme.primary,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 46,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 12),
                                  color: scheme.outlineVariant
                                      .withValues(alpha: 0.7),
                                ),
                                Expanded(
                                  child: _MiniMetric(
                                    icon: Icons.receipt_long_rounded,
                                    label: 'عدد العمليات',
                                    value: '${monthExpenses.length}',
                                    color: scheme.secondary,
                                  ),
                                ),
                              ],
                            ),
                            if (previousBase > 0) ...<Widget>[
                              const SizedBox(height: 14),
                              _ComparisonPill(
                                total: total,
                                previousBase: previousBase,
                                isCurrent: isCurrent,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      const SectionHeader(title: 'التوزيع حسب الفئة'),
                      const SizedBox(height: 8),
                      SurfaceCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: <Widget>[
                            for (var i = 0; i < categories.length; i++) ...<Widget>[
                              if (i > 0) const SizedBox(height: 16),
                              CategoryShareRow(
                                category: categories[i].key,
                                amount: categories[i].value,
                                share: total <= 0
                                    ? 0
                                    : categories[i].value / total,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      SectionHeader(
                        title: isCurrent
                            ? 'إيقاع آخر ٧ أيام'
                            : 'آخر ٧ أيام من الشهر',
                      ),
                      const SizedBox(height: 8),
                      _WeekChart(
                        key: ValueKey<String>(monthLabel(month)),
                        days: chartDays,
                        now: now,
                      ),
                      const SizedBox(height: 22),
                      _NoteCard(
                        icon: Icons.insights_rounded,
                        text:
                            'أكبر بند في ${isCurrent ? 'هذا الشهر' : monthLabel(month)} هو «${categories.first.key.label}» بنسبة ${percentLabel(categories.first.value / total)} من إنفاقك.',
                        background: scheme.secondaryContainer,
                        foreground: scheme.onSecondaryContainer,
                      ),
                      if (isCurrent) ...<Widget>[
                        const SizedBox(height: 10),
                        _paceNote(store, total, tokens),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paceNote(
    ExpenseStore store,
    double total,
    AppTokens tokens,
  ) {
    final diff = total - store.monthPaceAmount;
    if (diff > 0) {
      return _NoteCard(
        icon: Icons.speed_rounded,
        text: 'إنفاقك متقدم على إيقاع الميزانية بـ ${money(diff)} حتى اليوم.',
        background: tokens.warningContainer,
        foreground: tokens.onWarningContainer,
      );
    }
    return _NoteCard(
      icon: Icons.savings_rounded,
      text:
          'إنفاقك أقل من إيقاع الميزانية بـ ${money(-diff)} حتى اليوم. استمر بهدوء.',
      background: tokens.successContainer,
      foreground: tokens.onSuccessContainer,
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _ComparisonPill extends StatelessWidget {
  const _ComparisonPill({
    required this.total,
    required this.previousBase,
    required this.isCurrent,
  });

  final double total;
  final double previousBase;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final delta = ((total - previousBase) / previousBase * 100).round();
    final flat = delta == 0;
    final up = delta > 0;
    final Color bg = flat
        ? scheme.surfaceContainer
        : up
            ? tokens.warningContainer
            : tokens.successContainer;
    final Color fg = flat
        ? scheme.onSurfaceVariant
        : up
            ? tokens.onWarningContainer
            : tokens.onSuccessContainer;
    final IconData icon = flat
        ? Icons.trending_flat_rounded
        : up
            ? Icons.trending_up_rounded
            : Icons.trending_down_rounded;
    final String period =
        isCurrent ? 'الفترة المماثلة من الشهر الماضي' : 'الشهر الماضي';
    final String label = flat
        ? 'إنفاقك مشابه ${isCurrent ? 'للفترة المماثلة من الشهر الماضي' : 'للشهر الماضي'}'
        : 'إنفاقك ${up ? 'أعلى' : 'أقل'} من $period بـ ${delta.abs()}%';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatefulWidget {
  const _WeekChart({super.key, required this.days, required this.now});

  final List<DayTotal> days;
  final DateTime now;

  @override
  State<_WeekChart> createState() => _WeekChartState();
}

class _WeekChartState extends State<_WeekChart> {
  int _selected = 6;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final reduce = context.reducedMotion;
    final days = widget.days;
    final index = _selected < 0 ? 0 : (_selected > days.length - 1 ? days.length - 1 : _selected);
    final selected = days[index];
    final maxTotal = days.fold<double>(
      0,
      (highest, item) => item.total > highest ? item.total : highest,
    );
    final weekTotal = days.fold<double>(0, (sum, item) => sum + item.total);
    final safeMax = maxTotal <= 0 ? 1.0 : maxTotal;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      friendlyDate(selected.day, widget.now),
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        money(selected.total),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    'إجمالي ٧ أيام',
                    style: textTheme.labelSmall,
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    money(weekTotal),
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (var i = 0; i < days.length; i++)
                Expanded(
                  child: _DayBar(
                    day: days[i],
                    selected: i == index,
                    maxTotal: safeMax,
                    reduceMotion: reduce,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selected = i);
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.selected,
    required this.maxTotal,
    required this.reduceMotion,
    required this.onTap,
  });

  final DayTotal day;
  final bool selected;
  final double maxTotal;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final fraction = (day.total / maxTotal).clamp(0.0, 1.0);
    final idleColor = Color.lerp(scheme.primary, scheme.surface, 0.42)!;
    return Semantics(
      button: true,
      selected: selected,
      label: '${weekdayName(day.day)} ${monthDay(day.day)}، ${money(day.total)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                height: 108,
                child: Align(
                  alignment: AlignmentDirectional.bottomCenter,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: <Widget>[
                      Container(
                        width: 22,
                        height: 108,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: fraction.toDouble()),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          final height =
                              day.total <= 0 ? 6.0 : 10 + 96 * value;
                          return Container(
                            width: 22,
                            height: height,
                            decoration: BoxDecoration(
                              color: selected ? scheme.primary : idleColor,
                              borderRadius: BorderRadius.circular(11),
                              border: selected
                                  ? Border.all(color: scheme.primary, width: 1.5)
                                  : null,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weekdayShort(day.day),
                style: textTheme.labelSmall?.copyWith(
                  color:
                      selected ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? scheme.primary : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: foreground, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
