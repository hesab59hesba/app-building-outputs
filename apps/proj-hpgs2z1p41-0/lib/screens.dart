import 'package:flutter/material.dart';

import 'app_store.dart';
import 'models.dart';
import 'sheets.dart';
import 'theme.dart';
import 'widgets.dart';

void _showSnack(BuildContext context, String message) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _openAddExpense(BuildContext context, AppStore store) async {
  final bool? added = await showAddExpenseSheet(context, store);
  if (added == true && context.mounted) {
    _showSnack(context, 'تمت إضافة المصروف');
  }
}

Future<void> _openSettlement(
  BuildContext context,
  AppStore store, {
  String? fromId,
  String? toId,
  int? amountCents,
}) async {
  final bool? saved = await showSettlementSheet(
    context,
    store,
    fromId: fromId,
    toId: toId,
    amountCents: amountCents,
  );
  if (saved == true && context.mounted) {
    _showSnack(context, 'تم تسجيل الدفعة وتحديث الأرصدة');
  }
}

Future<void> _openExpenseDetails(
  BuildContext context,
  AppStore store,
  Expense expense,
) async {
  final bool? deleted =
      await showExpenseDetailsSheet(context, store, expense.id);
  if (deleted == true && context.mounted) {
    _showSnack(context, 'تم حذف المصروف');
  }
}

