import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'app_store.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

Future<bool?> showAddExpenseSheet(BuildContext context, AppStore store) {
  return _showDetentSheet<bool>(
    context,
    (BuildContext _) => _AddExpenseSheet(store: store),
  );
}

Future<Member?> showAddMemberSheet(BuildContext context, AppStore store) {
  return _showDetentSheet<Member>(
    context,
    (BuildContext _) => _AddMemberSheet(store: store),
  );
}

Future<bool?> showSettlementSheet(
  BuildContext context,
  AppStore store, {
  String? fromId,
  String? toId,
  int? amountCents,
}) {
  return _showDetentSheet<bool>(
    context,
    (BuildContext _) => _SettlementSheet(
      store: store,
      fromId: fromId,
      toId: toId,
      amountCents: amountCents,
    ),
  );
}

Future<bool?> showExpenseDetailsSheet(
  BuildContext context,
  AppStore store,
  String expenseId,
) {
  Expense? expense;
  for (final Expense item in store.expenses) {
    if (item.id == expenseId) {
      expense = item;
      break;
    }
  }
  if (expense == null) {
    return Future<bool?>.value(false);
  }
  return _showDetentSheet<bool>(
    context,
    (BuildContext _) => _ExpenseDetailsSheet(store: store, expense: expense!),
  );
}

Future<T?> _showDetentSheet<T>(BuildContext context, WidgetBuilder builder) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: scheme.scrim.withValues(alpha: 0.48),
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: builder(sheetContext),
      );
    },
  );
}

TextStyle _chipLabelStyle(BuildContext context, bool selected) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return TextStyle(
    fontSize: 14,
    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
    color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
  );
}

String? _validateAmount(String? value) {
  if (parseAmountToCents(value ?? '') == null) {
    return 'أدخل مبلغاً صحيحاً أكبر من صفر';
  }
  return null;
}

List<TextInputFormatter> get _amountFormatters => <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫]')),
      LengthLimitingTextInputFormatter(12),
    ];

