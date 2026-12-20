import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundLight,
    required this.backgroundDark,
    required this.card,
    required this.ink,
    required this.muted,
    required this.accent,
  });

  final int background;
  final int backgroundLight;
  final int backgroundDark;
  final int card;
  final int ink;
  final int muted;
  final int accent;
}

const List<int> _accentChoices = <int>[
  0xFFF4B740,
  0xFF9AD7B4,
  0xFFC9B8F0,
  0xFFF3C4A4,
];

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'modern';
  final accentIndex = _stableHash('$name|$style') % _accentChoices.length;

  final palette = _Palette(
    background: 0xFF00565A,
    backgroundLight: 0xFFFFFFFF,
    backgroundDark: 0xFF000000,
    card: 0xFFF7F2E7,
    ink: 0xFF00565A,
    muted: 0xFF9AB5B0,
    accent: _accentChoices[accentIndex],
  );

  final full = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(full, palette);
  _paintSymbol(full, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _paintSymbol(foreground, palette);

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File(
    '${directory.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
}

void _paintBackground(img.Image image, _Palette palette) {
  img.fill(image, color: _rgbaFromHex(palette.background));
  img.fillCircle(
    image,
    x: 170,
    y: 150,
    radius: 470,
    color: _rgba(255, 255, 255, 18),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 880,
    y: 900,
    radius: 430,
    color: _rgba(0, 0, 0, 38),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 860,
    y: 170,
    radius: 150,
    color: _rgba(255, 255, 255, 10),
    antialias: true,
  );
}

void _paintSymbol(img.Image canvas, _Palette palette) {
  final card = _rgbaFromHex(palette.card);
  final ink = _rgbaFromHex(palette.ink);
  final muted = _rgbaFromHex(palette.muted);
  final accent = _rgbaFromHex(palette.accent);

  img.fillRect(
    canvas,
    x1: 220,
    y1: 196,
    x2: 796,
    y2: 798,
    radius: 110,
    color: ink,
  );
  img.fillRect(
    canvas,
    x1: 232,
    y1: 208,
    x2: 784,
    y2: 786,
    radius: 98,
    color: card,
  );

  _drawHabitRow(
    canvas,
    y: 344,
    done: true,
    barEnd: 686,
    ink: ink,
    muted: muted,
    card: card,
  );
  _drawHabitRow(
    canvas,
    y: 492,
    done: true,
    barEnd: 662,
    ink: ink,
    muted: muted,
    card: card,
  );
  _drawHabitRow(
    canvas,
    y: 640,
    done: false,
    barEnd: 596,
    ink: ink,
    muted: muted,
    card: card,
  );

  img.fillCircle(
    canvas,
    x: 728,
    y: 724,
    radius: 120,
    color: card,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 728,
    y: 724,
    radius: 104,
    color: accent,
    antialias: true,
  );

  _drawSegment(canvas, 682, 724, 714, 756, ink, 34);
  _drawSegment(canvas, 714, 756, 776, 690, ink, 34);
}

void _drawHabitRow(
  img.Image canvas, {
  required int y,
  required bool done,
  required int barEnd,
  required img.Color ink,
  required img.Color muted,
  required img.Color card,
}) {
  if (done) {
    img.fillCircle(
      canvas,
      x: 330,
      y: y,
      radius: 34,
      color: ink,
      antialias: true,
    );
    _drawSegment(canvas, 313, y, 326, y + 13, card, 11);
    _drawSegment(canvas, 326, y + 13, 350, y - 14, card, 11);
  } else {
    img.fillCircle(
      canvas,
      x: 330,
      y: y,
      radius: 34,
      color: muted,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: 330,
      y: y,
      radius: 21,
      color: card,
      antialias: true,
    );
  }

  final barColor = done ? ink : muted;
  const barThickness = 26;
  img.drawLine(
    canvas,
    x1: 412,
    y1: y,
    x2: barEnd,
    y2: y,
    color: barColor,
    thickness: barThickness,
    antialias: true,
  );
  final radius = barThickness ~/ 2;
  img.fillCircle(
    canvas,
    x: 412,
    y: y,
    radius: radius,
    color: barColor,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: barEnd,
    y: y,
    radius: radius,
    color: barColor,
    antialias: true,
  );
}

void _drawSegment(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  img.Color color,
  int thickness,
) {
  final radius = thickness / 2;
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, distance.ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    img.fillCircle(
      canvas,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius.round(),
      color: color,
      antialias: true,
    );
  }
}

img.Color _rgbaFromHex(int hex) {
  return _rgba((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF, 0xFF);
}

img.Color _rgba(int r, int g, int b, int a) {
  return img.ColorRgba8(r, g, b, a);
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