Widget _page({required String title, required List<Widget> children}) {
  return CustomScrollView(
    primary: false,
    slivers: <Widget>[
      SliverAppBar.large(pinned: true, title: Text(title)),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        sliver: SliverList(
          delegate: SliverChildListDelegate(children),
        ),
      ),
    ],
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.onNavigate});

  final AppStore store;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Transfer> transfers = store.transfers;
    final List<Expense> recent = store.expensesSorted.take(3).toList();

    return _page(
      title: 'صندوقي',
      children: <Widget>[
        _HeroCard(store: store),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openAddExpense(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة مصروف جديد'),
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'من يدفع لمن؟',
          actionLabel: transfers.isNotEmpty ? 'عرض الكل' : null,
          onAction: transfers.isNotEmpty ? () => onNavigate(2) : null,
        ),
        if (transfers.isEmpty)
          const EmptyStateCard(
            icon: Icons.verified_rounded,
            title: 'الحسابات متساوية',
            message: 'لا توجد مبالغ معلقة بين الأعضاء حالياً.',
          )
        else
          for (final Transfer transfer in transfers.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TransferCard(transfer: transfer, store: store),
            ),
        const SizedBox(height: 14),
        SectionHeader(
          title: 'آخر المصاريف',
          actionLabel: 'كل المصاريف',
          onAction: () => onNavigate(1),
        ),
        if (recent.isEmpty)
          const EmptyStateCard(
            icon: Icons.receipt_long_rounded,
            title: 'لا مصاريف بعد',
            message: 'أضف أول مصروف ليبدأ الصندوق بحساب الحصص والتسويات.',
          )
        else
          for (final Expense expense in recent)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ExpenseTile(
                expense: expense,
                store: store,
                onTap: () => _openExpenseDetails(context, store, expense),
              ),
            ),
        if (recent.isNotEmpty) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            'تُحفظ المصروفات والصور داخل التطبيق خلال هذه الجلسة فقط.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color onHero = scheme.onPrimary;
    final Color gradientEnd =
        Color.lerp(scheme.primary, scheme.tertiary, 0.38) ?? scheme.primary;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: <Color>[scheme.primary, gradientEnd],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -56,
            end: -36,
            child: _HeroOrb(
              size: 170,
              color: onHero.withValues(alpha: 0.09),
            ),
          ),
          PositionedDirectional(
            bottom: -72,
            start: -30,
            child: _HeroOrb(
              size: 184,
              color: onHero.withValues(alpha: 0.07),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: onHero.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child:
                          Icon(Icons.savings_rounded, color: onHero, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'صندوق المجموعة',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: onHero.withValues(alpha: 0.86),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store.groupName,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(color: onHero),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'إجمالي المصروفات',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: onHero.withValues(alpha: 0.86),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    formatMoney(store.totalSpentCents),
                    style:
                        theme.textTheme.displaySmall?.copyWith(color: onHero),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _HeroStat(
                      icon: Icons.receipt_long_rounded,
                      label: expenseCountLabel(store.expenses.length),
                    ),
                    _HeroStat(
                      icon: Icons.group_rounded,
                      label: memberCountLabel(store.members.length),
                    ),
                    _HeroStat(
                      icon: Icons.image_rounded,
                      label: receiptCountLabel(store.receiptCount),
                    ),
                    _HeroStat(
                      icon: Icons.swap_horiz_rounded,
                      label: transferCountLabel(store.transfers.length),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroOrb extends StatelessWidget {
  const _HeroOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color onHero = theme.colorScheme.onPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: onHero.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: onHero),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: onHero,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  ExpenseCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppStore store = widget.store;
    final List<Expense> all = store.expensesSorted;
    final List<Expense> visible = _filter == null
        ? all
        : all.where((Expense expense) => expense.category == _filter).toList();
    final int visibleTotal = visible.fold<int>(
      0,
      (int sum, Expense expense) => sum + expense.amountCents,
    );

    return _page(
      title: 'المصاريف',
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openAddExpense(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة مصروف'),
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: <Widget>[
              _CategoryFilterChip(
                label: 'الكل',
                selected: _filter == null,
                onSelected: () => setState(() => _filter = null),
              ),
              for (final ExpenseCategory category in ExpenseCategory.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: _CategoryFilterChip(
                    label: category.label,
                    icon: category.icon,
                    iconColor: categoryTone(category, theme.brightness),
                    selected: _filter == category,
                    onSelected: () {
                      setState(() {
                        _filter = _filter == category ? null : category;
                      });
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(expenseCountLabel(visible.length),
                style: theme.textTheme.titleSmall),
            Text(
              'إجمالي ${formatMoney(visibleTotal)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          EmptyStateCard(
            icon: _filter == null
                ? Icons.receipt_long_rounded
                : Icons.filter_alt_off_rounded,
            title:
                _filter == null ? 'لا مصاريف بعد' : 'لا مصاريف في هذا التصنيف',
            message: _filter == null
                ? 'أضف أول مصروف ليبدأ الصندوق بحساب الحصص والتسويات.'
                : 'جرّب تصنيفاً آخر أو اعرض كل المصاريف.',
            action: _filter == null
                ? null
                : TextButton(
                    onPressed: () => setState(() => _filter = null),
                    child: const Text('إظهار الكل'),
                  ),
          )
        else
          for (final Expense expense in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ExpenseTile(
                expense: expense,
                store: store,
                onTap: () => _openExpenseDetails(context, store, expense),
              ),
            ),
      ],
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.iconColor,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return FilterChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      avatar: icon != null && !selected
          ? Icon(icon, size: 18, color: iconColor ?? scheme.onSurfaceVariant)
          : null,
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
      ),
    );
  }
}

class SettleScreen extends StatelessWidget {
  const SettleScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Transfer> transfers = store.transfers;
    final List<Settlement> settlements = store.settlementsSorted;
    final List<MemberBalance> balances = store.balances;
    final int debtorCount =
        balances.where((MemberBalance item) => item.netCents < 0).length;
    final int creditorCount =
        balances.where((MemberBalance item) => item.netCents > 0).length;
    final int outstanding = transfers.fold<int>(
      0,
      (int sum, Transfer transfer) => sum + transfer.amountCents,
    );

    return _page(
      title: 'التسوية',
      children: <Widget>[
        _SettleSummaryCard(
          outstandingCents: outstanding,
          transferCount: transfers.length,
          debtorCount: debtorCount,
          creditorCount: creditorCount,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openSettlement(context, store),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('تسجيل دفعة'),
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'خطة السداد المقترحة'),
        if (transfers.isEmpty)
          const EmptyStateCard(
            icon: Icons.verified_rounded,
            title: 'كل الحسابات متساوية',
            message:
                'لا توجد تحويلات معلقة بين الأعضاء. أي دفعة جديدة ستظهر هنا.',
          )
        else
          for (final Transfer transfer in transfers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TransferCard(
                transfer: transfer,
                store: store,
                onPay: () => _openSettlement(
                  context,
                  store,
                  fromId: transfer.fromId,
                  toId: transfer.toId,
                  amountCents: transfer.amountCents,
                ),
              ),
            ),
        const SizedBox(height: 14),
        const SectionHeader(title: 'الدفعات المسجلة'),
        if (settlements.isEmpty)
          SurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.history_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'لم تُسجّل دفعات بعد. عندما يسدد أحد الأعضاء نقداً أو بتحويل، سجّلها هنا ليُحدَّث الرصيد.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final Settlement settlement in settlements)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SettlementTile(settlement: settlement, store: store),
            ),
      ],
    );
  }
}

class _SettleSummaryCard extends StatelessWidget {
  const _SettleSummaryCard({
    required this.outstandingCents,
    required this.transferCount,
    required this.debtorCount,
    required this.creditorCount,
  });

  final int outstandingCents;
  final int transferCount;
  final int debtorCount;
  final int creditorCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: scheme.onPrimaryContainer,
                  size: 23,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'إجمالي المتبقي للتسوية',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              formatMoney(outstandingCents),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: outstandingCents > 0 ? scheme.primary : scheme.onSurface,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _SummaryPill(
                icon: Icons.person_outline_rounded,
                label: debtorCountLabel(debtorCount),
              ),
              _SummaryPill(
                icon: Icons.savings_outlined,
                label: creditorCountLabel(creditorCount),
              ),
              _SummaryPill(
                icon: Icons.swap_horiz_rounded,
                label: transferCountLabel(transferCount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettlementTile extends StatelessWidget {
  const _SettlementTile({required this.settlement, required this.store});

  final Settlement settlement;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = semanticColorsOf(context);
    final Member? from = store.memberById(settlement.fromId);
    final Member? to = store.memberById(settlement.toId);
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: semantic.successContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.check_rounded,
              color: semantic.onSuccessContainer,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${from?.name ?? 'عضو'} دفع إلى ${to?.name ?? 'عضو'}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      formatMoney(settlement.amountCents),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      formatRelativeDate(settlement.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.store});

  final AppStore store;

  Future<void> _addMember(BuildContext context) async {
    final Member? member = await showAddMemberSheet(context, store);
    if (member != null && context.mounted) {
      _showSnack(context, 'تمت إضافة ${member.name}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<MemberBalance> balances = store.balances;
    return _page(
      title: 'الأعضاء',
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _addMember(context),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('إضافة عضو'),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'كم دفع كل عضو، وما حصته من المصروفات، وهل له أو عليه.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        for (final MemberBalance balance in balances)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MemberCard(balance: balance),
          ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.balance});

  final MemberBalance balance;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = semanticColorsOf(context);

    final bool isCreditor = balance.netCents > 0;
    final bool isDebtor = balance.netCents < 0;
    final Color badgeBackground = isCreditor
        ? semantic.successContainer
        : isDebtor
            ? scheme.errorContainer
            : scheme.surfaceContainerHigh;
    final Color badgeForeground = isCreditor
        ? semantic.onSuccessContainer
        : isDebtor
            ? scheme.onErrorContainer
            : scheme.onSurfaceVariant;
    final IconData badgeIcon = isCreditor
        ? Icons.savings_rounded
        : isDebtor
            ? Icons.payments_outlined
            : Icons.check_circle_outline_rounded;
    final String badgeText = isCreditor
        ? 'له ${formatMoney(balance.netCents)}'
        : isDebtor
            ? 'عليه ${formatMoney(-balance.netCents)}'
            : 'الحساب متساوٍ';

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MemberAvatar(member: balance.member, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(balance.member.name,
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 3),
                    Text(
                      'دفع ${formatMoney(balance.paidCents)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: badgeBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Icon(badgeIcon, size: 18, color: badgeForeground),
                    Text(
                      badgeText,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: badgeForeground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'حصته من المصروفات ${formatMoney(balance.shareCents)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
