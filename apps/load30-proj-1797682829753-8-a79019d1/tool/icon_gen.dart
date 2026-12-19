import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load Test 8';
  final style = args.length > 1 ? args[1] : 'modern';

  final output = Directory('assets/icon')..createSync(recursive: true);

  final icon = _render(name: name, style: style, size: 1024, background: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground =
      _render(name: name, style: style, size: 1024, background: false);
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

class _Palette {
  const _Palette({
    required this.background,
    required this.glow,
    required this.primary,
    required this.surface,
    required this.lineStrong,
    required this.lineSoft,
    required this.outline,
    required this.accent,
  });

  final int background;
  final int glow;
  final int primary;
  final int surface;
  final int lineStrong;
  final int lineSoft;
  final int outline;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: 0x0E3B32,
    glow: 0x1C5A4B,
    primary: 0x2F7D63,
    surface: 0xF2FBF5,
    lineStrong: 0x7FB79E,
    lineSoft: 0xB8D9C9,
    outline: 0x9CC9B3,
    accent: 0xF2C14E,
  ),
  _Palette(
    background: 0x0D3547,
    glow: 0x1A5268,
    primary: 0x2E7D93,
    surface: 0xF1FAFD,
    lineStrong: 0x86B9C8,
    lineSoft: 0xB9D8E2,
    outline: 0x9BC5D2,
    accent: 0xF0A868,
  ),
  _Palette(
    background: 0x1E3313,
    glow: 0x3E5320,
    primary: 0x5E8C3A,
    surface: 0xF7FBEF,
    lineStrong: 0x9DC27A,
    lineSoft: 0xC8DFAF,
    outline: 0xB2CF95,
    accent: 0xE8B84B,
  ),
];

img.Image _render({
  required String name,
  required String style,
  required int size,
  required bool background,
}) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  final palette = _palettes[_stableHash('$name|$style') % _palettes.length];
  final scale = size / 1024.0;

  if (background) {
    img.fill(image, color: _color(palette.background));
    img.fillCircle(
      image,
      x: (830 * scale).round(),
      y: (200 * scale).round(),
      radius: (360 * scale).round(),
      color: _color(palette.glow, 130),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: (160 * scale).round(),
      y: (900 * scale).round(),
      radius: (300 * scale).round(),
      color: _color(palette.glow, 80),
      antialias: true,
    );
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  final centerX = 512 * scale;
  final centerY = 512 * scale;

  final ringRadius = (background ? 404.0 : 300.0) * scale;
  final dotRadius = (background ? 13.0 : 11.0) * scale;
  for (var i = 0; i < 48; i++) {
    final angle = (i / 48) * math.pi * 2;
    final x = centerX + math.cos(angle) * ringRadius;
    final y = centerY + math.sin(angle) * ringRadius;
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: dotRadius.round(),
      color: _color(palette.primary, background ? 105 : 145),
      antialias: true,
    );
  }

  final cardWidth = (background ? 560.0 : 452.0) * scale;
  final cardHeight = (background ? 610.0 : 492.0) * scale;
  final cardLeft = centerX - cardWidth / 2;
  final cardTop = centerY - cardHeight / 2;
  final radius = (background ? 108.0 : 88.0) * scale;

  img.fillRect(
    image,
    x1: cardLeft.round(),
    y1: (cardTop + 22 * scale).round(),
    x2: (cardLeft + cardWidth).round(),
    y2: (cardTop + cardHeight + 22 * scale).round(),
    radius: radius.round(),
    color: _color(0x041C15, background ? 70 : 55),
  );

  img.fillRect(
    image,
    x1: cardLeft.round(),
    y1: cardTop.round(),
    x2: (cardLeft + cardWidth).round(),
    y2: (cardTop + cardHeight).round(),
    radius: radius.round(),
    color: _color(palette.surface),
  );

  final rowTop = cardTop + cardHeight * 0.17;
  final rowBottom = cardTop + cardHeight * 0.85;
  final rowGap = (rowBottom - rowTop) / 2;
  final boxSize = cardWidth * 0.19;
  final boxLeft = cardLeft + cardWidth * 0.13;
  final lineLeft = boxLeft + boxSize + cardWidth * 0.075;
  final lineRight = cardLeft + cardWidth * 0.86;

  for (var row = 0; row < 3; row++) {
    final rowCenter = rowTop + rowGap * row;
    final boxTop = rowCenter - boxSize / 2;
    final checked = row < 2;

    if (checked) {
      img.fillRect(
        image,
        x1: boxLeft.round(),
        y1: boxTop.round(),
        x2: (boxLeft + boxSize).round(),
        y2: (boxTop + boxSize).round(),
        radius: (boxSize * 0.3).round(),
        color: _color(palette.primary),
      );
      _drawCheck(
        image,
        cx: boxLeft + boxSize / 2,
        cy: rowCenter,
        size: boxSize,
        color: _color(palette.surface),
      );
    } else {
      img.fillRect(
        image,
        x1: boxLeft.round(),
        y1: boxTop.round(),
        x2: (boxLeft + boxSize).round(),
        y2: (boxTop + boxSize).round(),
        radius: (boxSize * 0.3).round(),
        color: _color(palette.outline),
      );
      final inset = boxSize * 0.13;
      img.fillRect(
        image,
        x1: (boxLeft + inset).round(),
        y1: (boxTop + inset).round(),
        x2: (boxLeft + boxSize - inset).round(),
        y2: (boxTop + boxSize - inset).round(),
        radius: (boxSize * 0.3 - inset).round(),
        color: _color(palette.surface),
      );
    }

    final widthFactor = row == 0 ? 1.0 : (row == 1 ? 0.8 : 0.62);
    final lineWidth = (lineRight - lineLeft) * widthFactor;
    final lineHeight = boxSize * 0.26;
    img.fillRect(
      image,
      x1: lineLeft.round(),
      y1: (rowCenter - lineHeight / 2).round(),
      x2: (lineLeft + lineWidth).round(),
      y2: (rowCenter + lineHeight / 2).round(),
      radius: (lineHeight / 2).round(),
      color: _color(checked ? palette.lineStrong : palette.lineSoft),
    );
  }

  img.fillCircle(
    image,
    x: (cardLeft + cardWidth * 0.88).round(),
    y: (cardTop + cardHeight * 0.09).round(),
    radius: (cardWidth * 0.035).round(),
    color: _color(palette.accent),
    antialias: true,
  );

  return image;
}

void _drawCheck(
  img.Image image, {
  required double cx,
  required double cy,
  required double size,
  required img.Color color,
}) {
  final thickness = math.max(4, (size * 0.15).round()).toInt();
  final ax = cx - size * 0.27;
  final ay = cy + size * 0.02;
  final bx = cx - size * 0.06;
  final by = cy + size * 0.23;
  final dx = cx + size * 0.29;
  final dy = cy - size * 0.24;

  img.drawLine(
    image,
    x1: ax.round(),
    y1: ay.round(),
    x2: bx.round(),
    y2: by.round(),
    color: color,
    thickness: thickness,
  );
  img.drawLine(
    image,
    x1: bx.round(),
    y1: by.round(),
    x2: dx.round(),
    y2: dy.round(),
    color: color,
    thickness: thickness,
  );

  final cap = math.max(2, (thickness / 2).round()).toInt();
  final points = <(double, double)>[(ax, ay), (bx, by), (dx, dy)];
  for (final point in points) {
    img.fillCircle(
      image,
      x: point.$1.round(),
      y: point.$2.round(),
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

img.Color _color(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}
