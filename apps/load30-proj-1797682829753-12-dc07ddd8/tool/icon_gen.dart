import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = 512;
const double _ringRadius = 260;

class _Palette {
  const _Palette({
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.arc,
    required this.accent,
  });

  final _Rgb backgroundStart;
  final _Rgb backgroundEnd;
  final _Rgb arc;
  final _Rgb accent;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    backgroundStart: _Rgb(11, 141, 110),
    backgroundEnd: _Rgb(0, 74, 57),
    arc: _Rgb(246, 255, 250),
    accent: _Rgb(255, 198, 110),
  ),
  _Palette(
    backgroundStart: _Rgb(35, 94, 150),
    backgroundEnd: _Rgb(13, 45, 82),
    arc: _Rgb(242, 250, 255),
    accent: _Rgb(255, 205, 124),
  ),
  _Palette(
    backgroundStart: _Rgb(72, 124, 74),
    backgroundEnd: _Rgb(24, 68, 42),
    arc: _Rgb(250, 255, 243),
    accent: _Rgb(255, 214, 120),
  ),
  _Palette(
    backgroundStart: _Rgb(120, 82, 152),
    backgroundEnd: _Rgb(59, 34, 88),
    arc: _Rgb(253, 249, 255),
    accent: _Rgb(255, 190, 150),
  ),
  _Palette(
    backgroundStart: _Rgb(14, 116, 144),
    backgroundEnd: _Rgb(3, 58, 80),
    arc: _Rgb(244, 253, 255),
    accent: _Rgb(255, 212, 118),
  ),
];

int _stableHash(String value) {
  var hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

_Palette _pickPalette(String style) {
  final String normalized = style.toLowerCase();
  if (normalized.contains('modern') ||
      normalized.contains('material') ||
      normalized.contains('expressive') ||
      normalized.contains('teal') ||
      normalized.contains('minimal')) {
    return _palettes[0];
  }
  if (normalized.contains('warm') || normalized.contains('amber')) {
    return _palettes[1];
  }
  if (normalized.contains('nature') ||
      normalized.contains('forest') ||
      normalized.contains('organic')) {
    return _palettes[2];
  }
  if (normalized.contains('dark') || normalized.contains('night')) {
    return _palettes[3];
  }
  if (normalized.contains('ocean') || normalized.contains('clean')) {
    return _palettes[4];
  }
  return _palettes[_stableHash(style) % _palettes.length];
}

double _clamp01(double value) => value < 0 ? 0 : (value > 1 ? 1 : value);

double _coverage(double signedDistance) => _clamp01(0.5 - signedDistance);

double _lerp(double a, double b, double t) => a + (b - a) * t;

void _blendPixel(
  img.Image image,
  int x,
  int y,
  _Rgb color,
  double coverage, {
  int alpha = 255,
}) {
  if (coverage <= 0) {
    return;
  }
  final int a = (alpha * _clamp01(coverage)).round().clamp(0, 255);
  if (a == 0) {
    return;
  }
  img.drawPixel(
    image,
    x,
    y,
    img.ColorRgba8(color.r, color.g, color.b, 255),
    alpha: a / 255,
  );
}

void _fillBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final double t = _clamp01(
          (x / (image.width - 1) * 0.45) + (y / (image.height - 1) * 0.55));
      image.setPixelRgba(
        x,
        y,
        _lerp(palette.backgroundStart.r.toDouble(),
                palette.backgroundEnd.r.toDouble(), t)
            .round(),
        _lerp(palette.backgroundStart.g.toDouble(),
                palette.backgroundEnd.g.toDouble(), t)
            .round(),
        _lerp(palette.backgroundStart.b.toDouble(),
                palette.backgroundEnd.b.toDouble(), t)
            .round(),
        255,
      );
    }
  }

  _blendCircle(image, 836, 136, 328, const _Rgb(255, 255, 255), 18);
  _blendCircle(image, 128, 904, 330, const _Rgb(0, 32, 26), 74);
  _blendCircle(image, 512, 512, 410, const _Rgb(255, 255, 255), 10);
}

void _blendCircle(
  img.Image image,
  double cx,
  double cy,
  double radius,
  _Rgb color,
  int alpha,
) {
  final int x0 = math.max(0, (cx - radius - 2).floor());
  final int x1 = math.min(image.width - 1, (cx + radius + 2).ceil());
  final int y0 = math.max(0, (cy - radius - 2).floor());
  final int y1 = math.min(image.height - 1, (cy + radius + 2).ceil());
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double d = math.sqrt(dx * dx + dy * dy) - radius;
      _blendPixel(image, x, y, color, _coverage(d), alpha: alpha);
    }
  }
}

