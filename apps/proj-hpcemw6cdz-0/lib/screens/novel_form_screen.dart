import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/book_category.dart';
import '../core/motion.dart';
import '../data/file_validation.dart';
import '../models/novel.dart';
import '../state/library_controller.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

class NovelFormScreen extends StatefulWidget {
  const NovelFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final LibraryController controller;
  final Novel? existing;

  @override
  State<NovelFormScreen> createState() => _NovelFormScreenState();
}

class _NovelFormScreenState extends State<NovelFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey _pdfSectionKey = GlobalKey();

  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _pagesController;
  late final TextEditingController _descriptionController;

  BookCategory _category = BookCategory.novel;
  bool _published = true;
  String? _pdfSourcePath;
  String? _coverSourcePath;
  bool _removeExistingCover = false;
  bool _pickingPdf = false;
  bool _pickingCover = false;
  bool _saving = false;
  String? _pdfError;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _authorController = TextEditingController(text: existing?.author ?? '');
    _pagesController = TextEditingController(
      text: existing?.pages?.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    if (existing != null) {
      _category = existing.category;
      _published = existing.published;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _pagesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int? _parsePages(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final normalized = trimmed.replaceAllMapped(
      RegExp(r'[٠-٩۰-۹]'),
      (match) {
        final code = match[0]!.codeUnitAt(0);
        if (code >= 0x0660 && code <= 0x0669) return '${code - 0x0660}';
        if (code >= 0x06F0 && code <= 0x06F9) return '${code - 0x06F0}';
        return match[0]!;
      },
    );
    return int.tryParse(normalized);
  }

  String? _validateTitle(String? value) {
    final s = AppStrings.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return s.titleRequired;
    if (text.length < 2) return s.titleTooShort;
    if (text.length > 120) return s.titleTooLong;
    return null;
  }

  String? _validateAuthor(String? value) {
    final s = AppStrings.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return s.authorRequired;
    if (text.length < 2) return s.authorTooShort;
    if (text.length > 80) return s.authorTooLong;
    return null;
  }

  String? _validatePages(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final s = AppStrings.of(context);
    final pages = _parsePages(text);
    if (pages == null || pages < 1 || pages > 10000) return s.pagesInvalid;
    return null;
  }

  String? _validateDescription(String? value) {
    final s = AppStrings.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return s.descriptionRequired;
    if (text.length < 10) return s.descriptionTooShort;
    if (text.length > 2000) return s.descriptionTooLong;
    return null;
  }

  Future<void> _pickPdf() async {
    if (_pickingPdf || _saving) return;
    final strings = AppStrings.of(context);
    setState(() => _pickingPdf = true);
    try {
      final result = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );
      final path = result?.path;
      if (path == null) return;
      await validatePdfSource(path);
      if (!mounted) return;
      setState(() {
        _pdfSourcePath = path;
        _pdfError = null;
        _saveError = null;
      });
    } catch (error) {
      if (mounted) {
        showRiwaqSnack(
          context,
          message: strings.describeLibraryError(error),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _pickingPdf = false);
    }
  }

  Future<void> _pickCover() async {
    if (_pickingCover || _saving) return;
    final strings = AppStrings.of(context);
    setState(() => _pickingCover = true);
    try {
      final result = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      );
      final path = result?.path;
      if (path == null) return;
      await validateCoverSource(path);
      if (!mounted) return;
      setState(() {
        _coverSourcePath = path;
        _removeExistingCover = false;
        _saveError = null;
      });
    } catch (error) {
      if (mounted) {
        showRiwaqSnack(
          context,
          message: strings.describeLibraryError(error),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _pickingCover = false);
    }
  }

  void _removeCover() {
    setState(() {
      _coverSourcePath = null;
      if (widget.existing?.coverPath != null) {
        _removeExistingCover = true;
      }
    });
  }

  void _revealPdfField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _pdfSectionKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: RiwaqMotion.standard,
          curve: RiwaqMotion.enter,
          alignment: 0.1,
        );
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final strings = AppStrings.of(context);
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final existing = widget.existing;
    if (existing == null && _pdfSourcePath == null) {
      setState(() {
        _pdfError = strings.pdfRequired;
        _saveError = null;
      });
      _revealPdfField();
      return;
    }
    setState(() {
      _saving = true;
      _pdfError = null;
      _saveError = null;
    });
    final draft = NovelDraft(
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      pages: _parsePages(_pagesController.text),
      published: _published,
    );
    try {
      if (existing == null) {
        await widget.controller.createNovel(
          draft,
          pdfSourcePath: _pdfSourcePath!,
          coverSourcePath: _coverSourcePath,
        );
      } else {
        await widget.controller.updateNovel(
          existing,
          draft,
          pdfSourcePath: _pdfSourcePath,
          coverSourcePath: _coverSourcePath,
          removeCover: _removeExistingCover,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = strings.describeLibraryError(error);
      });
    }
  }

  InputDecoration _fieldDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
    String? hint,
    bool alignLabelWithHint = false,
  }) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: theme.colorScheme.surfaceContainerLowest,
    );
  }

  Widget _spinner(Color color) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2.2, color: color),
    );
  }

  BoxDecoration _cardDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: theme.colorScheme.outlineVariant),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final existing = widget.existing;
    final existingCoverPath = existing != null && !_removeExistingCover
        ? widget.controller.coverPathFor(existing)
        : null;
    final previewCoverPath = _coverSourcePath ?? existingCoverPath;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(existing == null ? s.formNewTitle : s.formEditTitle),
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final horizontal =
                  width < 500 ? 18.0 : (width < 900 ? 28.0 : 40.0);
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Padding(
                        padding:
                            EdgeInsets.fromLTRB(horizontal, 12, horizontal, 36),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildCoverCard(
                                context,
                                s,
                                theme,
                                previewCoverPath: previewCoverPath,
                                hasCover: previewCoverPath != null,
                              ),
                              const SizedBox(height: 16),
                              _buildDetailsCard(context, s, theme),
                              const SizedBox(height: 16),
                              KeyedSubtree(
                                key: _pdfSectionKey,
                                child: _buildPdfCard(context, s, theme),
                              ),
                              const SizedBox(height: 16),
                              _buildPublishCard(context, s, theme),
                              const SizedBox(height: 20),
                              if (_saveError != null) ...[
                                _FormErrorBox(message: _saveError!),
                                const SizedBox(height: 12),
                              ],
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _saving ? null : _save,
                                  icon: _saving
                                      ? _spinner(theme.colorScheme.onPrimary)
                                      : const Icon(Icons.check_rounded),
                                  label: Text(
                                      _saving ? s.savingNovel : s.saveNovel),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCoverCard(
    BuildContext context,
    AppStrings s,
    ThemeData theme, {
    required String? previewCoverPath,
    required bool hasCover,
  }) {
    final palette = RiwaqPalette.of(context);
    final existing = widget.existing;
    final previewTitle = _titleController.text.trim();
    final previewAuthor = _authorController.text.trim();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(icon: Icons.image_outlined, title: s.formCoverTitle),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 400;
              final previewSize =
                  wide ? const Size(108, 162) : const Size(132, 198);
              final preview = SizedBox(
                width: previewSize.width,
                height: previewSize.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: palette.inkDeep.withValues(
                          alpha: palette.isDark ? 0.34 : 0.18,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: BookCover(
                    title:
                        previewTitle.isEmpty ? s.formCoverTitle : previewTitle,
                    author: previewAuthor,
                    category: _category,
                    coverPath: previewCoverPath,
                    borderRadius: 14,
                  ),
                ),
              );
              final actions = Column(
                crossAxisAlignment:
                    wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                children: [
                  Wrap(
                    alignment:
                        wide ? WrapAlignment.start : WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: _pickingCover || _saving ? null : _pickCover,
                        icon: _pickingCover
                            ? _spinner(palette.gold)
                            : Icon(
                                hasCover
                                    ? Icons.photo_library_outlined
                                    : Icons.add_photo_alternate_outlined,
                              ),
                        label: Text(
                          hasCover ? s.formCoverReplace : s.formCoverPick,
                        ),
                      ),
                      if (hasCover)
                        OutlinedButton.icon(
                          onPressed:
                              _pickingCover || _saving ? null : _removeCover,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(s.formCoverRemove),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.formCoverHint,
                    textAlign: wide ? TextAlign.start : TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  if (_removeExistingCover && existing?.coverPath != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 15, color: palette.gold),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            s.coverRemoveHint,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.gold,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    preview,
                    const SizedBox(width: 18),
                    Expanded(child: actions),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  preview,
                  const SizedBox(height: 16),
                  actions,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(
    BuildContext context,
    AppStrings s,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
              icon: Icons.menu_book_outlined, title: s.formDetailsTitle),
          const SizedBox(height: 16),
          TextFormField(
            controller: _titleController,
            enabled: !_saving,
            onChanged: (_) => setState(() {}),
            validator: _validateTitle,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: _fieldDecoration(
              context,
              label: s.titleLabel,
              hint: s.titleHint,
              icon: Icons.title_rounded,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _authorController,
            enabled: !_saving,
            onChanged: (_) => setState(() {}),
            validator: _validateAuthor,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: _fieldDecoration(
              context,
              label: s.authorLabel,
              hint: s.authorHint,
              icon: Icons.edit_outlined,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<BookCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: _fieldDecoration(
              context,
              label: s.genreLabel,
              icon: _category.icon,
            ),
            items: [
              for (final category in BookCategory.ordered)
                DropdownMenuItem<BookCategory>(
                  value: category,
                  child: Text(
                    s.categoryLabel(category),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _saving
                ? null
                : (value) {
                    if (value != null) setState(() => _category = value);
                  },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _pagesController,
            enabled: !_saving,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]')),
            ],
            validator: _validatePages,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              label: s.pagesLabel,
              hint: s.pagesHint,
              icon: Icons.tag_rounded,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _descriptionController,
            enabled: !_saving,
            validator: _validateDescription,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            minLines: 3,
            maxLines: 7,
            decoration: _fieldDecoration(
              context,
              label: s.descriptionLabel,
              hint: s.descriptionHint,
              icon: Icons.notes_rounded,
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfCard(
    BuildContext context,
    AppStrings s,
    ThemeData theme,
  ) {
    final palette = RiwaqPalette.of(context);
    final existing = widget.existing;
    final hasNewPdf = _pdfSourcePath != null;
    final hasPdf = hasNewPdf || existing != null;
    final label =
        hasNewPdf ? s.pdfNewFile : (existing != null ? s.pdfCurrentFile : null);
    final name = hasNewPdf
        ? p.basename(_pdfSourcePath!)
        : (existing != null ? p.basename(existing.pdfPath) : null);
    final pickLabel = hasPdf ? s.pdfReplace : s.pdfPick;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
              icon: Icons.picture_as_pdf_outlined, title: s.pdfFieldTitle),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: palette.goldTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    hasNewPdf
                        ? Icons.upload_file_rounded
                        : Icons.picture_as_pdf_outlined,
                    color: hasPdf
                        ? palette.gold
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: name == null
                      ? Text(
                          s.pdfNoFile,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.start,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: _pickingPdf || _saving ? null : _pickPdf,
              icon: _pickingPdf
                  ? _spinner(palette.gold)
                  : Icon(
                      hasPdf
                          ? Icons.swap_horiz_rounded
                          : Icons.upload_file_rounded,
                    ),
              label: Text(pickLabel),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.pdfHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          if (_pdfError != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 18, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _pdfError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPublishCard(
      BuildContext context, AppStrings s, ThemeData theme) {
    final palette = RiwaqPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.goldTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _published ? Icons.public_rounded : Icons.edit_note_rounded,
              size: 21,
              color: palette.gold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.publishLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  s.publishHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: _published,
            onChanged:
                _saving ? null : (value) => setState(() => _published = value),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: palette.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _FormErrorBox extends StatelessWidget {
  const _FormErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
