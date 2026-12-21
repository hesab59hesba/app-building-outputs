import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _twoPi = math.pi * 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 10';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final Directory outputDirectory = Directory('assets/icon');
  outputDirectory.createSync(recursive: true);

  final _Canvas foreground = _Canvas(_size, _size);
  _drawBadge(foreground, palette);
  _drawSymbol(foreground, palette);
  _writePng(
    File('${outputDirectory.path}/app_icon_foreground.png'),
    foreground.toImage(),
  );

  final _Canvas icon = _Canvas(_size, _size);
  _drawBackground(icon, palette);
  _drawSymbol(icon, palette);
  _writePng(
    File('${outputDirectory.path}/app_icon.png'),
    icon.toImage(),
  );

  stdout.writeln('Generated $name launcher icons ($style).');
}

_Palette _paletteFor(String name, String style) {
  final String key = '${name.toLowerCase()}|${style.toLowerCase()}';
  if (key.contains('soft') || key.contains('pastel')) {
    return _Palette.soft;
  }
  if (key.contains('bold') || key.contains('vibrant')) {
    return _Palette.bold;
  }
  return _Palette.teal;
}

void _writePng(File file, img.Image image) {
  file.writeAsBytesSync(img.encodePng(image));
}

void _drawBackground(_Canvas canvas, _Palette palette) {
  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      final double nx = (x + 0.5) / _size;
      final double ny = (y + 0.5) / _size;
      final double t = _clamp01(nx * 0.62 + ny * 0.38);
      canvas.setPixel(x, y, _mix(palette.bgStart, palette.bgEnd, t));
    }
  }

  _fillCircle(canvas, 840, 170, 330, palette.ring.withAlpha(0.07));
  _fillCircle(canvas, 150, 880, 360, palette.accent.withAlpha(0.06));
  _fillCircle(canvas, 512, 512, 420, palette.cream.withAlpha(0.025));
}

void _drawBadge(_Canvas canvas, _Palette palette) {
  const double cx = _size / 2;
  const double cy = _size / 2;
  const double radius = 306;

  final int minX = (cx - radius - 1).floor();
  final int maxX = (cx + radius + 1).ceil();
  final int minY = (cy - radius - 1).floor();
  final int maxY = (cy + radius + 1).ceil();

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double coverage = _clamp01(radius - distance + 0.5);
      if (coverage <= 0) {
        continue;
      }
      final double t = _clamp01(distance / radius);
      final _Ink color = _mix(palette.bgStart, palette.bgEnd, t);
      canvas.blend(x, y, color.withAlpha(coverage));
    }
  }
}

void _drawSymbol(_Canvas canvas, _Palette palette) {
  const double cx = _size / 2;
  const double cy = _size / 2;
  const double radius = 250;
  const double thickness = 46;

  _ring(
    canvas,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: thickness,
    ink: palette.cream.withAlpha(0.16),
  );

  const double startAngle = -math.pi / 2;
  const double sweep = math.pi * 1.5;
  _arc(
    canvas,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: thickness,
    startAngle: startAngle,
    sweep: sweep,
    ink: palette.ring,
  );

  final double endAngle = startAngle + sweep;
  final double endX = cx + math.cos(endAngle) * radius;
  final double endY = cy + math.sin(endAngle) * radius;
  _fillCircle(canvas, endX, endY, 32, palette.cream.withAlpha(0.95));
  _fillCircle(canvas, endX, endY, 23, palette.accent);

  _line(canvas, 425, 522, 494, 590, 46, palette.cream);
  _line(canvas, 494, 590, 607, 448, 46, palette.cream);
}

void _fillCircle(
  _Canvas canvas,
  double cx,
  double cy,
  double radius,
  _Ink ink,
) {
  final int minX = (cx - radius - 1).floor();
  final int maxX = (cx + radius + 1).ceil();
  final int minY = (cy - radius - 1).floor();
  final int maxY = (cy + radius + 1).ceil();

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double coverage = _clamp01(radius - distance + 0.5);
      if (coverage > 0) {
        canvas.blend(x, y, ink.withAlpha(ink.a * coverage));
      }
    }
  }
}

void _ring(
  _Canvas canvas, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required _Ink ink,
}) {
  final double outer = radius + thickness / 2;
  final int minX = (cx - outer - 1).floor();
  final int maxX = (cx + outer + 1).ceil();
  final int minY = (cy - outer - 1).floor();
  final int maxY = (cy + outer + 1).ceil();

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double coverage = _clamp01(
        thickness / 2 - (distance - radius).abs() + 0.5,
      );
      if (coverage > 0) {
        canvas.blend(x, y, ink.withAlpha(ink.a * coverage));
      }
    }
  }
}

void _arc(
  _Canvas canvas, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required double startAngle,
  required double sweep,
  required _Ink ink,
}) {
  final double outer = radius + thickness / 2;
  final int minX = (cx - outer - 1).floor();
  final int maxX = (cx + outer + 1).ceil();
  final int minY = (cy - outer - 1).floor();
  final int maxY = (cy + outer + 1).ceil();
  final double start = _normalizeAngle(startAngle);

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double band = _clamp01(
        thickness / 2 - (distance - radius).abs() + 0.5,
      );
      if (band <= 0) {
        continue;
      }

      double delta = _normalizeAngle(math.atan2(dy, dx)) - start;
      if (delta < 0) {
        delta += _twoPi;
      }
      if (delta > sweep) {
        continue;
      }

      final double cap = _clamp01(
        math.min(delta, sweep - delta) * radius + 0.5,
      );
      canvas.blend(x, y, ink.withAlpha(ink.a * band * cap));
    }
  }
}