void _drawCapsule(
  img.Image image,
  double ax,
  double ay,
  double bx,
  double by,
  double width,
  _Rgb color, {
  int alpha = 255,
}) {
  final double half = width / 2;
  final int x0 = math.max(0, (math.min(ax, bx) - half - 2).floor());
  final int x1 =
      math.min(image.width - 1, (math.max(ax, bx) + half + 2).ceil());
  final int y0 = math.max(0, (math.min(ay, by) - half - 2).floor());
  final int y1 =
      math.min(image.height - 1, (math.max(ay, by) + half + 2).ceil());
  final double bax = bx - ax;
  final double bay = by - ay;
  final double lengthSquared = bax * bax + bay * bay;
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final double px = x + 0.5 - ax;
      final double py = y + 0.5 - ay;
      final double t = lengthSquared == 0
          ? 0
          : _clamp01((px * bax + py * bay) / lengthSquared);
      final double dx = px - bax * t;
      final double dy = py - bay * t;
      final double d = math.sqrt(dx * dx + dy * dy) - half;
      _blendPixel(image, x, y, color, _coverage(d), alpha: alpha);
    }
  }
}

void _drawRing(
  img.Image image,
  double cx,
  double cy,
  double radius,
  double width,
  _Rgb color,
  int alpha,
) {
  final double half = width / 2;
  final int x0 = math.max(0, (cx - radius - half - 2).floor());
  final int x1 = math.min(image.width - 1, (cx + radius + half + 2).ceil());
  final int y0 = math.max(0, (cy - radius - half - 2).floor());
  final int y1 = math.min(image.height - 1, (cy + radius + half + 2).ceil());
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double d = (math.sqrt(dx * dx + dy * dy) - radius).abs() - half;
      _blendPixel(image, x, y, color, _coverage(d), alpha: alpha);
    }
  }
}

void _drawArc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  double width,
  double startRadians,
  double sweepRadians,
  _Rgb color, {
  int alpha = 255,
}) {
  final double half = width / 2;
  final int x0 = math.max(0, (cx - radius - half - 2).floor());
  final int x1 = math.min(image.width - 1, (cx + radius + half + 2).ceil());
  final int y0 = math.max(0, (cy - radius - half - 2).floor());
  final int y1 = math.min(image.height - 1, (cy + radius + half + 2).ceil());
  final double endRadians = startRadians + sweepRadians;
  final double sx = cx + math.cos(startRadians) * radius;
  final double sy = cy + math.sin(startRadians) * radius;
  final double ex = cx + math.cos(endRadians) * radius;
  final double ey = cy + math.sin(endRadians) * radius;
  const double twoPi = math.pi * 2;
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double r = math.sqrt(dx * dx + dy * dy);
      final double angle = math.atan2(dy, dx);
      final double relative = (angle - startRadians) % twoPi;
      double signedDistance;
      if (relative <= sweepRadians) {
        signedDistance = (r - radius).abs() - half;
      } else {
        final double dsx = x + 0.5 - sx;
        final double dsy = y + 0.5 - sy;
        final double dex = x + 0.5 - ex;
        final double dey = y + 0.5 - ey;
        final double startDistance = math.sqrt(dsx * dsx + dsy * dsy) - half;
        final double endDistance = math.sqrt(dex * dex + dey * dey) - half;
        signedDistance = math.min(startDistance, endDistance);
      }
      _blendPixel(image, x, y, color, _coverage(signedDistance), alpha: alpha);
    }
  }
}

void _drawSymbol(img.Image image, _Palette palette, double sunAngleRadians) {
  _drawRing(
    image,
    _center,
    _center,
    _ringRadius,
    42,
    const _Rgb(255, 255, 255),
    48,
  );
  _drawArc(
    image,
    _center,
    _center,
    _ringRadius,
    56,
    -8 * math.pi / 180,
    292 * math.pi / 180,
    palette.arc,
  );

  final double sunX = _center + math.cos(sunAngleRadians) * _ringRadius;
  final double sunY = _center + math.sin(sunAngleRadians) * _ringRadius;
  _blendCircle(image, sunX, sunY, 36, palette.accent, 255);
  _blendCircle(
    image,
    sunX - 10,
    sunY - 11,
    9,
    const _Rgb(255, 247, 230),
    130,
  );

  _drawCapsule(image, 374, 512, 470, 606, 86, palette.accent);
  _drawCapsule(image, 470, 606, 650, 404, 86, palette.accent);
}

img.Image _buildForeground(_Palette palette, double sunAngleRadians) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(image, palette, sunAngleRadians);
  return image;
}

img.Image _buildIcon(_Palette palette, double sunAngleRadians) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);
  _fillBackground(image, palette);
  _drawSymbol(image, palette, sunAngleRadians);
  return image;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
        'Usage: dart run tool/icon_gen.dart <display name> <design style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1];
  final _Palette palette = _pickPalette(style);
  final int seed = _stableHash('$name|$style');
  final double sunAngleDegrees = -42 + ((seed % 5) - 2) * 2.4;
  final double sunAngleRadians = sunAngleDegrees * math.pi / 180;

  final Directory outputDirectory = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image icon = _buildIcon(palette, sunAngleRadians);
  final img.Image foreground = _buildForeground(palette, sunAngleRadians);

  File('${outputDirectory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${outputDirectory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated ${outputDirectory.path}/app_icon.png and app_icon_foreground.png for "$name" ($style).',
  );
}
