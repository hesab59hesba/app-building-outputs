import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 11-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor('$name|$style');

  final img.Image icon = _render(palette, transparent: false);
  final img.Image foreground = _render(palette, transparent: true);

  final Directory dir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Wrote launcher icons for "$name" ($style).');
}

class _C {
  const _C(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.card,
    required this.line,
    required this.badge,
    required this.check,
  });

  final _C bgTop;
  final _C bgBottom;
  final _C glow;
  final _C card;
  final _C line;
  final _C badge;
  final _C check;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: _C(62, 107, 87),
    bgBottom: _C(28, 58, 47),
    glow: _C(126, 183, 156),
    card: _C(247, 244, 236),
    line: _C(43, 62, 54),
    badge: _C(198, 232, 165),
    check: _C(26, 52, 41),
  ),
  _Palette(
    bgTop: _C(74, 90, 138),
    bgBottom: _C(34, 43, 78),
    glow: _C(150, 164, 214),
    card: _C(245, 243, 250),
    line: _C(46, 54, 86),
    badge: _C(204, 214, 255),
    check: _C(30, 40, 80),
  ),
  _Palette(
    bgTop: _C(128, 84, 62),
    bgBottom: _C(68, 40, 30),
    glow: _C(201, 150, 118),
    card: _C(251, 243, 234),
    line: _C(73, 47, 36),
    badge: _C(247, 206, 172),
    check: _C(68, 40, 30),
  ),
];

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

_Palette _paletteFor(String seed) {
  return _palettes[_stableHash(seed) % _palettes.length];
}

img.Image _render(_Palette palette, {required bool transparent}) {
  final img.Image image = img.Image(width: _size, height: _size, numChannels: 4);

  if (!transparent) {
    for (var y = 0; y < _size; y++) {
      final double t = y / (_size - 1);
      final _C base = _mix(palette.bgTop, palette.bgBottom, t);
      for (var x = 0; x < _size; x++) {
        final double dx = (x - 760) / _size;
        final double dy = (y - 210) / _size;
        final double distance = math.sqrt(dx * dx + dy * dy);
        final double glow = math.max(0.0, 1.0 - distance * 1.6);
        final _C color = _mix(base, palette.glow, glow * 0.28);
        image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
      }
    }

    _drawCircle(image, 512, 512, 470, palette.glow, 0.10);
    _drawCircle(image, 512, 512, 430, palette.glow, 0.06);
    _drawCircle(image, 206, 806, 22, palette.glow, 0.55);
    _drawCircle(image, 828, 250, 14, palette.badge, 0.80);
    _drawCircle(image, 250, 236, 8, palette.glow, 0.50);

    _drawRoundedRect(
      image,
      486,
      498,
      218,
      232,
      64,
      const _C(0, 0, 0),
      0.18,
    );
    _drawCircle(image, 686, 708, 138, const _C(0, 0, 0), 0.20);
  }

  _drawRoundedRect(image, 478, 484, 218, 232, 64, palette.card, 1.0);

  _drawLine(image, 338, 406, 602, 406, 26, palette.line);
  _drawLine(image, 338, 496, 602, 496, 26, palette.line);
  _drawLine(image, 338, 586, 520, 586, 26, palette.line);

  _drawCircle(image, 678, 696, 134, palette.badge, 1.0);

  _drawLine(image, 618, 696, 664, 742, 30, palette.check);
  _drawLine(image, 664, 742, 746, 650, 30, palette.check);

  return image;
}

_C _mix(_C a, _C b, double t) {
  return _C(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

void _blend(img.Image image, int x, int y, _C color, double coverage) {
  if (coverage <= 0 ||
      x < 0 ||
      y < 0 ||
      x >= image.width ||
      y >= image.height) {
    return;
  }

  final double a = coverage.clamp(0.0, 1.0).toDouble();
  final img.Pixel pixel = image.getPixel(x, y);
  final double dr = pixel.r.toDouble();
  final double dg = pixel.g.toDouble();
  final double db = pixel.b.toDouble();
  final double da = pixel.a.toDouble() / 255.0;

  final double outA = a + da * (1.0 - a);
  if (outA <= 0) {
    return;
  }

  final double outR = (color.r * a + dr * da * (1.0 - a)) / outA;
  final double outG = (color.g * a + dg * da * (1.0 - a)) / outA;
  final double outB = (color.b * a + db * da * (1.0 - a)) / outA;

  image.setPixelRgba(
    x,
    y,
    outR.round(),
    outG.round(),
    outB.round(),
    (outA * 255).round(),
  );
}

void _drawRoundedRect(
  img.Image image,
  double cx,
  double cy,
  double halfWidth,
  double halfHeight,
  double radius,
  _C color,
  double alpha,
) {
  final int x0 = (cx - halfWidth - 2).floor();
  final int x1 = (cx + halfWidth + 2).ceil();
  final int y0 = (cy - halfHeight - 2).floor();
  final int y1 = (cy + halfHeight + 2).ceil();

  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final double px = (x + 0.5 - cx).abs() - (halfWidth - radius);
      final double py = (y + 0.5 - cy).abs() - (halfHeight - radius);
      final double ax = math.max(px, 0.0);
      final double ay = math.max(py, 0.0);
      final double distance =
          math.sqrt(ax * ax + ay * ay) + math.min(math.max(px, py), 0.0) - radius;
      final double coverage = (0.5 - distance).clamp(0.0, 1.0).toDouble();
      _blend(image, x, y, color, coverage * alpha);
    }
  }
}

void _drawCircle(
  img.Image image,
  double cx,
  double cy,
  double radius,
  _C color,
  double alpha,
) {
  final int x0 = (cx - radius - 2).floor();
  final int x1 = (cx + radius + 2).ceil();
  final int y0 = (cy - radius - 2).floor();
  final int y1 = (cy + radius + 2).ceil();

  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double distance = math.sqrt(dx * dx + dy * dy) - radius;
      final double coverage = (0.5 - distance).clamp(0.0, 1.0).toDouble();
      _blend(image, x, y, color, coverage * alpha);
    }
  }
}

void _drawLine(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double width,
  _C color,
) {
  final double half = width / 2;
  final int minX = (math.min(x1, x2) - half - 2).floor();
  final int maxX = (math.max(x1, x2) + half + 2).ceil();
  final int minY = (math.min(y1, y2) - half - 2).floor();
  final int maxY = (math.max(y1, y2) + half + 2).ceil();

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final double distance =
          _distanceToSegment(x + 0.5, y + 0.5, x1, y1, x2, y2) - half;
      final double coverage = (0.5 - distance).clamp(0.0, 1.0).toDouble();
      _blend(image, x, y, color, coverage);
    }
  }
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double abx = bx - ax;
  final double aby = by - ay;
  final double apx = px - ax;
  final double apy = py - ay;
  final double lengthSquared = abx * abx + aby * aby;
  final double t = lengthSquared == 0
      ? 0.0
      : ((apx * abx + apy * aby) / lengthSquared).clamp(0.0, 1.0).toDouble();
  final double dx = px - (ax + abx * t);
  final double dy = py - (ay + aby * t);
  return math.sqrt(dx * dx + dy * dy);
}
