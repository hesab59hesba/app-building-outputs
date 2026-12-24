import 'package:flutter/material.dart';

import '../format.dart';
import '../state/expense_store.dart';
import 'add_expense_sheet.dart';
import 'record_tab.dart';
import 'summary_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final ExpenseStore _store = ExpenseStore();
  int _tab = 0;
  late DateTime _month;

  DateTime get _currentMonth {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  bool get _canGoNext => _month.isBefore(_currentMonth);

  @override
  void initState() {
    super.initState();
    _month = _currentMonth;
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _goMonth(int delta) {
    final target = DateTime(_month.year, _month.month + delta);
    if (delta > 0 && target.isAfter(_currentMonth)) return;
    setState(() => _month = target);
  }

  Future<void> _openAddSheet() async {
    final now = DateTime.now();
    final initialDate = isSameMonth(_month, now)
        ? dateOnly(now)
        : DateTime(_month.year, _month.month, daysInMonth(_month));
    final added = await showAddExpenseSheet(
      context,
      initialDate: initialDate,
    );
    if (!mounted || added == null) return;

    final messenger = ScaffoldMessenger.of(context);
    if (!isSameMonth(added.date, _month)) {
      setState(() => _month = DateTime(added.date.year, added.date.month));
    }
    await _store.addExpense(added);
    if (!mounted) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('تم حفظ المصروف'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => _store.removeExpense(added),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة مصروف'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مصاريفي', style: textTheme.headlineSmall),
                      const SizedBox(height: 16),
                      _Tabs(
                        selected: _tab,
                        onChanged: (index) => setState(() => _tab = index),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'الشهر السابق',
                        onPressed: () => _goMonth(-1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            monthLabel(_month),
                            style: textTheme.titleMedium,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'الشهر التالي',
                        onPressed: _canGoNext ? () => _goMonth(1) : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: !_store.isLoaded
                      ? const Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                        )
                      : _tab == 0
                          ? RecordTab(
                              store: _store,
                              month: _month,
                              onAdd: _openAddSheet,
                            )
                          : SummaryTab(
                              store: _store,
                              month: _month,
                              onAdd: _openAddSheet,
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          _TabItem(
            label: 'السجل',
            selected: selected == 0,
            onTap: () => onChanged(0),
          ),
          const SizedBox(width: 24),
          _TabItem(
            label: 'الملخص',
            selected: selected == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.only(top: 10, bottom: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: textTheme.titleMedium?.copyWith(
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
