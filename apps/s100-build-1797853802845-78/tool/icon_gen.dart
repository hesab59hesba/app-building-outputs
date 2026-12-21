import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const int _center = _canvas ~/ 2;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 78';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(style);

  final icon = _buildIcon(palette, transparent: false);
  final foreground = _buildIcon(palette, transparent: true);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    '${directory.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for "$name" using the $style style.');
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.accent,
    required this.check,
  });

  final List<int> backgroundTop;
  final List<int> backgroundBottom;
  final List<int> accent;
  final List<int> check;
}

_Palette _paletteFor(String style) {
  final value = style.toLowerCase();
  if (value.contains('warm') || value.contains('sun')) {
    return const _Palette(
      backgroundTop: [58, 27, 43],
      backgroundBottom: [186, 86, 70],
      accent: [255, 206, 133],
      check: [190, 88, 42],
    );
  }
  if (value.contains('mono') || value.contains('minimal')) {
    return const _Palette(
      backgroundTop: [28, 28, 34],
      backgroundBottom: [76, 76, 92],
      accent: [226, 226, 238],
      check: [118, 118, 142],
    );
  }
  return const _Palette(
    backgroundTop: [26, 35, 96],
    backgroundBottom: [74, 92, 205],
    accent: [124, 242, 196],
    check: [47, 169, 104],
  );
}

img.Image _buildIcon(_Palette palette, {required bool transparent}) {
  final image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: transparent ? 4 : 3,
  );

  if (!transparent) {
    _paintGradient(image, palette.backgroundTop, palette.backgroundBottom);
    img.fillCircle(
      image,
      x: 160,
      y: 150,
      radius: 360,
      color: img.ColorRgba8(255, 255, 255, 16),
    );
    img.fillCircle(
      image,
      x: 890,
      y: 900,
      radius: 430,
      color: img.ColorRgba8(8, 13, 48, 55),
    );
    img.fillCircle(
      image,
      x: 840,
      y: 200,
      radius: 220,
      color: img.ColorRgba8(
        palette.accent[0],
        palette.accent[1],
        palette.accent[2],
        20,
      ),
    );
  }

  img.fillCircle(
    image,
    x: _center,
    y: _center + 18,
    radius: 292,
    color: img.ColorRgba8(0, 0, 0, transparent ? 45 : 35),
  );

  _ring(
    image,
    radius: 312,
    sweep: math.pi * 2,
    thickness: 14,
    color: img.ColorRgba8(255, 255, 255, transparent ? 58 : 46),
  );

  _ring(
    image,
    radius: 312,
    start: -math.pi / 2,
    sweep: math.pi * 2 * 0.78,
    thickness: 16,
    color: img.ColorRgba8(
      palette.accent[0],
      palette.accent[1],
      palette.accent[2],
      255,
    ),
  );

  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 290,
    color: img.ColorRgb8(248, 247, 255),
  );

  _ring(
    image,
    radius: 290,
    sweep: math.pi * 2,
    thickness: 3,
    color: img.ColorRgba8(43, 53, 107, 22),
  );

  const rows = <int>[420, 512, 604];
  for (var index = 0; index < rows.length; index++) {
    final rowY = rows[index];
    final isComplete = index < 2;

    if (isComplete) {
      img.fillCircle(
        image,
        x: 390,
        y: rowY,
        radius: 34,
        color: img.ColorRgb8(
          palette.check[0],
          palette.check[1],
          palette.check[2],
        ),
      );
      _checkMark(image, 390, rowY);
    } else {
      _ring(
        image,
        cx: 390,
        cy: rowY,
        radius: 32,
        sweep: math.pi * 2,
        thickness: 5,
        color: img.ColorRgb8(206, 211, 238),
      );
    }

    final endX = switch (index) {
      0 => 664,
      1 => 638,
      _ => 612,
    };
    img.fillRect(
      image,
      x1: 452,
      y1: rowY - 11,
      x2: endX,
      y2: rowY + 11,
      radius: 11,
      color: isComplete
          ? img.ColorRgb8(43, 53, 107)
          : img.ColorRgb8(206, 211, 238),
    );
  }

  return image;
}

void _paintGradient(img.Image image, List<int> top, List<int> bottom) {
  final height = image.height - 1;
  for (var y = 0; y < image.height; y++) {
    final t = y / height;
    final color = img.ColorRgb8(
      (top[0] + (bottom[0] - top[0]) * t).round(),
      (top[1] + (bottom[1] - top[1]) * t).round(),
      (top[2] + (bottom[2] - top[2]) * t).round(),
    );
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: color,
    );
  }
}

void _ring(
  img.Image image, {
  int cx = _center,
  int cy = _center,
  required int radius,
  double start = 0,
  required double sweep,
  required int thickness,
  required img.Color color,
}) {
  final dotRadius = (thickness / 2).round().clamp(1, 64).toInt();
  final steps = math.max(8, (sweep / (math.pi * 2) * 240).round());
  for (var i = 0; i <= steps; i++) {
    final angle = start + sweep * i / steps;
    final x = (cx + radius * math.cos(angle)).round();
    final y = (cy + radius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: dotRadius,
      color: color,
    );
  }
}

void _checkMark(img.Image image, int cx, int cy) {
  final white = img.ColorRgb8(255, 255, 255);
  img.drawLine(
    image,
    x1: cx - 14,
    y1: cy - 1,
    x2: cx - 2,
    y2: cy + 12,
    color: white,
    thickness: 9,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: cx - 2,
    y1: cy + 12,
    x2: cx + 16,
    y2: cy - 13,
    color: white,
    thickness: 9,
    antialias: true,
  );
}
