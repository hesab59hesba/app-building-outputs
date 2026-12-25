import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

enum ImportFailureKind { emptyFile, tooLarge, notPdf, noText, unreadable }

class ImportException implements Exception {
  const ImportException(this.kind);

  final ImportFailureKind kind;

  String get title {
    switch (kind) {
      case ImportFailureKind.emptyFile:
        return 'الملف فارغ';
      case ImportFailureKind.tooLarge:
        return 'الملف كبير جداً';
      case ImportFailureKind.notPdf:
        return 'هذا الملف ليس PDF';
      case ImportFailureKind.noText:
        return 'لم نعثر على نص في هذا الملف';
      case ImportFailureKind.unreadable:
        return 'تعذّر فتح الملف';
    }
  }

  String get message {
    switch (kind) {
      case ImportFailureKind.emptyFile:
        return 'يبدو أن الملف لا يحتوي على أي بيانات. اختر ملفاً آخر وحاول من جديد.';
      case ImportFailureKind.tooLarge:
        return 'حجم الملف يتجاوز 40 ميغابايت. جرّب ملفاً أصغر ليسهل تحويله بسرعة.';
      case ImportFailureKind.notPdf:
        return 'اختر ملفاً بامتداد PDF فقط، ثم أعد المحاولة.';
      case ImportFailureKind.noText:
        return 'قد يكون الملف عبارة عن صفحات مصوّرة. جرّب ملفاً يحتوي على نص قابل للتحديد، أو اختر ملفاً آخر.';
      case ImportFailureKind.unreadable:
        return 'تأكد من أن الملف بصيغة PDF سليم وغير محمي بكلمة مرور، ثم حاول مرة أخرى.';
    }
  }

  @override
  String toString() => 'ImportException($kind)';
}

class PdfConverter {
  const PdfConverter._();

  static const int maxFileBytes = 40 * 1024 * 1024;

  static Future<List<String>> extractPages(Uint8List bytes) async {
    if (bytes.isEmpty) {
      throw const ImportException(ImportFailureKind.emptyFile);
    }
    if (bytes.length > maxFileBytes) {
      throw const ImportException(ImportFailureKind.tooLarge);
    }
    final headerLength = math.min(bytes.length, 1024);
    final header = latin1.decode(
      bytes.sublist(0, headerLength),
      allowInvalid: true,
    );
    if (!header.contains('%PDF-')) {
      throw const ImportException(ImportFailureKind.notPdf);
    }

    Map<String, Object?> payload;
    try {
      payload = await compute(_extractPagesInIsolate, bytes);
    } catch (_) {
      throw const ImportException(ImportFailureKind.unreadable);
    }
    if (payload['ok'] != true) {
      if (payload['error'] == 'empty') {
        throw const ImportException(ImportFailureKind.noText);
      }
      throw const ImportException(ImportFailureKind.unreadable);
    }
    final rawPages = (payload['pages'] as List<Object?>).cast<String>();
    final pages = rawPages.map(formatExtractedPage).toList(growable: false);
    if (pages.every((page) => page.trim().isEmpty)) {
      throw const ImportException(ImportFailureKind.noText);
    }
    return pages;
  }
}

@pragma('vm:entry-point')
Map<String, Object?> _extractPagesInIsolate(Uint8List bytes) {
  PdfDocument? document;
  try {
    document = PdfDocument(inputBytes: bytes);
    final count = document.pages.count;
    if (count == 0) {
      return <String, Object?>{'ok': false, 'error': 'empty'};
    }
    final extractor = PdfTextExtractor(document);
    final pages = <String>[];
    for (var index = 0; index < count; index++) {
      try {
        pages.add(extractorText(extractor, index));
      } catch (_) {
        pages.add('');
      }
    }
    return <String, Object?>{'ok': true, 'pages': pages};
  } catch (_) {
    return <String, Object?>{'ok': false, 'error': 'unreadable'};
  } finally {
    document?.dispose();
  }
}

String extractorText(PdfTextExtractor extractor, int pageIndex) {
  return extractor.extractText(
      startPageIndex: pageIndex, endPageIndex: pageIndex);
}

