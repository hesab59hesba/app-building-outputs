import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../scope.dart';
import '../theme.dart';
import 'shared.dart';

Future<void> showExpenseSheet(BuildContext context, {Expense? expense}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.48),
    builder: (sheetContext) => AddExpenseSheet(expense: expense),
  );
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key, this.expense});

  final Expense? expense;

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late String _categoryId;
  late DateTime _date;
  String? _amountError;

  bool get _editing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _amountController = TextEditingController(
      text: expense == null ? '' : formatAmount(expense.amount),
    );
    _titleController = TextEditingController(text: expense?.title ?? '');
    _categoryId = expense?.categoryId ?? 'food';
    _date = expense?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final store = ExpenseScope.read(context);
    final today = store.today;
    final initial = _date.isAfter(today) ? today : _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(today.year - 3, 1, 1),
      lastDate: today,
      helpText: 'اختر تاريخ المصروف',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
    );
    if (!mounted || picked == null) return;
    final current = DateTime.now();
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        current.hour,
        current.minute,
      );
    });
  }

  void _save() {
    final store = ExpenseScope.read(context);
    final amount = parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'أدخل مبلغاً أكبر من صفر');
      HapticFeedback.heavyImpact();
      return;
    }
    if (amount > 100000000) {
      setState(() => _amountError = 'المبلغ أكبر من الحد المسموح');
      HapticFeedback.heavyImpact();
      return;
    }
    final category = categoryById(_categoryId);
    final title = _titleController.text.trim().isEmpty
        ? category.label
        : _titleController.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.mediumImpact();
    if (_editing) {
      store.updateExpense(
        widget.expense!.copyWith(
          title: title,
          amount: amount,
          categoryId: _categoryId,
          date: _date,
        ),
      );
    } else {
      store.addExpense(
        title: title,
        amount: amount,
        categoryId: _categoryId,
        date: _date,
      );
    }
    Navigator.of(context).pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_editing ? 'تم تعديل المصروف' : 'تمت إضافة المصروف'),
        duration: const Duration(milliseconds: 1800),
      ),
    );
  }

  void _delete() {
    final expense = widget.expense;
    if (expense == null) return;
    final store = ExpenseScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.mediumImpact();
    store.removeById(expense.id);
    Navigator.of(context).pop();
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
    final scheme = context.colors;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final screen = MediaQuery.sizeOf(context);
    final available =
        (screen.height - inset).clamp(200.0, screen.height).toDouble();
    final store = ExpenseScope.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: available * 0.94),
        child: Material(
          color: scheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            side: BorderSide(color: tokens.cardBorder),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          _editing ? 'تعديل المصروف' : 'مصروف جديد',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        tooltip: 'إغلاق',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'المبلغ',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _amountController,
                    autofocus: !_editing,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    textAlign: TextAlign.start,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9.,٠-٩٫٬]'),
                      ),
                      LengthLimitingTextInputFormatter(10),
                    ],
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    onChanged: (_) {
                      if (_amountError != null) {
                        setState(() => _amountError = null);
                      }
                    },
                    onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                    decoration: InputDecoration(
                      hintText: '0',
                      suffixText: 'ر.س',
                      suffixStyle: textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      errorText: _amountError,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'الفئة',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final category in kCategories)
                        CategoryChoice(
                          category: category,
                          selected: _categoryId == category.id,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _categoryId = category.id);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'ملاحظة',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleController,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    style: textTheme.bodyLarge,
                    onSubmitted: (_) => FocusScope.of(context).unfocus(),
                    decoration: const InputDecoration(
                      hintText: 'على ماذا أنفقت؟ مثال: قهوة الصباح',
                      counterText: '',
                      prefixIcon: Icon(Icons.edit_note_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'التاريخ',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Material(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _pickDate,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 20,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selectedDateLabel(_date, store.now),
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.expand_more_rounded,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: <Widget>[
                      if (_editing) ...<Widget>[
                        TextButton.icon(
                          onPressed: _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.error,
                            backgroundColor: scheme.errorContainer
                                .withValues(alpha: 0.55),
                            minimumSize: const Size(72, 56),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.delete_outline_rounded, size: 20),
                          label: const Text('حذف'),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _save,
                          icon: Icon(
                            _editing ? Icons.check_rounded : Icons.add_rounded,
                            size: 22,
                          ),
                          label: Text(
                            _editing ? 'حفظ التعديلات' : 'حفظ المصروف',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryChoice extends StatelessWidget {
  const CategoryChoice({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ExpenseCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: category.label,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.8),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    category.icon,
                    size: 18,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : categoryInk(category, context),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    category.label,
                    style: textTheme.labelLarge?.copyWith(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                  if (selected) ...<Widget>[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showBudgetDialog(BuildContext context) async {
  final controller = TextEditingController();
  final store = ExpenseScope.read(context);
  controller.text = formatAmount(store.monthlyBudget);
  String? errorText;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final scheme = dialogContext.colors;
      final textTheme = Theme.of(dialogContext).textTheme;
      return StatefulBuilder(
        builder: (context, setState) {
          void submit() {
            final value = parseAmount(controller.text);
            if (value == null || value <= 0) {
              setState(() => errorText = 'أدخل مبلغاً أكبر من صفر');
              return;
            }
            if (value > 100000000) {
              setState(() => errorText = 'المبلغ أكبر من الحد المسموح');
              return;
            }
            final messenger = ScaffoldMessenger.of(dialogContext);
            store.setBudget(value);
            HapticFeedback.mediumImpact();
            Navigator.of(dialogContext).pop();
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              const SnackBar(
                content: Text('تم تحديث الميزانية'),
                duration: Duration(milliseconds: 1800),
              ),
            );
          }

          return AlertDialog(
            title: const Text('ميزانية الشهر'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'حدد سقف إنفاقك الشهري، وسنوضح لك إن كنت تتقدم عليه.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: false,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9.,٠-٩٫٬]'),
                      ),
                      LengthLimitingTextInputFormatter(10),
                    ],
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    onChanged: (_) {
                      if (errorText != null) {
                        setState(() => errorText = null);
                      }
                    },
                    onSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      labelText: 'المبلغ',
                      hintText: '3000',
                      suffixText: 'ر.س',
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final preset in const <double>[2000, 3000, 5000])
                        ActionChip(
                          label: Text(formatAmount(preset)),
                          onPressed: () {
                            controller.text = formatAmount(preset);
                            controller.selection = TextSelection.collapsed(
                              offset: controller.text.length,
                            );
                            setState(() => errorText = null);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(88, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      );
    },
  );
  controller.dispose();
}
