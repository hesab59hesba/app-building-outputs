import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _scale = 3;

void main(List<String> args) {
  final style = args.length > 1 ? args[1].toLowerCase() : 'minimal';
  final warm = style.contains('warm');

  final palette = _Palette.forStyle(warm);

  final full = _render(
    transparent: false,
    background: palette.background,
    paper: palette.paper,
    accent: palette.accent,
  );
  final foreground = _render(
    transparent: true,
    background: palette.background,
    paper: palette.paper,
    accent: palette.accent,
  );

  final output = Directory('assets/icon')..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File(
    '${output.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons in ${output.path}');
}

class _Palette {
  const _Palette({
    required this.background,
    required this.paper,
    required this.accent,
  });

  final img.Color background;
  final img.Color paper;
  final img.Color accent;

  factory _Palette.forStyle(bool warm) {
    if (warm) {
      return _Palette(
        background: img.ColorRgba8(0x1C, 0x1A, 0x17, 0xFF),
        paper: img.ColorRgba8(0xEC, 0xED, 0xE9, 0xFF),
        accent: img.ColorRgba8(0xC9, 0xA6, 0x7A, 0xFF),
      );
    }
    return _Palette(
      background: img.ColorRgba8(0x17, 0x1B, 0x19, 0xFF),
      paper: img.ColorRgba8(0xEC, 0xED, 0xE9, 0xFF),
      accent: img.ColorRgba8(0x8F, 0xBF, 0xAE, 0xFF),
    );
  }
}

img.Image _render({
  required bool transparent,
  required img.Color background,
  required img.Color paper,
  required img.Color accent,
}) {
  final side = _size * _scale;
  final canvas = img.Image(width: side, height: side, numChannels: 4);
  img.fill(
    canvas,
    color: transparent ? img.ColorRgba8(0, 0, 0, 0) : background,
  );
  _drawSymbol(canvas, side, paper, accent);
  return _downsample(canvas, _size, _scale);
}

void _drawSymbol(
  img.Image canvas,
  int size,
  img.Color paper,
  img.Color accent,
) {
  final cx = size * 0.5;
  final cy = size * 0.405;
  final radius = size * 0.205;
  final stroke = math.max(1, (size * 0.015).round());

  _ring(
    canvas,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: stroke,
    color: paper,
  );

  final centerR = radius * 0.36;
  img.fillPolygon(
    canvas,
    vertices: _polygon(cx, cy, centerR, 5, -math.pi / 2),
    color: accent,
  );

  for (var i = 0; i < 5; i++) {
    final angle = -math.pi / 2 + i * 2 * math.pi / 5;
    _roundedLine(
      canvas,
      x1: (cx + math.cos(angle) * centerR).round(),
      y1: (cy + math.sin(angle) * centerR).round(),
      x2: (cx + math.cos(angle) * radius).round(),
      y2: (cy + math.sin(angle) * radius).round(),
      thickness: stroke,
      color: paper,
    );
  }

  for (var i = 0; i < 5; i++) {
    final angle = -math.pi / 2 + math.pi / 5 + i * 2 * math.pi / 5;
    final px = cx + math.cos(angle) * radius * 0.72;
    final py = cy + math.sin(angle) * radius * 0.72;
    img.fillPolygon(
      canvas,
      vertices: _polygon(px, py, radius * 0.17, 5, angle + math.pi / 2),
      color: paper,
    );
  }

  final lineThickness = (size * 0.021).round();
  final firstLineY = (size * 0.700).round();
  _roundedLine(
    canvas,
    x1: (size * 0.300).round(),
    y1: firstLineY,
    x2: (size * 0.700).round(),
    y2: firstLineY,
    thickness: lineThickness,
    color: paper,
  );
  final secondLineY = (size * 0.770).round();
  _roundedLine(
    canvas,
    x1: (size * 0.300).round(),
    y1: secondLineY,
    x2: (size * 0.570).round(),
    y2: secondLineY,
    thickness: lineThickness,
    color: paper,
  );
}

List<img.Point> _polygon(
  double cx,
  double cy,
  double radius,
  int sides,
  double startAngle,
) {
  return List<img.Point>.generate(sides, (i) {
    final angle = startAngle + i * 2 * math.pi / sides;
    return img.Point(
      cx + math.cos(angle) * radius,
      cy + math.sin(angle) * radius,
    );
  });
}

void _ring(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double radius,
  required int thickness,
  required img.Color color,
}) {
  final inner = (radius - thickness / 2).round();
  final outer = (radius + thickness / 2).round();
  for (var r = inner; r <= outer; r++) {
    img.drawCircle(
      canvas,
      x: cx.round(),
      y: cy.round(),
      radius: r,
      color: color,
    );
  }
}

void _roundedLine(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
  );
  final cap = math.max(1, thickness ~/ 2);
  img.fillCircle(canvas, x: x1, y: y1, radius: cap, color: color);
  img.fillCircle(canvas, x: x2, y: y2, radius: cap, color: color);
}

img.Image _downsample(img.Image source, int size, int factor) {
  final srcWidth = source.width;
  final src = source.getBytes(order: img.ChannelOrder.rgba);
  final out = Uint8List(size * size * 4);
  final samples = factor * factor;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      var aSum = 0.0;
      var rSum = 0.0;
      var gSum = 0.0;
      var bSum = 0.0;
      for (var dy = 0; dy < factor; dy++) {
        final rowStart = ((y * factor + dy) * srcWidth + x * factor) * 4;
        for (var dx = 0; dx < factor; dx++) {
          final i = rowStart + dx * 4;
          final a = src[i + 3] / 255.0;
          rSum += src[i] * a;
          gSum += src[i + 1] * a;
          bSum += src[i + 2] * a;
          aSum += a;
        }
      }
      final oi = (y * size + x) * 4;
      final alpha = aSum / samples;
      if (aSum > 0) {
        out[oi] = (rSum / aSum).round();
        out[oi + 1] = (gSum / aSum).round();
        out[oi + 2] = (bSum / aSum).round();
        out[oi + 3] = (alpha * 255).round();
      }
    }
  }

  return img.Image.fromBytes(
    width: size,
    height: size,
    bytes: out.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
}
