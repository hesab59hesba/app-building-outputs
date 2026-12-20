import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
    required this.card,
    required this.ink,
  });

  final int top;
  final int bottom;
  final int accent;
  final int card;
  final int ink;
}

_Palette _paletteFor(String name, String style) {
  final key = style.toLowerCase();
  final int accent;
  if (key.contains('playful')) {
    accent = 0xFFFF8A65;
  } else if (key.contains('calm')) {
    accent = 0xFF8CE0C8;
  } else if (key.contains('bold')) {
    accent = 0xFFFFB74D;
  } else {
    accent = 0xFFFFC857;
  }

  var hash = 7;
  for (final code in '$name|$key'.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  const tops = <int>[0x063B3A, 0x0A3F4A, 0x073B3F];
  const bottoms = <int>[0x0E6B63, 0x0F5E6B, 0x0B655C];

  return _Palette(
    top: tops[hash % tops.length],
    bottom: bottoms[(hash ~/ 3) % bottoms.length],
    accent: accent,
    card: 0xFFFAF5EA,
    ink: 0xFF0B4F4A,
  );
}

img.ColorRgba8 _rgba(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _lerpChannel(int a, int b, double t) => (a + (b - a) * t).round();

img.Color _lerpHex(int a, int b, double t) {
  return img.ColorRgba8(
    _lerpChannel((a >> 16) & 0xFF, (b >> 16) & 0xFF, t),
    _lerpChannel((a >> 8) & 0xFF, (b >> 8) & 0xFF, t),
    _lerpChannel(a & 0xFF, b & 0xFF, t),
    255,
  );
}

void _paintBackground(img.Image image, _Palette palette) {
  const size = 1024;
  for (var y = 0; y < size; y++) {
    final color = _lerpHex(palette.top, palette.bottom, y / (size - 1));
    img.fillRect(image, x1: 0, y1: y, x2: size - 1, y2: y, color: color);
  }

  img.fillCircle(
    image,
    x: 860,
    y: 150,
    radius: 252,
    color: _rgba(palette.accent, 34),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 108,
    y: 934,
    radius: 312,
    color: _rgba(0xFFFFFF, 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 822,
    y: 806,
    radius: 148,
    color: _rgba(palette.accent, 18),
    antialias: true,
  );
}

void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required int left,
  required int top,
  required int right,
  required int bottom,
  required bool withShadow,
}) {
  final width = right - left;
  final height = bottom - top;
  final radius = (width * 0.13).round();

  if (withShadow) {
    img.fillRect(
      image,
      x1: left,
      y1: top + 22,
      x2: right,
      y2: bottom + 22,
      radius: radius,
      color: _rgba(0x001C19, 64),
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: _rgba(palette.card),
  );

  final accentRadius = (width * 0.038).round();
  img.fillCircle(
    image,
    x: right - (width * 0.105).round(),
    y: top + (height * 0.105).round(),
    radius: accentRadius,
    color: _rgba(palette.accent),
    antialias: true,
  );

  final circleX = left + (width * 0.20).round();
  final circleRadius = (width * 0.064).round();
  final lineStart = left + (width * 0.34).round();
  final lineEnd = right - (width * 0.15).round();
  final firstRowY = top + (height * 0.26).round();
  final rowGap = (height * 0.24).round();
  final rowStroke = (width * 0.057).round();
  final checkStroke = (width * 0.026).round();

  for (var row = 0; row < 3; row++) {
    final y = firstRowY + rowGap * row;
    final isDone = row < 2;

    if (isDone) {
      img.fillCircle(
        image,
        x: circleX,
        y: y,
        radius: circleRadius,
        color: _rgba(palette.ink),
        antialias: true,
      );

      final startX = (circleX - circleRadius * 0.46).round();
      final startY = (y + circleRadius * 0.04).round();
      final elbowX = (circleX - circleRadius * 0.10).round();
      final elbowY = (y + circleRadius * 0.38).round();
      final endX = (circleX + circleRadius * 0.50).round();
      final endY = (y - circleRadius * 0.42).round();
      final capRadius = (checkStroke / 2).round();

      img.drawLine(
        image,
        x1: startX,
        y1: startY,
        x2: elbowX,
        y2: elbowY,
        color: _rgba(palette.card),
        thickness: checkStroke,
        antialias: false,
      );
      img.drawLine(
        image,
        x1: elbowX,
        y1: elbowY,
        x2: endX,
        y2: endY,
        color: _rgba(palette.card),
        thickness: checkStroke,
        antialias: false,
      );
      for (final point in <(int, int)>[
        (startX, startY),
        (elbowX, elbowY),
        (endX, endY),
      ]) {
        img.fillCircle(
          image,
          x: point.$1,
          y: point.$2,
          radius: capRadius,
          color: _rgba(palette.card),
          antialias: true,
        );
      }

      img.drawLine(
        image,
        x1: lineStart,
        y1: y,
        x2: lineEnd,
        y2: y,
        color: _rgba(palette.ink, 220),
        thickness: rowStroke,
        antialias: true,
      );
    } else {
      img.fillCircle(
        image,
        x: circleX,
        y: y,
        radius: circleRadius,
        color: _rgba(palette.ink, 95),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: circleX,
        y: y,
        radius: (circleRadius * 0.76).round(),
        color: _rgba(palette.card),
        antialias: true,
      );
      img.drawLine(
        image,
        x1: lineStart,
        y1: y,
        x2: lineEnd,
        y2: y,
        color: _rgba(palette.ink, 92),
        thickness: rowStroke,
        antialias: true,
      );
    }
  }
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 8-1';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';
  final palette = _paletteFor(name, style);

  const size = 1024;
  final opaque = img.Image(width: size, height: size, numChannels: 4);
  _paintBackground(opaque, palette);
  _paintSymbol(
    opaque,
    palette,
    left: 232,
    top: 202,
    right: 792,
    bottom: 822,
    withShadow: true,
  );

  final foreground = img.Image(width: size, height: size, numChannels: 4);
  _paintSymbol(
    foreground,
    palette,
    left: 262,
    top: 232,
    right: 762,
    bottom: 792,
    withShadow: false,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(opaque),
  );
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );
  stdout.writeln(
    'Generated assets/icon/app_icon.png and '
    'assets/icon/app_icon_foreground.png for "$name" ($style).',
  );
}