const List<(String, int)> _arabicFormGroups = <(String, int)>[
  ('ء', 1),
  ('آ', 2),
  ('أ', 2),
  ('ؤ', 2),
  ('إ', 2),
  ('ئ', 4),
  ('ا', 2),
  ('ب', 4),
  ('ة', 2),
  ('ت', 4),
  ('ث', 4),
  ('ج', 4),
  ('ح', 4),
  ('خ', 4),
  ('د', 2),
  ('ذ', 2),
  ('ر', 2),
  ('ز', 2),
  ('س', 4),
  ('ش', 4),
  ('ص', 4),
  ('ض', 4),
  ('ط', 4),
  ('ظ', 4),
  ('ع', 4),
  ('غ', 4),
  ('ف', 4),
  ('ق', 4),
  ('ك', 4),
  ('ل', 4),
  ('م', 4),
  ('ن', 4),
  ('ه', 4),
  ('و', 2),
  ('ى', 2),
  ('ي', 4),
];

final Map<int, String> _presentationForms = _buildPresentationForms();

Map<int, String> _buildPresentationForms() {
  final map = <int, String>{};
  var codePoint = 0xFE80;
  for (final group in _arabicFormGroups) {
    for (var form = 0; form < group.$2; form++) {
      map[codePoint++] = group.$1;
    }
  }
  map[0xFEF5] = 'لآ';
  map[0xFEF6] = 'لآ';
  map[0xFEF7] = 'لأ';
  map[0xFEF8] = 'لأ';
  map[0xFEF9] = 'لإ';
  map[0xFEFA] = 'لإ';
  map[0xFEFB] = 'لا';
  map[0xFEFC] = 'لا';
  map[0xFDF2] = 'الله';
  return map;
}

/// Converts Arabic presentation forms (common in PDF text layers) back to
/// standard Arabic letters and removes invisible bidi and control characters.
String normalizeExtractedText(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final mapped = _presentationForms[rune];
    if (mapped != null) {
      buffer.write(mapped);
      continue;
    }
    if (rune == 0x0640 ||
        (rune >= 0x200B && rune <= 0x200F) ||
        (rune >= 0x202A && rune <= 0x202E) ||
        (rune >= 0x2066 && rune <= 0x2069) ||
        rune == 0xFEFF ||
        rune == 0xFFFD) {
      continue;
    }
    if (rune == 0x00A0) {
      buffer.write(' ');
      continue;
    }
    if (rune == 0x0D) {
      continue;
    }
    if (rune < 0x20 && rune != 0x0A && rune != 0x09) {
      continue;
    }
    buffer.writeCharCode(rune);
  }
  return buffer.toString();
}

/// Turns raw extracted text into paragraphs separated by a blank line.
String formatExtractedPage(String raw) {
  final normalized = normalizeExtractedText(raw);
  if (normalized.trim().isEmpty) return '';

  final lines = normalized
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
      .toList();

  final blocks = <List<String>>[];
  var current = <String>[];
  for (final line in lines) {
    if (line.isEmpty) {
      if (current.isNotEmpty) {
        blocks.add(current);
        current = <String>[];
      }
    } else {
      current.add(line);
    }
  }
  if (current.isNotEmpty) {
    blocks.add(current);
  }

  final paragraphs = <String>[];
  for (final block in blocks) {
    final paragraph = _joinLines(block);
    if (paragraph.isEmpty) continue;
    if (RegExp(r'^[0-9٠-٩]{1,4}$').hasMatch(paragraph)) continue;
    paragraphs.add(paragraph);
  }
  return paragraphs.join('\n\n');
}

String _joinLines(List<String> lines) {
  var result = '';
  for (final line in lines) {
    if (line.isEmpty) continue;
    if (result.isEmpty) {
      result = line;
      continue;
    }
    if (result.endsWith('-') &&
        !result.endsWith(' -') &&
        RegExp(r'^[a-z]').hasMatch(line)) {
      result = result.substring(0, result.length - 1) + line;
    } else {
      result = '$result $line';
    }
  }
  return result.replaceAll(RegExp(r' {2,}'), ' ').trim();
}
