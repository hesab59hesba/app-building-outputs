import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 11';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(name);
  final corner = style.toLowerCase().contains('sharp') ? 92 : 132;

  final full = img.Image(width: 1024, height: 1024, numChannels: 3);
  img.fill(full, color: palette.background);
  img.fillCircle(
    full,
    x: 150,
    y: 130,
    radius: 360,
    color: palette.light,
    antialias: true,
  );
  img.fillCircle(
    full,
    x: 930,
    y: 950,
    radius: 330,
    color: palette.dark,
    antialias: true,
  );
  _drawSymbol(full, palette, corner);

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette, corner);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(full));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Wrote ${directory.path}/app_icon.png and app_icon_foreground.png '
    'for "$name" ($style).',
  );
}

void _drawSymbol(img.Image canvas, _Palette palette, int corner) {
  final ink = img.ColorRgb8(38, 63, 57);
  final muted = img.ColorRgb8(184, 204, 198);
  final barBackground = img.ColorRgb8(222, 236, 230);
  final shadow = img.ColorRgba8(14, 48, 41, 72);

  img.fillRect(
    canvas,
    x1: 212,
    y1: 220,
    x2: 844,
    y2: 844,
    radius: corner,
    color: shadow,
  );
  img.fillRect(
    canvas,
    x1: 196,
    y1: 200,
    x2: 828,
    y2: 824,
    radius: corner,
    color: palette.card,
  );

  const rowCenters = [352, 512, 672];
  const lineStarts = [414, 414, 414];
  const lineEnds = [736, 664, 740];

  for (var i = 0; i < rowCenters.length; i++) {
    final centerY = rowCenters[i];
    final checked = i < 2;

    if (checked) {
      img.fillCircle(
        canvas,
        x: 328,
        y: centerY,
        radius: 52,
        color: palette.accent,
        antialias: true,
      );
      _drawCheck(canvas, 328, centerY, img.ColorRgb8(250, 255, 252));
      _drawLine(
        canvas,
        lineStarts[i],
        centerY,
        lineEnds[i],
        centerY,
        ink,
        36,
      );
    } else {
      img.fillCircle(
        canvas,
        x: 328,
        y: centerY,
        radius: 52,
        color: muted,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: 328,
        y: centerY,
        radius: 44,
        color: palette.card,
        antialias: true,
      );
      _drawLine(
        canvas,
        lineStarts[i],
        centerY,
        lineEnds[i],
        centerY,
        muted,
        36,
      );
    }
  }

  img.fillRect(
    canvas,
    x1: 328,
    y1: 748,
    x2: 744,
    y2: 766,
    radius: 9,
    color: barBackground,
  );
  img.fillRect(
    canvas,
    x1: 328,
    y1: 748,
    x2: 556,
    y2: 766,
    radius: 9,
    color: palette.accent,
  );
}

void _drawCheck(img.Image canvas, int cx, int cy, img.Color color) {
  _drawLine(canvas, cx - 21, cy + 1, cx - 6, cy + 17, color, 14);
  _drawLine(canvas, cx - 6, cy + 17, cx + 25, cy - 18, color, 14);
}

void _drawLine(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  img.Color color,
  int thickness,
) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final radius = thickness ~/ 2;
  img.fillCircle(
    canvas,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}

_Palette _paletteFor(String name) {
  var hash = 0;
  for (final unit in name.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }

  final palettes = [
    _Palette(
      background: img.ColorRgb8(47, 111, 98),
      light: img.ColorRgb8(62, 133, 119),
      dark: img.ColorRgb8(36, 87, 77),
      accent: img.ColorRgb8(47, 126, 110),
      card: img.ColorRgb8(244, 251, 247),
    ),
    _Palette(
      background: img.ColorRgb8(53, 108, 117),
      light: img.ColorRgb8(68, 134, 143),
      dark: img.ColorRgb8(39, 83, 91),
      accent: img.ColorRgb8(52, 127, 134),
      card: img.ColorRgb8(244, 251, 250),
    ),
    _Palette(
      background: img.ColorRgb8(58, 107, 82),
      light: img.ColorRgb8(75, 133, 104),
      dark: img.ColorRgb8(42, 80, 61),
      accent: img.ColorRgb8(62, 122, 88),
      card: img.ColorRgb8(246, 251, 246),
    ),
  ];

  return palettes[hash % palettes.length];
}

class _Palette {
  const _Palette({
    required this.background,
    required this.light,
    required this.dark,
    required this.accent,
    required this.card,
  });

  final img.Color background;
  final img.Color light;
  final img.Color dark;
  final img.Color accent;
  final img.Color card;
}
