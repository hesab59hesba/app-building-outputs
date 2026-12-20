import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.check,
    required this.ring,
    required this.accent,
    required this.shadow,
  });

  final img.Color bgTop;
  final img.Color bgBottom;
  final img.Color card;
  final img.Color ink;
  final img.Color inkSoft;
  final img.Color check;
  final img.Color ring;
  final img.Color accent;
  final img.Color shadow;
}

int _stableHash(String value) {
  var hash = 17;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgb(int r, int g, int b) => img.ColorRgb8(r, g, b);

img.Color _rgba(int r, int g, int b, int a) => img.ColorRgba8(r, g, b, a);

img.Color _withAlpha(img.Color color, int alpha) => img.ColorRgba8(
      color.r.toInt(),
      color.g.toInt(),
      color.b.toInt(),
      alpha,
    );

img.Color _lerpColor(img.Color a, img.Color b, double t) {
  final r = (a.r + (b.r - a.r) * t).round();
  final g = (a.g + (b.g - a.g) * t).round();
  final bl = (a.b + (b.b - a.b) * t).round();
  return img.ColorRgb8(r, g, bl);
}

_Palette _paletteFor(String style) {
  final s = style.toLowerCase();

  if (s.contains('warm') || s.contains('sun') || s.contains('amber')) {
    return _Palette(
      bgTop: _rgb(70, 38, 22),
      bgBottom: _rgb(126, 68, 34),
      card: _rgb(255, 246, 234),
      ink: _rgb(74, 42, 23),
      inkSoft: _rgb(205, 182, 160),
      check: _rgb(194, 98, 31),
      ring: _rgb(194, 98, 31),
      accent: _rgb(255, 208, 138),
      shadow: _rgba(20, 8, 2, 90),
    );
  }

  if (s.contains('cool') || s.contains('blue') || s.contains('ocean')) {
    return _Palette(
      bgTop: _rgb(15, 52, 70),
      bgBottom: _rgb(32, 96, 108),
      card: _rgb(242, 248, 247),
      ink: _rgb(19, 61, 70),
      inkSoft: _rgb(178, 200, 202),
      check: _rgb(43, 140, 132),
      ring: _rgb(43, 140, 132),
      accent: _rgb(138, 223, 216),
      shadow: _rgba(4, 16, 20, 90),
    );
  }

  if (s.contains('bold') ||
      s.contains('vibrant') ||
      s.contains('playful') ||
      s.contains('expressive')) {
    return _Palette(
      bgTop: _rgb(42, 27, 74),
      bgBottom: _rgb(86, 49, 142),
      card: _rgb(251, 244, 255),
      ink: _rgb(47, 29, 82),
      inkSoft: _rgb(196, 182, 216),
      check: _rgb(109, 74, 184),
      ring: _rgb(109, 74, 184),
      accent: _rgb(255, 209, 102),
      shadow: _rgba(12, 6, 30, 90),
    );
  }

  return _Palette(
    bgTop: _rgb(20, 62, 46),
    bgBottom: _rgb(43, 106, 77),
    card: _rgb(246, 244, 234),
    ink: _rgb(27, 67, 50),
    inkSoft: _rgb(190, 204, 195),
    check: _rgb(47, 125, 91),
    ring: _rgb(47, 125, 91),
    accent: _rgb(159, 227, 184),
    shadow: _rgba(4, 18, 12, 90),
  );
}

img.Image _drawBackground(int size, _Palette palette, int hash) {
  final image = img.Image(width: size, height: size, numChannels: 3);

  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final eased = t * t * (3 - 2 * t);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: size - 1,
      y2: y,
      color: _lerpColor(palette.bgTop, palette.bgBottom, eased),
    );
  }

  final glowX = 760 + (hash % 81) - 40;
  final glowY = 190 + ((hash ~/ 13) % 61);
  img.fillCircle(
    image,
    x: glowX,
    y: glowY,
    radius: 340,
    color: _withAlpha(palette.accent, 34),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: glowX - 30,
    y: glowY + 20,
    radius: 220,
    color: _withAlpha(palette.accent, 26),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 90,
    y: 930,
    radius: 300,
    color: _withAlpha(palette.bgTop, 80),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 90,
    y: 930,
    radius: 170,
    color: _withAlpha(palette.accent, 22),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 150,
    y: 170,
    radius: 26,
    color: palette.accent,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 880,
    y: 850,
    radius: 18,
    color: palette.accent,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 820,
    y: 900,
    radius: 10,
    color: palette.accent,
    antialias: true,
  );

  return image;
}