void _line(
  _Canvas canvas,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  _Ink ink,
) {
  final double half = thickness / 2;
  final int minX = (math.min(x1, x2) - half - 1).floor();
  final int maxX = (math.max(x1, x2) + half + 1).ceil();
  final int minY = (math.min(y1, y2) - half - 1).floor();
  final int maxY = (math.max(y1, y2) + half + 1).ceil();
  final double vx = x2 - x1;
  final double vy = y2 - y1;
  final double lengthSquared = vx * vx + vy * vy;

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double px = x + 0.5;
      final double py = y + 0.5;
      final double wx = px - x1;
      final double wy = py - y1;
      final double rawT =
          lengthSquared == 0 ? 0 : (wx * vx + wy * vy) / lengthSquared;
      final double t = _clamp01(rawT);
      final double closestX = x1 + vx * t;
      final double closestY = y1 + vy * t;
      final double dx = px - closestX;
      final double dy = py - closestY;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double coverage = _clamp01(half - distance + 0.5);
      if (coverage > 0) {
        canvas.blend(x, y, ink.withAlpha(ink.a * coverage));
      }
    }
  }
}

double _normalizeAngle(double angle) {
  double normalized = angle % _twoPi;
  if (normalized < 0) {
    normalized += _twoPi;
  }
  return normalized;
}

double _clamp01(double value) {
  return value.clamp(0.0, 1.0).toDouble();
}

_Ink _mix(_Ink a, _Ink b, double t) {
  return _Ink(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    1.0,
  );
}

class _Ink {
  const _Ink(this.r, this.g, this.b, this.a);

  final int r;
  final int g;
  final int b;
  final double a;

  _Ink withAlpha(double alpha) => _Ink(r, g, b, _clamp01(alpha));
}

class _Palette {
  const _Palette({
    required this.bgStart,
    required this.bgEnd,
    required this.ring,
    required this.cream,
    required this.accent,
  });

  final _Ink bgStart;
  final _Ink bgEnd;
  final _Ink ring;
  final _Ink cream;
  final _Ink accent;

  static const _Palette teal = _Palette(
    bgStart: _Ink(0x11, 0x49, 0x46, 1.0),
    bgEnd: _Ink(0x07, 0x2A, 0x2E, 1.0),
    ring: _Ink(0x91, 0xE6, 0xC3, 1.0),
    cream: _Ink(0xFF, 0xF4, 0xE3, 1.0),
    accent: _Ink(0xF3, 0xB6, 0x5E, 1.0),
  );

  static const _Palette soft = _Palette(
    bgStart: _Ink(0x2C, 0x5F, 0x57, 1.0),
    bgEnd: _Ink(0x14, 0x35, 0x3B, 1.0),
    ring: _Ink(0xBF, 0xEE, 0xD8, 1.0),
    cream: _Ink(0xFF, 0xFA, 0xEF, 1.0),
    accent: _Ink(0xF6, 0xC6, 0x8A, 1.0),
  );

  static const _Palette bold = _Palette(
    bgStart: _Ink(0x0C, 0x3B, 0x53, 1.0),
    bgEnd: _Ink(0x06, 0x1E, 0x33, 1.0),
    ring: _Ink(0x7F, 0xE8, 0xC8, 1.0),
    cream: _Ink(0xFF, 0xF7, 0xEA, 1.0),
    accent: _Ink(0xFF, 0xA9, 0x4F, 1.0),
  );
}

class _Canvas {
  _Canvas(this.width, this.height) : _pixels = Uint8List(width * height * 4);

  final int width;
  final int height;
  final Uint8List _pixels;

  void setPixel(int x, int y, _Ink ink) {
    if (x < 0 || x >= width || y < 0 || y >= height) {
      return;
    }
    final int index = (y * width + x) * 4;
    _pixels[index] = ink.r.clamp(0, 255).toInt();
    _pixels[index + 1] = ink.g.clamp(0, 255).toInt();
    _pixels[index + 2] = ink.b.clamp(0, 255).toInt();
    _pixels[index + 3] =
        (ink.a.clamp(0.0, 1.0) * 255).round().clamp(0, 255).toInt();
  }

  void blend(int x, int y, _Ink ink) {
    if (x < 0 || x >= width || y < 0 || y >= height) {
      return;
    }
    final double sourceAlpha = ink.a.clamp(0.0, 1.0).toDouble();
    if (sourceAlpha <= 0) {
      return;
    }
    final int index = (y * width + x) * 4;
    final double destAlpha = _pixels[index + 3] / 255.0;
    final double outAlpha = sourceAlpha + destAlpha * (1 - sourceAlpha);
    if (outAlpha <= 0) {
      return;
    }

    final double destWeight = destAlpha * (1 - sourceAlpha);
    _pixels[index] =
        ((ink.r * sourceAlpha + _pixels[index] * destWeight) / outAlpha)
            .round()
            .clamp(0, 255)
            .toInt();
    _pixels[index + 1] =
        ((ink.g * sourceAlpha + _pixels[index + 1] * destWeight) / outAlpha)
            .round()
            .clamp(0, 255)
            .toInt();
    _pixels[index + 2] =
        ((ink.b * sourceAlpha + _pixels[index + 2] * destWeight) / outAlpha)
            .round()
            .clamp(0, 255)
            .toInt();
    _pixels[index + 3] = (outAlpha * 255).round().clamp(0, 255).toInt();
  }

  img.Image toImage() {
    final img.Image image = img.Image(
      width: width,
      height: height,
      numChannels: 4,
    );
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int index = (y * width + x) * 4;
        image.setPixelRgba(
          x,
          y,
          _pixels[index],
          _pixels[index + 1],
          _pixels[index + 2],
          _pixels[index + 3],
        );
      }
    }
    return image;
  }
}