class _DetentSheet extends StatelessWidget {
  const _DetentSheet({
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.initialSize = 0.9,
    this.minSize = 0.55,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final double initialSize;
  final double minSize;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: initialSize,
      minChildSize: minSize,
      maxChildSize: 0.96,
      snap: true,
      snapSizes: <double>[initialSize, 0.96],
      builder: (BuildContext context, ScrollController scrollController) {
        return Material(
          color: scheme.surfaceContainerLow,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(title, style: theme.textTheme.headlineSmall),
                            if (subtitle != null) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                subtitle!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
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
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: child,
                ),
              ),
              if (footer != null)
                SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: footer!,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SheetSectionLabel extends StatelessWidget {
  const _SheetSectionLabel(this.label, {this.icon, this.trailing});

  final String label;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _AddExpenseSheet extends StatefulWidget {
  const _AddExpenseSheet({required this.store});

  final AppStore store;

  @override
  State<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<_AddExpenseSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  ExpenseCategory _category = ExpenseCategory.food;
  String _payerId = '';
  Set<String> _participantIds = <String>{};
  Uint8List? _receiptBytes;
  String? _receiptName;
  bool _picking = false;
  String? _participantError;
  String? _receiptError;

  @override
  void initState() {
    super.initState();
    final List<Member> members = widget.store.members;
    _payerId = members.isNotEmpty ? members.first.id : '';
    _participantIds = members.map((Member member) => member.id).toSet();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt(ImageSource source) async {
    if (_picking) {
      return;
    }
    setState(() {
      _picking = true;
      _receiptError = null;
    });
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 82,
        requestFullMetadata: false,
      );
      if (file == null) {
        if (mounted) {
          setState(() => _picking = false);
        }
        return;
      }
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      if (bytes.isEmpty) {
        setState(() {
          _picking = false;
          _receiptError = 'تعذر قراءة الصورة. جرّب صورة أخرى.';
        });
        return;
      }
      if (bytes.length > 10 * 1024 * 1024) {
        setState(() {
          _picking = false;
          _receiptError = 'الصورة كبيرة جداً. اختر صورة أصغر من 10 ميجابايت.';
        });
        return;
      }
      setState(() {
        _receiptBytes = bytes;
        _receiptName = file.name;
        _picking = false;
        _receiptError = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _picking = false;
        _receiptError = source == ImageSource.camera
            ? 'تعذر فتح الكاميرا. تأكد من السماح بالوصول ثم حاول مجدداً.'
            : 'تعذر فتح المعرض. تأكد من السماح بالوصول إلى الصور ثم حاول مجدداً.';
      });
    }
  }

  void _removeReceipt() {
    setState(() {
      _receiptBytes = null;
      _receiptName = null;
      _receiptError = null;
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final List<Member> members = widget.store.members;
    final List<String> participants = <String>[
      for (final Member member in members)
        if (_participantIds.contains(member.id)) member.id,
    ];
    setState(() {
      _participantError =
          participants.isEmpty ? 'اختر شخصاً واحداً على الأقل' : null;
    });
    if (!formValid || participants.isEmpty || _payerId.isEmpty) {
      return;
    }
    final int? cents = parseAmountToCents(_amountController.text);
    if (cents == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.store.addExpense(
      title: _titleController.text,
      amountCents: cents,
      payerId: _payerId,
      participantIds: participants,
      category: _category,
      receiptBytes: _receiptBytes,
      receiptName: _receiptName,
    );
    Navigator.of(context).pop(true);
  }

  String _splitHint(List<Member> members) {
    final int? cents = parseAmountToCents(_amountController.text);
    if (cents == null) {
      return 'أدخل المبلغ لعرض حصة كل فرد.';
    }
    final int count = members
        .where((Member member) => _participantIds.contains(member.id))
        .length;
    if (count == 0) {
      return 'اختر مشاركاً واحداً على الأقل.';
    }
    if (cents % count == 0) {
      return '${formatMoney(cents ~/ count)} لكل فرد';
    }
    return 'نحو ${formatMoney((cents / count).round())} لكل فرد';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Member> members = widget.store.members;

    if (members.isEmpty) {
      return const _DetentSheet(
        title: 'مصروف جديد',
        initialSize: 0.58,
        minSize: 0.45,
        child: EmptyStateCard(
          icon: Icons.person_add_alt_1_rounded,
          title: 'أضف عضواً أولاً',
          message:
              'أضف عضواً واحداً على الأقل من تبويب الأعضاء ثم سجّل أول مصروف.',
        ),
      );
    }

    final bool allSelected = members.every(
      (Member member) => _participantIds.contains(member.id),
    );

    return _DetentSheet(
      title: 'مصروف جديد',
      subtitle: 'سجّل من دفع، وحدّد من يشارك في المصروف.',
      initialSize: 0.92,
      minSize: 0.6,
      footer: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check_rounded),
          label: const Text('حفظ المصروف'),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(60),
              ],
              decoration: const InputDecoration(
                labelText: 'على ماذا دفعت؟',
                hintText: 'مثال: عشاء، بنزين، تذاكر',
                prefixIcon: Icon(Icons.edit_note_rounded),
                counterText: '',
              ),
              validator: (String? value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'اكتب وصفاً قصيراً للمصروف';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              inputFormatters: _amountFormatters,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'المبلغ (ر.س)',
                hintText: '0.00',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: _validateAmount,
            ),
            const _SheetSectionLabel('التصنيف', icon: Icons.category_outlined),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final ExpenseCategory category in ExpenseCategory.values)
                  ChoiceChip(
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: _category == category
                          ? scheme.onSecondaryContainer
                          : categoryTone(category, theme.brightness),
                    ),
                    label: Text(category.label),
                    labelStyle: _chipLabelStyle(context, _category == category),
                  ),
              ],
            ),
            const _SheetSectionLabel(
              'من دفع؟',
              icon: Icons.account_balance_wallet_outlined,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final Member member in members)
                  ChoiceChip(
                    selected: _payerId == member.id,
                    onSelected: (_) => setState(() => _payerId = member.id),
                    avatar: CircleAvatar(
                      radius: 8,
                      backgroundColor: memberAvatarColor(member.colorIndex),
                      foregroundColor: Colors.white,
                      child: Text(
                        member.initial,
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    ),
                    label: Text(member.name),
                    labelStyle: _chipLabelStyle(context, _payerId == member.id),
                  ),
              ],
            ),
            _SheetSectionLabel(
              'على من توزّع؟',
              icon: Icons.groups_2_outlined,
              trailing: TextButton(
                onPressed: () {
                  setState(() {
                    if (allSelected) {
                      _participantIds.clear();
                      _participantError = 'اختر شخصاً واحداً على الأقل';
                    } else {
                      _participantIds =
                          members.map((Member member) => member.id).toSet();
                      _participantError = null;
                    }
                  });
                },
                child: Text(allSelected ? 'إلغاء الكل' : 'تحديد الكل'),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final Member member in members)
                  FilterChip(
                    selected: _participantIds.contains(member.id),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _participantIds.add(member.id);
                          _participantError = null;
                        } else {
                          _participantIds.remove(member.id);
                          if (_participantIds.isEmpty) {
                            _participantError = 'اختر شخصاً واحداً على الأقل';
                          }
                        }
                      });
                    },
                    label: Text(member.name),
                    labelStyle: _chipLabelStyle(
                      context,
                      _participantIds.contains(member.id),
                    ),
                  ),
              ],
            ),
            if (_participantError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _participantError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.calculate_outlined,
                    size: 18,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _splitHint(members),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const _SheetSectionLabel(
              'صورة الإشعار',
              icon: Icons.photo_camera_back_outlined,
              trailing: Text('اختياري'),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _receiptBytes == null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'أرفق صورة الإشعار لتوثيق المصروف مع أعضاء المجموعة.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            OutlinedButton.icon(
                              onPressed: _picking
                                  ? null
                                  : () => _pickReceipt(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined,
                                  size: 18),
                              label: const Text('من المعرض'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _picking
                                  ? null
                                  : () => _pickReceipt(ImageSource.camera),
                              icon: const Icon(Icons.photo_camera_outlined,
                                  size: 18),
                              label: const Text('الكاميرا'),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ColoredBox(
                            color: scheme.surfaceContainerHighest,
                            child: SizedBox(
                              width: double.infinity,
                              height: 220,
                              child: Image.memory(
                                _receiptBytes!,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                                errorBuilder: (
                                  BuildContext context,
                                  Object error,
                                  StackTrace? stackTrace,
                                ) {
                                  return Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      color: scheme.onSurfaceVariant,
                                      size: 36,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        if (_receiptName != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            _receiptName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            OutlinedButton.icon(
                              onPressed: _picking
                                  ? null
                                  : () => _pickReceipt(ImageSource.gallery),
                              icon: const Icon(Icons.swap_horiz_rounded,
                                  size: 18),
                              label: const Text('استبدال الصورة'),
                            ),
                            TextButton.icon(
                              onPressed: _picking ? null : _removeReceipt,
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 18),
                              label: const Text('إزالة'),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            if (_picking)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: <Widget>[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'جارٍ تجهيز الصورة...',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_receiptError != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.error_outline_rounded,
                        size: 18, color: scheme.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _receiptError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet({required this.store});

  final AppStore store;

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final String cleaned = (value ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) {
      return 'اكتب اسم العضو';
    }
    final bool exists = widget.store.members.any(
      (Member member) => member.name.toLowerCase() == cleaned.toLowerCase(),
    );
    if (exists) {
      return 'هذا الاسم موجود بالفعل';
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    HapticFeedback.mediumImpact();
    final Member member = widget.store.addMember(_nameController.text);
    Navigator.of(context).pop(member);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return _DetentSheet(
      title: 'عضو جديد',
      subtitle: 'سيظهر العضو في المصروفات الجديدة فقط، ورصيده الحالي صفر.',
      initialSize: 0.64,
      minSize: 0.45,
      footer: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('إضافة العضو'),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              maxLength: 24,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(24),
              ],
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'اسم العضو',
                hintText: 'مثال: منى',
                prefixIcon: Icon(Icons.person_outline_rounded),
                counterText: '',
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'يمكنك إضافة العضو الآن، ثم اختياره ضمن من دفع وعلى من توزّع المصروف عند إضافته.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettlementSheet extends StatefulWidget {
  const _SettlementSheet({
    required this.store,
    this.fromId,
    this.toId,
    this.amountCents,
  });

  final AppStore store;
  final String? fromId;
  final String? toId;
  final int? amountCents;

  @override
  State<_SettlementSheet> createState() => _SettlementSheetState();
}

class _SettlementSheetState extends State<_SettlementSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  String _fromId = '';
  String _toId = '';
  String? _partyError;

  @override
  void initState() {
    super.initState();
    _initSelection();
  }

  void _initSelection() {
    final List<Member> members = widget.store.members;
    final List<Transfer> transfers = widget.store.transfers;
    int? cents;

    final bool explicitPair = widget.fromId != null &&
        widget.toId != null &&
        widget.fromId != widget.toId &&
        widget.store.memberById(widget.fromId!) != null &&
        widget.store.memberById(widget.toId!) != null;

    if (explicitPair) {
      _fromId = widget.fromId!;
      _toId = widget.toId!;
      cents = widget.amountCents;
    } else if (transfers.isNotEmpty) {
      _fromId = transfers.first.fromId;
      _toId = transfers.first.toId;
      cents = widget.amountCents ?? transfers.first.amountCents;
    } else if (members.isNotEmpty) {
      _fromId = members.last.id;
      _toId = members.length > 1 ? members.first.id : '';
      cents = widget.amountCents;
    }

    if (_fromId == _toId) {
      _toId = '';
    }
    if (cents != null) {
      _amountController.text = formatAmountInput(cents);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool partiesValid =
        _fromId.isNotEmpty && _toId.isNotEmpty && _fromId != _toId;
    setState(() {
      _partyError = partiesValid ? null : 'اختر شخصين مختلفين';
    });
    if (!formValid || !partiesValid) {
      return;
    }
    final int? cents = parseAmountToCents(_amountController.text);
    if (cents == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.store.addSettlement(
      fromId: _fromId,
      toId: _toId,
      amountCents: cents,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Member> members = widget.store.members;

    if (members.length < 2) {
      return const _DetentSheet(
        title: 'تسجيل دفعة',
        initialSize: 0.52,
        minSize: 0.42,
        child: EmptyStateCard(
          icon: Icons.group_add_outlined,
          title: 'تحتاج إلى عضوين على الأقل',
          message:
              'أضف عضواً آخر من تبويب الأعضاء لتتمكن من تسجيل دفعة بين الأعضاء.',
        ),
      );
    }

    return _DetentSheet(
      title: 'تسجيل دفعة',
      subtitle: 'سجّل مبلغاً دفعه أحد الأعضاء نقداً أو بتحويل ليُخصم من رصيده.',
      initialSize: 0.86,
      minSize: 0.58,
      footer: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check_circle_outline_rounded),
          label: const Text('تسجيل الدفعة'),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SheetSectionLabel('من دفع؟',
                icon: Icons.person_outline_rounded),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final Member member in members)
                  ChoiceChip(
                    selected: _fromId == member.id,
                    onSelected: (_) {
                      setState(() {
                        _fromId = member.id;
                        _partyError = null;
                      });
                    },
                    label: Text(member.name),
                    labelStyle: _chipLabelStyle(context, _fromId == member.id),
                  ),
              ],
            ),
            const _SheetSectionLabel('لمن دفع؟', icon: Icons.savings_outlined),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final Member member in members)
                  ChoiceChip(
                    selected: _toId == member.id,
                    onSelected: (_) {
                      setState(() {
                        _toId = member.id;
                        _partyError = null;
                      });
                    },
                    label: Text(member.name),
                    labelStyle: _chipLabelStyle(context, _toId == member.id),
                  ),
              ],
            ),
            if (_partyError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _partyError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              inputFormatters: _amountFormatters,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'المبلغ (ر.س)',
                hintText: '0.00',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'تُخصم الدفعة من رصيد الدافع وتُضاف إلى رصيد المستلم، ثم تُحدَّث خطة السداد مباشرة.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseDetailsSheet extends StatelessWidget {
  const _ExpenseDetailsSheet({required this.store, required this.expense});

  final AppStore store;
  final Expense expense;

  Future<void> _confirmDelete(BuildContext context) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('حذف المصروف؟'),
          content: Text(
            'سيُحذف «${expense.title}» وتُعاد حسابات التسوية فوراً.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                minimumSize: const Size(0, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      HapticFeedback.mediumImpact();
      store.removeExpense(expense.id);
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Member? payer = store.memberById(expense.payerId);
    final Map<String, int> shares = store.splitShares(expense);
    final List<Member> participants = <Member>[
      for (final String id in shares.keys)
        if (store.memberById(id) != null) store.memberById(id)!,
    ];

    return _DetentSheet(
      title: 'تفاصيل المصروف',
      initialSize: 0.88,
      minSize: 0.58,
      footer: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _confirmDelete(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.error,
            side: BorderSide(color: scheme.error.withValues(alpha: 0.55)),
          ),
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('حذف المصروف'),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SurfaceCard(
            color: scheme.surfaceContainer,
            showBorder: false,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CategoryBadge(category: expense.category, size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(expense.title,
                              style: theme.textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                formatMoney(expense.amountCents),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                formatRelativeDate(expense.createdAt),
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
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: <Widget>[
                    _DetailFact(
                      icon: Icons.person_outline_rounded,
                      text: 'دفعها ${payer?.name ?? 'عضو'}',
                    ),
                    _DetailFact(
                      icon: expense.category.icon,
                      text: expense.category.label,
                    ),
                    _DetailFact(
                      icon: Icons.groups_2_outlined,
                      text: '${participants.length} مشاركين',
                    ),
                    if (expense.receiptBytes != null)
                      const _DetailFact(
                        icon: Icons.image_outlined,
                        text: 'إشعار مرفق',
                      ),
                  ],
                ),
              ],
            ),
          ),
          const _SheetSectionLabel(
            'توزيع الحصة',
            icon: Icons.pie_chart_outline_rounded,
          ),
          SurfaceCard(
            color: scheme.surfaceContainer,
            showBorder: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: <Widget>[
                for (int index = 0;
                    index < participants.length;
                    index++) ...<Widget>[
                  if (index > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: <Widget>[
                        MemberAvatar(member: participants[index], radius: 15),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            participants[index].name,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatMoney(shares[participants[index].id] ?? 0),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const _SheetSectionLabel(
            'صورة الإشعار',
            icon: Icons.receipt_long_outlined,
          ),
          if (expense.receiptBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: SizedBox(
                  width: double.infinity,
                  height: 300,
                  child: Image.memory(
                    expense.receiptBytes!,
                    fit: BoxFit.contain,
                    errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.broken_image_outlined,
                              size: 40,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'تعذر عرض صورة الإشعار',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          else
            SurfaceCard(
              color: scheme.surfaceContainer,
              showBorder: false,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.no_photography_outlined,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'لم تُرفق صورة إشعار مع هذا المصروف.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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

class _DetailFact extends StatelessWidget {
  const _DetailFact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
