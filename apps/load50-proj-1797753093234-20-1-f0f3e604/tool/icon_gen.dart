import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 20-1';
  final style = args.length > 1 ? args[1] : 'modern';

  final outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);

  final accent = _accentFor(name, style);

  final opaque = _render(accent: accent, withBackground: true);
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));

  final foreground = _render(accent: accent, withBackground: false);
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

const int _size = 1024;

final img.Color _forest = img.ColorRgba8(0x17, 0x3F, 0x33, 0xFF);
final img.Color _forestLight = img.ColorRgba8(0x21, 0x55, 0x44, 0xFF);
final img.Color _shadow = img.ColorRgba8(0x0B, 0x24, 0x1C, 0x66);
final img.Color _card = img.ColorRgba8(0xF6, 0xF2, 0xE7, 0xFF);
final img.Color _green = img.ColorRgba8(0x2E, 0x9E, 0x6B, 0xFF);
final img.Color _lineDone = img.ColorRgba8(0x9D, 0xB7, 0xAA, 0xFF);
final img.Color _linePending = img.ColorRgba8(0xD4, 0xDE, 0xD7, 0xFF);
final img.Color _white = img.ColorRgba8(0xFF, 0xFF, 0xFF, 0xFF);

final List<img.Color> _accents = [
  img.ColorRgba8(0xE0, 0x8A, 0x2E, 0xFF),
  img.ColorRgba8(0x7C, 0x5C, 0xFF, 0xFF),
  img.ColorRgba8(0x2D, 0x7F, 0xF9, 0xFF),
];

int _stableHash(String value) {
  var hash = 7;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }
  return hash;
}

img.Color _accentFor(String name, String style) {
  final hash = _stableHash('$name|$style');
  return _accents[hash % _accents.length];
}

img.Image _render({required img.Color accent, required bool withBackground}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  if (withBackground) {
    img.fill(image, color: _forest);
    img.fillCircle(
      image,
      x: 812,
      y: 196,
      radius: 286,
      color: _forestLight,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 164,
      y: 884,
      radius: 192,
      color: _forestLight,
      antialias: true,
    );
  }

  _drawChecklist(image, accent: accent, withShadow: withBackground);
  return image;
}

void _drawChecklist(
  img.Image image, {
  required img.Color accent,
  required bool withShadow,
}) {
  if (withShadow) {
    img.fillRect(
      image,
      x1: 318,
      y1: 288,
      x2: 738,
      y2: 790,
      radius: 78,
      color: _shadow,
    );
  }

  img.fillRect(
    image,
    x1: 302,
    y1: 262,
    x2: 722,
    y2: 762,
    radius: 74,
    color: _card,
  );

  _capsule(image, 442, 250, 582, 250, 26, _green);
  img.fillRect(
    image,
    x1: 486,
    y1: 262,
    x2: 538,
    y2: 282,
    radius: 10,
    color: _card,
  );

  _drawDoneRow(image, centerY: 372, accent: accent);
  _drawDoneRow(image, centerY: 512, accent: accent);
  _drawPendingRow(image, centerY: 652, accent: accent);
}

void _drawDoneRow(
  img.Image image, {
  required int centerY,
  required img.Color accent,
}) {
  img.fillCircle(
    image,
    x: 392,
    y: centerY,
    radius: 34,
    color: _green,
    antialias: true,
  );
  _capsule(image, 372, centerY, 387, centerY + 16, 9, _white);
  _capsule(image, 387, centerY + 16, 414, centerY - 18, 9, _white);
  _capsule(image, 454, centerY, 650, centerY, 14, _lineDone);
  img.fillCircle(
    image,
    x: 682,
    y: centerY,
    radius: 8,
    color: accent,
    antialias: true,
  );
}

void _drawPendingRow(
  img.Image image, {
  required int centerY,
  required img.Color accent,
}) {
  img.fillCircle(
    image,
    x: 392,
    y: centerY,
    radius: 34,
    color: accent,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 392,
    y: centerY,
    radius: 22,
    color: _card,
    antialias: true,
  );
  _capsule(image, 454, centerY, 610, centerY, 14, _linePending);
}

void _capsule(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: radius * 2,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}
