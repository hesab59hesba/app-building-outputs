import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/shared.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSeeAll,
    required this.onOpenInsights,
  });

  final VoidCallback onSeeAll;
  final VoidCallback onOpenInsights;

  @override
  Widget build(BuildContext context) {
    final store = ExpenseScope.of(context);
    final now = store.now;
    final textTheme = Theme.of(context).textTheme;
    final categories = store.sortedCategoryTotals(now);
    final monthSpent = store.monthSpent;
    final recent = store.recent(limit: 5);

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 136),
            children: <Widget>[
              _HomeHeader(now: now),
              const SizedBox(height: 20),
              if (store.count == 0)
                EmptyState(
                  icon: Icons.receipt_long_rounded,
                  title: 'ابدأ بتسجيل أول مصروف',
                  message:
                      'سجّل مصروفاتك اليومية بسرعة، وشاهد أين يذهب مالك خلال الشهر.',
                  actionLabel: 'إضافة أول مصروف',
                  onAction: () => showExpenseSheet(context),
                )
              else ...<Widget>[
                _BudgetCard(store: store),
                const SizedBox(height: 14),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _StatTile(
                          label: 'اليوم',
                          amount: store.todaySpent,
                          icon: Icons.today_rounded,
                          accent: context.colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          label: 'آخر ٧ أيام',
                          amount: store.lastSevenDaysTotal,
                          icon: Icons.date_range_rounded,
                          accent: context.colors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (categories.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 22),
                  SectionHeader(
                    title: 'أين ذهب المال؟',
                    actionLabel: 'التحليل',
                    onAction: onOpenInsights,
                  ),
                  const SizedBox(height: 6),
                  SurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        for (var i = 0;
                            i < categories.length && i < 3;
                            i++) ...<Widget>[
                          if (i > 0) const SizedBox(height: 16),
                          CategoryShareRow(
                            category: categories[i].key,
                            amount: categories[i].value,
                            share: monthSpent <= 0
                                ? 0
                                : categories[i].value / monthSpent,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'آخر المصروفات',
                  actionLabel: recent.isEmpty ? null : 'السجل',
                  onAction: recent.isEmpty ? null : onSeeAll,
                ),
                const SizedBox(height: 6),
                if (recent.isEmpty)
                  SurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.inbox_rounded,
                          color: context.colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'لا مصروفات بعد. أضف أول مصروف من الزر بالأسفل.',
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SurfaceCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        for (var i = 0; i < recent.length; i++) ...<Widget>[
                          if (i > 0)
                            const Divider(indent: 14, endIndent: 14, height: 1),
                          ExpenseRow(
                            expense: recent[i],
                            subtitle:
                                '${categoryById(recent[i].categoryId).label} · ${friendlyDate(recent[i].date, now)}',
                            onTap: () => showExpenseSheet(
                              context,
                              expense: recent[i],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.now});

  final DateTime now;

  String get _greeting {
    if (now.hour < 12) return 'صباح الخير';
    if (now.hour < 17) return 'طاب نهارك';
    return 'مساء الخير';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$_greeting · ${weekdayName(now)}، ${monthDay(now)}',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'مصروفاتي',
                style: textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.account_balance_wallet_rounded,
            color: scheme.onPrimaryContainer,
            size: 24,
          ),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final now = store.now;
    final spent = store.monthSpent;
    final budget = store.monthlyBudget;
    final remaining = budget - spent;
    final overBudget = spent > budget;
    final pace = store.monthPaceAmount;
    final ahead = !overBudget && spent > pace && spent > 0;
    final fraction = budget <= 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0);
    final paceFraction = store.monthPaceFraction.clamp(0.0, 1.0);
    final reduce = context.reducedMotion;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[tokens.heroStart, tokens.heroEnd],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: tokens.heroBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tokens.heroShadow,
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -70,
            end: -50,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.onHero.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -80,
            start: -40,
            child: IgnorePointer(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.onHero.withValues(alpha: 0.04),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 14, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'إنفاق ${monthLabel(now)}',
                        style: textTheme.labelLarge?.copyWith(
                          color: tokens.onHeroMuted,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: () => showBudgetDialog(context),
                      tooltip: 'تعديل الميزانية',
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 21,
                        color: tokens.onHero,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                formatAmount(spent),
                                style: textTheme.displayLarge?.copyWith(
                                  color: tokens.onHero,
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              'ر.س',
                              style: textTheme.titleMedium?.copyWith(
                                color: tokens.onHeroMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          _BudgetStatusBadge(
                            overBudget: overBudget,
                            ahead: ahead,
                          ),
                          Text(
                            overBudget
                                ? 'تجاوزت الميزانية بـ ${money(-remaining)}'
                                : 'متبقٍ ${money(remaining)} من ميزانية الشهر',
                            style: textTheme.bodyMedium?.copyWith(
                              color: tokens.onHeroMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 26,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.maxWidth;
                            return Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                PositionedDirectional(
                                  start: 0,
                                  end: 0,
                                  top: 5,
                                  height: 16,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: tokens.heroTrack,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                                PositionedDirectional(
                                  start: 0,
                                  top: 5,
                                  height: 16,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween<double>(
                                      begin: 0,
                                      end: fraction.toDouble(),
                                    ),
                                    duration: reduce
                                        ? Duration.zero
                                        : const Duration(milliseconds: 420),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, _) {
                                      final filled = (width *
                                              value.clamp(0.0, 1.0))
                                          .clamp(0.0, width)
                                          .toDouble();
                                      return Container(
                                        width: filled,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          color: overBudget
                                              ? tokens.heroBarOver
                                              : null,
                                          gradient: overBudget
                                              ? null
                                              : LinearGradient(
                                                  colors: <Color>[
                                                    tokens.heroBarStart,
                                                    tokens.heroBarEnd,
                                                  ],
                                                ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                PositionedDirectional(
                                  start: ((width - 20) * paceFraction)
                                      .clamp(0.0, (width - 20).clamp(0.0, width))
                                      .toDouble(),
                                  top: 1,
                                  child: IgnorePointer(
                                    child: Transform.flip(
                                      flipX: rtl,
                                      child: Icon(
                                        Icons.flag_rounded,
                                        size: 20,
                                        color: tokens.onHero,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Transform.flip(
                            flipX: rtl,
                            child: Icon(
                              Icons.flag_rounded,
                              size: 14,
                              color: tokens.onHeroMuted,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'المتوقع حتى اليوم ${money(pace)}',
                              style: textTheme.labelMedium?.copyWith(
                                color: tokens.onHeroMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetStatusBadge extends StatelessWidget {
  const _BudgetStatusBadge({required this.overBudget, required this.ahead});

  final bool overBudget;
  final bool ahead;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    late final Color bg;
    late final Color fg;
    late final IconData icon;
    late final String label;
    if (overBudget) {
      bg = tokens.pillOverBg;
      fg = tokens.pillOverFg;
      icon = Icons.error_outline_rounded;
      label = 'تجاوزت الميزانية';
    } else if (ahead) {
      bg = tokens.pillAheadBg;
      fg = tokens.pillAheadFg;
      icon = Icons.trending_up_rounded;
      label = 'أسرع من الإيقاع';
    } else {
      bg = tokens.pillOnTrackBg;
      fg = tokens.pillOnTrackFg;
      icon = Icons.check_circle_rounded;
      label = 'على المسار';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.amount,
    required this.icon,
    required this.accent,
  });

  final String label;
  final double amount;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              money(amount),
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
