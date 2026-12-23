import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/shared.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _categoryId;

  bool get _hasFilters => _query.trim().isNotEmpty || _categoryId != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _categoryId = null;
    });
  }

  void _handleDelete(ExpenseStore store, Expense expense) {
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.mediumImpact();
    store.removeById(expense.id);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('حذف «${expense.title}»'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => store.restore(expense),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ExpenseScope.of(context);
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = store.now;
    final all = store.allExpenses;
    final query = _query.trim();
    final filtered = all.where((expense) {
      if (_categoryId != null && expense.categoryId != _categoryId) {
        return false;
      }
      if (query.isNotEmpty) {
        final label = categoryById(expense.categoryId).label;
        if (!expense.title.contains(query) && !label.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();

    final total = filtered.fold<double>(0, (sum, e) => sum + e.amount);
    final groups = <DateTime, List<Expense>>{};
    for (final expense in filtered) {
      groups.putIfAbsent(dateOnly(expense.date), () => <Expense>[]).add(expense);
    }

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
                      'السجل',
                      style: textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'كل مصروفاتك مرتبة حسب اليوم',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'ابحث بالاسم أو الفئة',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'مسح البحث',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: kCategories.length + 1,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final category = isAll ? null : kCategories[index - 1];
                    final selected =
                        isAll ? _categoryId == null : _categoryId == category!.id;
                    return Center(
                      child: FilterChip(
                        selected: selected,
                        showCheckmark: true,
                        avatar: Icon(
                          isAll ? Icons.grid_view_rounded : category!.icon,
                          size: 18,
                          color: selected
                              ? scheme.onPrimaryContainer
                              : (isAll
                                  ? scheme.onSurfaceVariant
                                  : categoryInk(category!, context)),
                        ),
                        label: Text(isAll ? 'الكل' : category!.label),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (isAll) {
                              _categoryId = null;
                            } else {
                              _categoryId = selected ? null : category!.id;
                            }
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              if (all.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      '${_hasFilters ? 'نتائج التصفية' : 'كل المصروفات'} · ${filtered.length} عملية · ${money(total)}',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: all.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_rounded,
                        title: 'سجلك فارغ حتى الآن',
                        message:
                            'أضف مصروفك الأول وسيظهر هنا مرتباً حسب اليوم مع إمكانية البحث والتصفية.',
                        actionLabel: 'إضافة أول مصروف',
                        onAction: () => showExpenseSheet(context),
                      )
                    : filtered.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'لا توجد نتائج مطابقة',
                            message:
                                'جرّب كلمة بحث أخرى أو اختر فئة مختلفة لعرض مصروفاتك.',
                            actionLabel: 'مسح الفلاتر',
                            actionIcon: Icons.filter_alt_off_rounded,
                            onAction: _clearFilters,
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 136),
                            children: <Widget>[
                              for (final entry in groups.entries)
                                _DayGroup(
                                  day: entry.key,
                                  expenses: entry.value,
                                  now: now,
                                  onEdit: (expense) => showExpenseSheet(
                                    context,
                                    expense: expense,
                                  ),
                                  onDelete: (expense) =>
                                      _handleDelete(store, expense),
                                ),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({
    required this.day,
    required this.expenses,
    required this.now,
    required this.onEdit,
    required this.onDelete,
  });

  final DateTime day;
  final List<Expense> expenses;
  final DateTime now;
  final ValueChanged<Expense> onEdit;
  final ValueChanged<Expense> onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  friendlyDate(day, now),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                money(total),
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (var i = 0; i < expenses.length; i++) ...<Widget>[
                if (i > 0) const Divider(indent: 14, endIndent: 14, height: 1),
                Dismissible(
                  key: ValueKey<String>(expenses[i].id),
                  direction: DismissDirection.horizontal,
                  background: _DeleteBackground(scheme: scheme),
                  secondaryBackground: _DeleteBackground(scheme: scheme),
                  onDismissed: (_) => onDelete(expenses[i]),
                  child: Material(
                    color: scheme.surface,
                    child: ExpenseRow(
                      expense: expenses[i],
                      subtitle:
                          '${categoryById(expenses[i].categoryId).label} · ${clockLabel(expenses[i].date)}',
                      onTap: () => onEdit(expenses[i]),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: scheme.errorContainer,
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 6),
          Text(
            'حذف',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onErrorContainer,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
