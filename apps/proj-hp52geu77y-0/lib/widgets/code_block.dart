import 'package:flutter/material.dart';

import '../models/snippet.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_numbers.dart';

class CodeBlock extends StatelessWidget {
  const CodeBlock({
    super.key,
    required this.code,
    required this.language,
    this.maxLines,
    this.showHeader = true,
    this.selectable = false,
    this.showLineNumbers = true,
    this.fontSize = 12.5,
  });

  final String code;
  final CodeLanguage language;
  final int? maxLines;
  final bool showHeader;
  final bool selectable;
  final bool showLineNumbers;
  final double fontSize;

  static final RegExp _tokenPattern = RegExp(
    r'''(//[^\n]*|--[^\n]*|#[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|`(?:\\.|[^`\\])*`|\b(?:abstract|as|async|await|break|case|catch|class|const|continue|default|def|do|double|dynamic|else|enum|export|extends|extension|false|final|finally|for|from|function|Future|get|if|implements|import|in|int|interface|late|let|new|null|None|on|override|return|set|static|String|super|switch|this|throw|true|try|type|typeof|var|void|while|with|yield|SELECT|FROM|WHERE|WITH|AS|OVER|PARTITION|BY|ORDER|DESC|ASC|CREATE|TABLE|JOIN|ON|GROUP|LIMIT|ROW_NUMBER|INT|TEXT|NOT|NULL)\b|\b\d+(?:\.\d+)?\b)''',
    multiLine: true,
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context);
    final codeStyle = AppTheme.codeStyle(context, fontSize: fontSize);
    final lines = code.split('\n');
    final visibleLines =
        maxLines == null ? lines : lines.take(maxLines!).toList();
    final visibleCode = visibleLines.join('\n');
    final spans = _highlight(visibleCode, palette);
    final lineNumbers = List<String>.generate(
      visibleLines.length,
      (index) => arabicNumber(index + 1),
    ).join('\n');

    final codeWidget = selectable
        ? SelectableText.rich(
            TextSpan(style: codeStyle, children: spans),
            maxLines: maxLines,
            style: codeStyle,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            cursorColor: theme.colorScheme.primary,
          )
        : Text.rich(
            TextSpan(style: codeStyle, children: spans),
            maxLines: maxLines,
            softWrap: false,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            overflow: TextOverflow.ellipsis,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: palette.codeBackground,
          border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: language.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      language.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.codeMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      countLabel(lines.length, 'سطر', 'أسطر'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.codeMuted,
                      ),
                    ),
                  ],
                ),
              ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  showHeader ? 10 : 14,
                  14,
                  14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showLineNumbers) ...[
                      Text(
                        lineNumbers,
                        textAlign: TextAlign.right,
                        style: codeStyle.copyWith(
                          color: palette.codeMuted.withValues(alpha: 0.7),
                          fontSize: (fontSize - 1.2).clamp(9, 16),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: codeWidget,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _highlight(String source, AppPalette palette) {
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _tokenPattern.allMatches(source)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: source.substring(cursor, match.start)));
      }
      final token = match.group(0)!;
      final color = _colorFor(token, palette);
      spans.add(TextSpan(text: token, style: TextStyle(color: color)));
      cursor = match.end;
    }
    if (cursor < source.length) {
      spans.add(TextSpan(text: source.substring(cursor)));
    }
    return spans;
  }

  Color _colorFor(String token, AppPalette palette) {
    if (token.startsWith('//') ||
        token.startsWith('--') ||
        token.startsWith('#') ||
        token.startsWith('/*')) {
      return palette.codeComment;
    }
    if (token.startsWith('"') ||
        token.startsWith("'") ||
        token.startsWith('`')) {
      return palette.codeString;
    }
    if (RegExp(r'^\d').hasMatch(token)) {
      return palette.codeNumber;
    }
    return palette.codeKeyword;
  }
}
