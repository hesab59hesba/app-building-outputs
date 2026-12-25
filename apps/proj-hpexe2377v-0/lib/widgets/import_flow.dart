import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/sample_library.dart';
import '../models/reader_document.dart';
import '../services/pdf_converter.dart';
import '../state/reader_controller.dart';
import '../theme/reader_palette.dart';
import '../utils/arabic_format.dart';
import 'app_sheet.dart';

Future<void> startImportFlow(
  BuildContext context,
  ReaderController controller,
) async {
  final choice = await showAppSheet<_ImportChoice>(
    context: context,
    initialSize: 0.74,
    minSize: 0.5,
    maxSize: 0.95,
    builder: (sheetContext, scrollController) {
      final availableSamples = sampleCatalog
          .where((sample) => !controller.containsDocument(sample.documentId))
          .toList(growable: false);
      return _ImportSheetBody(
        scrollController: scrollController,
        availableSamples: availableSamples,
      );
    },
  );
  if (choice == null || !context.mounted) return;

  if (choice.source == _ImportSource.device) {
    await _importFromDevice(context, controller);
  } else if (choice.sampleId != null) {
    final sample = sampleById(choice.sampleId!);
    await _importSample(context, controller, sample);
  }
}

enum _ImportSource { device, sample }

class _ImportChoice {
  const _ImportChoice.device()
      : source = _ImportSource.device,
        sampleId = null;

  const _ImportChoice.sample(this.sampleId) : source = _ImportSource.sample;

  final _ImportSource source;
  final String? sampleId;
}

class _ImportProgress {
  const _ImportProgress(this.value, this.label);

  final double value;
  final String label;
}

class _ImportOutcome {
  const _ImportOutcome.success(ReaderDocument this.document) : failure = null;

  const _ImportOutcome.failure(ImportException this.failure) : document = null;

  final ReaderDocument? document;
  final ImportException? failure;
}

Future<void> _importFromDevice(
  BuildContext context,
  ReaderController controller,
) async {
  PlatformFile? file;
  try {
    file = await FilePicker.pickFile(
      dialogTitle: 'اختر ملف PDF',
      type: FileType.custom,
      allowedExtensions: const <String>['pdf'],
    );
  } catch (_) {
    if (!context.mounted) return;
    await _showImportErrorSheet(
      context,
      failure: const ImportException(ImportFailureKind.unreadable),
      titleOverride: 'تعذّر فتح منتقي الملفات',
      messageOverride:
          'لم نتمكن من عرض ملفات جهازك الآن. حاول مرة أخرى، أو جرّب ملفاً جاهزاً من قائمة الإضافة.',
      onRetry: () => startImportFlow(context, controller),
    );
    return;
  }
  if (file == null || !context.mounted) return;

  if (file.extension?.toLowerCase() != 'pdf') {
    await _showImportErrorSheet(
      context,
      failure: const ImportException(ImportFailureKind.notPdf),
      onRetry: () => _importFromDevice(context, controller),
    );
    return;
  }

  final knownLength = file.lengthSync();
  if (knownLength != null && knownLength > PdfConverter.maxFileBytes) {
    await _showImportErrorSheet(
      context,
      failure: const ImportException(ImportFailureKind.tooLarge),
      onRetry: () => _importFromDevice(context, controller),
    );
    return;
  }

  Uint8List bytes;
  try {
    bytes = await file.readAsBytes();
  } catch (_) {
    if (!context.mounted) return;
    await _showImportErrorSheet(
      context,
      failure: const ImportException(ImportFailureKind.unreadable),
      onRetry: () => _importFromDevice(context, controller),
    );
    return;
  }
  if (!context.mounted) return;

  final title = cleanDocumentTitle(file.name);
  await _runConversion(
    context,
    controller,
    pdfBytes: bytes,
    fileName: '$title.pdf',
    buildDocument: (pages) => documentFromExtractedPdf(
      id: 'device-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      pages: pages,
      author: 'من جهازك',
      category: 'مستورد',
      glyph: '📄',
      tone: toneForTitle(title),
      now: DateTime.now(),
    ),
    onRetry: () => _importFromDevice(context, controller),
  );
}

Future<void> _importSample(
  BuildContext context,
  ReaderController controller,
  SampleDocument sample,
) async {
  if (controller.containsDocument(sample.documentId)) return;
  Uint8List bytes;
  try {
    bytes = base64Decode(sample.pdfBase64);
  } catch (_) {
    await _showImportErrorSheet(
      context,
      failure: const ImportException(ImportFailureKind.unreadable),
      onRetry: () => _importSample(context, controller, sample),
    );
    return;
  }
  await _runConversion(
    context,
    controller,
    pdfBytes: bytes,
    fileName: '${sample.title}.pdf',
    buildDocument: (pages) => documentFromExtractedPdf(
      id: sample.documentId,
      title: sample.title,
      pages: pages,
      author: sample.author,
      category: sample.category,
      glyph: sample.glyph,
      tone: sample.tone,
      now: DateTime.now(),
    ),
    onRetry: () => _importSample(context, controller, sample),
  );
}

