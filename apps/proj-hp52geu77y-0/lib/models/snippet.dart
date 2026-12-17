import 'package:flutter/material.dart';

enum CodeLanguage {
  dart,
  python,
  javascript,
  typescript,
  sql,
}

extension CodeLanguageInfo on CodeLanguage {
  String get label => switch (this) {
        CodeLanguage.dart => 'Dart',
        CodeLanguage.python => 'Python',
        CodeLanguage.javascript => 'JavaScript',
        CodeLanguage.typescript => 'TypeScript',
        CodeLanguage.sql => 'SQL',
      };

  Color get color => switch (this) {
        CodeLanguage.dart => const Color(0xFF34B3A0),
        CodeLanguage.python => const Color(0xFFD9B84E),
        CodeLanguage.javascript => const Color(0xFFE7C547),
        CodeLanguage.typescript => const Color(0xFF5B9CF5),
        CodeLanguage.sql => const Color(0xFFE28A63),
      };
}

class Snippet {
  const Snippet({
    required this.id,
    required this.title,
    required this.summary,
    required this.code,
    required this.language,
    required this.author,
    required this.handle,
    required this.timeLabel,
    required this.saves,
    required this.tags,
    this.mine = false,
  });

  final String id;
  final String title;
  final String summary;
  final String code;
  final CodeLanguage language;
  final String author;
  final String handle;
  final String timeLabel;
  final int saves;
  final List<String> tags;
  final bool mine;

  String get metaLine => '\u2066$handle\u2069 · $timeLabel';

  String get initials {
    final parts = author.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '؟';
    }
    return parts.first.substring(0, 1);
  }
}
