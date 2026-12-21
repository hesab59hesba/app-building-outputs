import 'dart:io';

import 'package:image/image.dart' as img;

const List<int> _accents = <int>[
  0xFFF6B73C,
  0xFFF2795B,
  0xFF4FB3C9,
  0xFF8C7AE6,
];

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 77';
  final style = args.length > 1 ? args[1] : 'modern';
  final accent = _accents[_stableHash('$name|$style') % _accents.length];

  final opaque = _renderOpaque(accent);
  final foreground = _renderForeground(accent);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated assets/icon/app_icon.png and app_icon_foreground.png',
  );
}

int _stableHash(String value) {
  var hash = 0;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }
  return hash;
}

img.Image _renderOpaque(int accent) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);

  for (var y = 0; y < 1024; y++) {
    final color = _mixArgb(0xFF07312D, 0xFF0E6A5F, y / 1023.0);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: 1023,
      y2: y,
      color: _color(color),
    );
  }

  img.fillCircle(
    image,
    x: 848,
    y: 152,
    radius: 300,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 116,
    y: 932,
    radius: 260,
    color: img.ColorRgba8(255, 255, 255, 10),
    antialias: true,
  );

  _drawSymbol(image, accent, withShadow: true);
  return image;
}

img.Image _renderForeground(int accent) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(image, accent, withShadow: false);
  return image;
}

void _drawSymbol(
  img.Image image,
  int accent, {
  required bool withShadow,
}) {
  final card = _color(0xFFE9F8F0);
  final ink = _color(0xFF0B4F47);
  final done = _color(0xFF0E6A5F);
  final pending = _color(0xFF9ACFC3);
  final doneLine = _color(0xFFB4DBD0);
  final pendingLine = _color(0xFFD7ECE5);

  if (withShadow) {
    img.fillRect(
      image,
      x1: 292,
      y1: 272,
      x2: 732,
      y2: 792,
      radius: 72,
      color: img.ColorRgba8(0, 0, 0, 70),
    );
  }

  img.fillRect(
    image,
    x1: 272,
    y1: 252,
    x2: 752,
    y2: 772,
    radius: 72,
    color: card,
  );

  img.fillRect(
    image,
    x1: 420,
    y1: 214,
    x2: 604,
    y2: 296,
    radius: 40,
    color: _color(accent),
  );
  img.fillRect(
    image,
    x1: 474,
    y1: 238,
    x2: 550,
    y2: 254,
    radius: 8,
    color: ink,
  );

  const rows = <int>[420, 540, 660];
  for (var i = 0; i < rows.length; i++) {
    final y = rows[i];
    final completed = i < 2;
    if (completed) {
      img.fillCircle(
        image,
        x: 350,
        y: y,
        radius: 36,
        color: done,
        antialias: true,
      );
      _drawCheck(image, 350, y);
    } else {
      img.fillCircle(
        image,
        x: 350,
        y: y,
        radius: 36,
        color: pending,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 350,
        y: y,
        radius: 27,
        color: card,
        antialias: true,
      );
    }
    img.fillRect(
      image,
      x1: 412,
      y1: y - 14,
      x2: 684,
      y2: y + 14,
      radius: 14,
      color: completed ? doneLine : pendingLine,
    );
  }
}

void _drawCheck(img.Image image, int cx, int cy) {
  final white = _color(0xFFF4FFF9);
  img.drawLine(
    image,
    x1: cx - 17,
    y1: cy + 1,
    x2: cx - 4,
    y2: cy + 14,
    color: white,
    thickness: 14,
  );
  img.drawLine(
    image,
    x1: cx - 4,
    y1: cy + 14,
    x2: cx + 20,
    y2: cy - 16,
    color: white,
    thickness: 14,
  );
  img.fillCircle(
    image,
    x: cx - 17,
    y: cy + 1,
    radius: 7,
    color: white,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx - 4,
    y: cy + 14,
    radius: 7,
    color: white,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx + 20,
    y: cy - 16,
    radius: 7,
    color: white,
    antialias: true,
  );
}

img.Color _color(int argb) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    (argb >> 24) & 0xFF,
  );
}

int _mixArgb(int a, int b, double t) {
  int channel(int shift) {
    final start = (a >> shift) & 0xFF;
    final end = (b >> shift) & 0xFF;
    return (start + (end - start) * t).round() & 0xFF;
  }

  return (channel(24) << 24) |
      (channel(16) << 16) |
      (channel(8) << 8) |
      channel(0);
}