Future<void> _runConversion(
  BuildContext context,
  ReaderController controller, {
  required Uint8List pdfBytes,
  required String fileName,
  required ReaderDocument Function(List<String> pages) buildDocument,
  required Future<void> Function() onRetry,
}) async {
  final outcome = await showAppSheet<_ImportOutcome>(
    context: context,
    initialSize: 0.46,
    minSize: 0.38,
    maxSize: 0.62,
    isDismissible: false,
    enableDrag: false,
    builder: (sheetContext, scrollController) {
      return _ImportProgressSheet(
        fileName: fileName,
        scrollController: scrollController,
        run: (report) async {
          report(
            const _ImportProgress(0.14, 'نقرأ الملف ونتعرّف على صفحاته'),
          );
          await Future<void>.delayed(const Duration(milliseconds: 240));
          report(const _ImportProgress(0.4, 'نستخرج النص من الصفحات'));
          final pages = await PdfConverter.extractPages(pdfBytes);
          report(
            const _ImportProgress(0.82, 'نرتّب النص ليكون مريحاً للقراءة'),
          );
          await Future<void>.delayed(const Duration(milliseconds: 220));
          final document = buildDocument(pages);
          report(const _ImportProgress(1, 'جاهز للقراءة'));
          await Future<void>.delayed(const Duration(milliseconds: 320));
          return document;
        },
      );
    },
  );
  if (!context.mounted || outcome == null) return;

  final document = outcome.document;
  if (document != null) {
    controller.addDocument(document);
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('أُضيف «${document.title}» إلى مكتبتك'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'افتح الآن',
          onPressed: () => controller.openDocument(document.id),
        ),
      ),
    );
    return;
  }

  HapticFeedback.heavyImpact();
  await _showImportErrorSheet(
    context,
    failure:
        outcome.failure ?? const ImportException(ImportFailureKind.unreadable),
    onRetry: onRetry,
  );
}

Future<void> _showImportErrorSheet(
  BuildContext context, {
  required ImportException failure,
  String? titleOverride,
  String? messageOverride,
  required Future<void> Function() onRetry,
}) async {
  final retry = await showAppSheet<bool>(
    context: context,
    initialSize: 0.54,
    minSize: 0.42,
    maxSize: 0.8,
    builder: (sheetContext, scrollController) {
      final theme = Theme.of(sheetContext);
      final scheme = theme.colorScheme;
      return SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SheetHandle(),
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 36,
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              titleOverride ?? failure.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              messageOverride ?? failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                Navigator.of(sheetContext).pop(true);
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(sheetContext).pop(false),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      );
    },
  );
  if (retry == true && context.mounted) {
    await onRetry();
  }
}

class _ImportSheetBody extends StatelessWidget {
  const _ImportSheetBody({
    required this.scrollController,
    required this.availableSamples,
  });

  final ScrollController scrollController;
  final List<SampleDocument> availableSamples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: <Widget>[
        const SheetHandle(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _IconTile(
              icon: Icons.note_add_rounded,
              background: scheme.primaryContainer,
              foreground: scheme.onPrimaryContainer,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'أضف ملفاً إلى مكتبتك',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'حوّل ملف PDF إلى نص مريح للقراءة في ثوانٍ.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'من جهازك',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      color: scheme.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'ملف PDF من جهازك',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'سنتولى استخراج النص وترتيبه في صفحات مريحة.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(const _ImportChoice.device());
                },
                icon: const Icon(Icons.folder_open_rounded),
                label: const Text('اختيار ملف PDF'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'ملفات جاهزة للتجربة',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'ملفات قصيرة نضيفها لك لتجربة التحويل مباشرة.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (availableSamples.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.task_alt_rounded, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'كل الملفات التجريبية في مكتبتك الآن. يمكنك استيراد ملف من جهازك في أي وقت.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...availableSamples.map(
            (sample) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SampleTile(
                sample: sample,
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(_ImportChoice.sample(sample.id));
                },
              ),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.lock_outline_rounded,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'يُحوَّل الملف على جهازك فقط، ولا نرفع أي محتوى إلى الإنترنت.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SampleTile extends StatelessWidget {
  const _SampleTile({required this.sample, required this.onTap});

  final SampleDocument sample;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cover = CoverSwatch.of(sample.tone, scheme);
    return Semantics(
      button: true,
      label: 'أضف ${sample.title}',
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cover.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      sample.glyph,
                      style: const TextStyle(fontSize: 24, height: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        sample.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pagesCountLabel(sample.pages.length)} • ${sample.category}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.add_circle_rounded,
                  color: scheme.primary,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: foreground, size: 28),
    );
  }
}

class _ImportProgressSheet extends StatefulWidget {
  const _ImportProgressSheet({
    required this.fileName,
    required this.scrollController,
    required this.run,
  });

  final String fileName;
  final ScrollController scrollController;
  final Future<ReaderDocument> Function(void Function(_ImportProgress) report)
      run;

  @override
  State<_ImportProgressSheet> createState() => _ImportProgressSheetState();
}

class _ImportProgressSheetState extends State<_ImportProgressSheet> {
  final ValueNotifier<_ImportProgress> _progress =
      ValueNotifier<_ImportProgress>(
    const _ImportProgress(0.08, 'نفتح الملف ونتحقق منه'),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    try {
      final document = await widget.run((progress) {
        if (mounted) {
          _progress.value = progress;
        }
      });
      if (!mounted) return;
      Navigator.of(context).pop(_ImportOutcome.success(document));
    } catch (error) {
      if (!mounted) return;
      final failure = error is ImportException
          ? error
          : const ImportException(ImportFailureKind.unreadable);
      Navigator.of(context).pop(_ImportOutcome.failure(failure));
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PopScope(
      canPop: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: ValueListenableBuilder<_ImportProgress>(
          valueListenable: _progress,
          builder: (context, value, _) {
            final percent = (value.value.clamp(0, 1) * 100).round();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SheetHandle(),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_stories_rounded,
                      size: 36,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'جارٍ تجهيز ملفك',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.fileName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: value.value.clamp(0, 1),
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    semanticsLabel: 'تقدم التحويل',
                    semanticsValue: '$percent',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        value.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$percent٪',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
