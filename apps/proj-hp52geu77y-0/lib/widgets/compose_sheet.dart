import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/snippet.dart';
import '../theme/app_theme.dart';

Future<bool?> showComposeSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.46),
    builder: (context) => const ComposeSheet(),
  );
}

class ComposeSheet extends StatefulWidget {
  const ComposeSheet({super.key});

  @override
  State<ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<ComposeSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  CodeLanguage _language = CodeLanguage.dart;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitting) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _submitting = true);
    final state = AppScope.of(context);
    state.addSnippet(
      title: _titleController.text,
      summary: _summaryController.text,
      code: _codeController.text,
      language: _language,
    );
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final maxHeight = (media.size.height - keyboard - 24)
        .clamp(320.0, media.size.height * 0.92)
        .toDouble();

    return AnimatedPadding(
      duration: context.motion(const Duration(milliseconds: 200)),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Material(
          color: scheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 12, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'شارك كودًا',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'مقتطف قصير، وفكرة تبقى بعدك.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'إغلاق',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    children: [
                      TextFormField(
                        controller: _titleController,
                        textInputAction: TextInputAction.next,
                        maxLength: 60,
                        decoration: const InputDecoration(
                          labelText: 'العنوان',
                          hintText: 'مثال: دالة تنتظر كل الطلبات',
                          counterText: '',
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().length < 4) {
                            return 'اكتب عنوانًا واضحًا من ٤ أحرف على الأقل.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _summaryController,
                        textInputAction: TextInputAction.next,
                        maxLength: 160,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'الفكرة باختصار',
                          hintText: 'لماذا يستحق هذا الكود الحفظ؟',
                          counterText: '',
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().length < 10) {
                            return 'اشرح الفكرة في ١٠ أحرف على الأقل.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'اللغة',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final language in CodeLanguage.values)
                            ChoiceChip(
                              label: Text(language.label),
                              selected: _language == language,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() => _language = language);
                              },
                              selectedColor: scheme.primary,
                              backgroundColor: scheme.surface,
                              labelStyle: theme.textTheme.labelLarge?.copyWith(
                                color: _language == language
                                    ? scheme.onPrimary
                                    : scheme.onSurface,
                              ),
                              side: BorderSide(
                                color: _language == language
                                    ? Colors.transparent
                                    : palette.border,
                              ),
                              showCheckmark: true,
                              checkmarkColor: scheme.onPrimary,
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _codeController,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        autocorrect: false,
                        enableSuggestions: false,
                        minLines: 7,
                        maxLines: 12,
                        style: AppTheme.codeStyle(
                          context,
                          fontSize: 13,
                          color: scheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          labelText: 'الكود',
                          hintText: 'Paste your snippet here...',
                          hintStyle: TextStyle(
                            fontFamily: 'monospace',
                            fontFamilyFallback: const ['Menlo', 'Courier New'],
                            fontSize: 13,
                            color: palette.muted,
                          ),
                          alignLabelWithHint: true,
                          filled: true,
                          fillColor: palette.surfaceAlt,
                          helperText:
                              'الصق الكود كما هو، وسنعرضه بألوانه ونسخه بضغطة واحدة.',
                          helperMaxLines: 2,
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().length < 8) {
                            return 'أضف الكود أولًا قبل النشر.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(top: BorderSide(color: palette.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.publish_rounded, size: 20),
                      label: Text(_submitting ? 'جارٍ النشر' : 'انشر الكود'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