void _drawCheck(
  img.Image target,
  int centerX,
  int centerY,
  double scale,
  img.Color color,
  int thickness,
) {
  final p1x = (centerX - 19 * scale).round();
  final p1y = (centerY + 2 * scale).round();
  final p2x = (centerX - 5 * scale).round();
  final p2y = (centerY + 15 * scale).round();
  final p3x = (centerX + 21 * scale).round();
  final p3y = (centerY - 16 * scale).round();

  img.drawLine(
    target,
    x1: p1x,
    y1: p1y,
    x2: p2x,
    y2: p2y,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    target,
    x1: p2x,
    y1: p2y,
    x2: p3x,
    y2: p3y,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final capRadius = (thickness / 2).round();
  for (final point in [
    [p1x, p1y],
    [p2x, p2y],
    [p3x, p3y],
  ]) {
    img.fillCircle(
      target,
      x: point[0],
      y: point[1],
      radius: capRadius,
      color: color,
      antialias: true,
    );
  }
}

void _drawSymbol(
  img.Image target, {
  required int centerX,
  required int centerY,
  required double scale,
  required _Palette palette,
  required bool includeShadow,
}) {
  int sx(num v) => (centerX + v * scale).round();
  int sy(num v) => (centerY + v * scale).round();

  final cardRadius = (88 * scale).round();
  if (includeShadow) {
    img.fillRect(
      target,
      x1: sx(-250),
      y1: sy(-256),
      x2: sx(250),
      y2: sy(304),
      radius: cardRadius,
      color: palette.shadow,
    );
  }

  img.fillRect(
    target,
    x1: sx(-250),
    y1: sy(-280),
    x2: sx(250),
    y2: sy(280),
    radius: cardRadius,
    color: palette.card,
  );

  img.fillRect(
    target,
    x1: sx(-184),
    y1: sy(-216),
    x2: sx(-34),
    y2: sy(-176),
    radius: (20 * scale).round(),
    color: palette.ink,
  );
  img.fillRect(
    target,
    x1: sx(86),
    y1: sy(-216),
    x2: sx(184),
    y2: sy(-176),
    radius: (20 * scale).round(),
    color: palette.accent,
  );

  const rowOffsets = [-84, 36, 156];
  final circleRadius = (42 * scale).round();
  final ringWidth = (11 * scale).round();
  final checkThickness = (13 * scale).round().clamp(4, 40);

  for (var i = 0; i < rowOffsets.length; i++) {
    final rowY = rowOffsets[i];
    final circleX = sx(-146);
    final circleY = sy(rowY);
    final isDone = i < 2;

    if (isDone) {
      img.fillCircle(
        target,
        x: circleX,
        y: circleY,
        radius: circleRadius,
        color: palette.check,
        antialias: true,
      );
      _drawCheck(
        target,
        circleX,
        circleY,
        scale,
        palette.card,
        checkThickness,
      );
    } else {
      img.fillCircle(
        target,
        x: circleX,
        y: circleY,
        radius: circleRadius,
        color: palette.ring,
        antialias: true,
      );
      img.fillCircle(
        target,
        x: circleX,
        y: circleY,
        radius: circleRadius - ringWidth,
        color: palette.card,
        antialias: true,
      );
    }

    img.fillRect(
      target,
      x1: sx(-74),
      y1: sy(rowY - 16),
      x2: sx(188),
      y2: sy(rowY + 16),
      radius: (16 * scale).round(),
      color: isDone ? palette.ink : palette.inkSoft,
    );
  }
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'modern';
  final palette = _paletteFor(style);
  final hash = _stableHash('$name|$style');
  const size = 1024;

  final icon = _drawBackground(size, palette, hash);
  _drawSymbol(
    icon,
    centerX: size ~/ 2,
    centerY: size ~/ 2,
    scale: 1.0,
    palette: palette,
    includeShadow: true,
  );

  final foreground = img.Image(width: size, height: size, numChannels: 4);
  _drawSymbol(
    foreground,
    centerX: size ~/ 2,
    centerY: size ~/ 2,
    scale: 1.0,
    palette: palette,
    includeShadow: true,
  );

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icon for "$name" (style: $style) in ${directory.path}',
  );
}
