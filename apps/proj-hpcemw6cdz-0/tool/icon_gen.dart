import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

const int _size = 1024;

void main(List<String> args) {
  var outDir = p.join(Directory.current.path, 'assets', 'icon');
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--out' && i + 1 < args.length) {
      outDir = args[++i];
    } else if (arg.startsWith('--out=')) {
      outDir = arg.substring('--out='.length);
    }
  }
  final directory = Directory(outDir);
  directory.createSync(recursive: true);

  final mainIcon = _render(main: true);
  final foreground = _render(main: false);

  final mainFile = File(p.join(directory.path, 'app_icon.png'));
  final foregroundFile = File(
    p.join(directory.path, 'app_icon_foreground.png'),
  );
  mainFile.writeAsBytesSync(img.encodePng(mainIcon, level: 9));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln('RIWAQ icons written:');
  stdout.writeln('  ${mainFile.path}');
  stdout.writeln('  ${foregroundFile.path}');
}

img.Image _render({required bool main}) {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  final scale = main ? 1.16 : 1.0;
  const samples = 3;
  const archInset = 32.0;
  final bookLayers = _bookLayers();

  final minX = main ? 260 : 300;
  final maxX = main ? 764 : 724;
  final minY = main ? 180 : 225;
  final maxY = main ? 830 : 775;

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      if (main) {
        final background = _background(x + 0.5, y + 0.5);
        if (x < minX || x > maxX || y < minY || y > maxY) {
          canvas.setPixelRgba(x, y, background[0], background[1], background[2], 255);
          continue;
        }
        var sumR = 0.0;
        var sumG = 0.0;
        var sumB = 0.0;
        var hits = 0;
        for (var sy = 0; sy < samples; sy++) {
          for (var sx = 0; sx < samples; sx++) {
            final px = x + (sx + 0.5) / samples;
            final py = y + (sy + 0.5) / samples;
            final color = _emblem(
              _unscaleX(px, scale),
              _unscaleY(py, scale),
              archInset,
              bookLayers,
            );
            if (color != null) {
              sumR += color[0];
              sumG += color[1];
              sumB += color[2];
              hits++;
            }
          }
        }
        final total = samples * samples;
        final coverage = hits / total;
        final r = background[0] * (1 - coverage) + sumR / total;
        final g = background[1] * (1 - coverage) + sumG / total;
        final b = background[2] * (1 - coverage) + sumB / total;
        canvas.setPixelRgba(x, y, _byte(r), _byte(g), _byte(b), 255);
      } else {
        if (x < minX || x > maxX || y < minY || y > maxY) {
          canvas.setPixelRgba(x, y, 0, 0, 0, 0);
          continue;
        }
        var sumR = 0.0;
        var sumG = 0.0;
        var sumB = 0.0;
        var hits = 0;
        for (var sy = 0; sy < samples; sy++) {
          for (var sx = 0; sx < samples; sx++) {
            final px = x + (sx + 0.5) / samples;
            final py = y + (sy + 0.5) / samples;
            final color = _emblem(
              _unscaleX(px, scale),
              _unscaleY(py, scale),
              archInset,
              bookLayers,
            );
            if (color != null) {
              sumR += color[0];
              sumG += color[1];
              sumB += color[2];
              hits++;
            }
          }
        }
        if (hits == 0) {
          canvas.setPixelRgba(x, y, 0, 0, 0, 0);
        } else {
          final coverage = hits / (samples * samples);
          canvas.setPixelRgba(
            x,
            y,
            _byte(sumR / hits),
            _byte(sumG / hits),
            _byte(sumB / hits),
            _byte(coverage * 255),
          );
        }
      }
    }
  }
  return canvas;
}

double _unscaleX(double x, double scale) => 512 + (x - 512) / scale;
double _unscaleY(double y, double scale) => 512 + (y - 512) / scale;

int _byte(double value) => value.round().clamp(0, 255).toInt();

List<double> _background(double x, double y) {
  final t = ((x * 0.42 + y * 0.58) / _size).clamp(0.0, 1.0);
  var r = _lerp(17.0, 5.0, t);
  var g = _lerp(41.0, 15.0, t);
  var b = _lerp(74.0, 29.0, t);

  final glowDistance = math.sqrt(
    math.pow((x - 512) / 1.08, 2) + math.pow((y - 520) / 0.92, 2),
  );
  final glow = (1 - glowDistance / 470).clamp(0.0, 1.0);
  final glowAlpha = glow * glow * 0.30;
  r = _lerp(r, 198.0, glowAlpha);
  g = _lerp(g, 157.0, glowAlpha);
  b = _lerp(b, 88.0, glowAlpha);

  final corner = math.sqrt(math.pow(x - 512, 2) + math.pow(y - 512, 2)) / 724;
  final vignette = (corner * corner * 0.34).clamp(0.0, 0.34);
  r *= 1 - vignette;
  g *= 1 - vignette;
  b *= 1 - vignette;

  final grain = _hash(x.toInt(), y.toInt()) * 2.2 - 1.1;
  return [r + grain, g + grain, b + grain];
}

double _hash(int x, int y) {
  var value = x * 374761393 + y * 668265263;
  value = (value ^ (value >> 13)) * 1274126177;
  value = value ^ (value >> 16);
  return (value & 0xFFFF) / 0xFFFF;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

bool _insideArch(
  double x,
  double y, {
  double inset = 0,
  double spring = 558,
  double base = 750,
}) {
  final left = 332 + inset;
  final right = 692 - inset;
  final bottom = base - inset;
  if (x < left || x > right || y > bottom) return false;
  if (y >= spring) return true;
  final centerX = x <= 512 ? right : left;
  final radius = right - left;
  final dx = x - centerX;
  final dy = y - spring;
  return dx * dx + dy * dy <= radius * radius;
}

List<double>? _emblem(
  double x,
  double y,
  double inset,
  List<_BookLayer> layers,
) {
  if (_insideArch(x, y) && !_insideArch(x, y, inset: inset)) {
    return _archGold(x, y);
  }

  for (final layer in layers) {
    final leftDistance = _signedDistance(x, y, layer.left);
    final rightDistance = _signedDistance(x, y, layer.right);
    if (leftDistance <= 0 && rightDistance <= 0) continue;

    if (layer.front) {
      final useLeft = leftDistance >= rightDistance;
      final distance = useLeft ? leftDistance : rightDistance;
      final page = _pageColor(x, y, useLeft);
      final edge = ((2.6 - distance) / 2.6).clamp(0.0, 1.0);
      final outline = edge * 0.58;
      return [
        _lerp(page[0], 121.0, outline),
        _lerp(page[1], 91.0, outline),
        _lerp(page[2], 44.0, outline),
      ];
    }
    return layer.color;
  }

  final spine = _capsule(x, y, 512, 498, 512, 604, 3.8);
  if (spine) return [234.0, 198.0, 124.0];

  if (_sparkle(x, y, 512, 392, 32)) return [255.0, 243.0, 208.0];
  if (_sparkle(x, y, 468, 367, 12)) return [244.0, 218.0, 158.0];
  if (_sparkle(x, y, 557, 365, 13)) return [244.0, 218.0, 158.0];

  return null;
}

List<double> _archGold(double x, double y) {
  final t = ((y - 246) / 504).clamp(0.0, 1.0);
  var r = _lerp(250.0, 178.0, t);
  var g = _lerp(230.0, 133.0, t);
  var b = _lerp(170.0, 64.0, t);
  final sheen = ((430 - x) / 360).clamp(-0.35, 0.35) * 20;
  final highlight = (1 - ((y - 330) / 420)).clamp(0.0, 0.22) * 12;
  r += sheen + highlight;
  g += sheen * 0.82 + highlight * 0.82;
  b += sheen * 0.45 + highlight * 0.55;
  return [r, g, b];
}

List<double> _pageColor(double x, double y, bool left) {
  final outerX = left ? 394.0 : 630.0;
  final t = ((x - 512) / (outerX - 512)).clamp(0.0, 1.0);
  final lift = ((560 - y) / 120).clamp(-0.2, 0.2) * 9;
  if (left) {
    return [
      _lerp(251.0, 229.0, t) + lift,
      _lerp(240.0, 206.0, t) + lift * 0.9,
      _lerp(219.0, 166.0, t) + lift * 0.7,
    ];
  }
  return [
    _lerp(255.0, 242.0, t) + lift,
    _lerp(248.0, 220.0, t) + lift * 0.9,
    _lerp(232.0, 180.0, t) + lift * 0.7,
  ];
}

bool _capsule(
  double x,
  double y,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;
  final t = (((x - x1) * dx + (y - y1) * dy) / lengthSquared).clamp(0.0, 1.0);
  final cx = x1 + t * dx;
  final cy = y1 + t * dy;
  final ex = x - cx;
  final ey = y - cy;
  return ex * ex + ey * ey <= radius * radius;
}

bool _sparkle(double x, double y, double cx, double cy, double size) {
  final dx = (x - cx).abs();
  final dy = (y - cy).abs();
  final reach = math.sqrt(size);
  return math.sqrt(dx) + math.sqrt(dy) <= reach;
}

List<_BookLayer> _bookLayers() {
  final layers = <_BookLayer>[];
  const shifts = [12.0, 6.0, 0.0];
  for (var i = 0; i < shifts.length; i++) {
    final shift = shifts[i];
    final front = i == shifts.length - 1;
    final color = switch (i) {
      0 => [151.0, 115.0, 55.0],
      1 => [211.0, 179.0, 122.0],
      _ => [247.0, 236.0, 214.0],
    };
    layers.add(
      _BookLayer(
        left: _buildPage(true, shift),
        right: _buildPage(false, shift),
        color: color,
        front: front,
      ),
    );
  }
  return layers;
}

List<math.Point<double>> _buildPage(bool left, double shiftY) {
  final spineTop = math.Point(512.0, 502.0 + shiftY);
  final topControl = math.Point(left ? 452.0 : 572.0, 462.0 + shiftY);
  final topOuter = math.Point(left ? 394.0 : 630.0, 464.0 + shiftY);
  final outerControl = math.Point(left ? 386.0 : 638.0, 536.0 + shiftY);
  final bottomOuter = math.Point(left ? 394.0 : 630.0, 604.0 + shiftY);
  final bottomControl = math.Point(left ? 452.0 : 572.0, 580.0 + shiftY);
  final spineBottom = math.Point(512.0, 596.0 + shiftY);

  final points = <math.Point<double>>[];
  void addQuadratic(
    math.Point<double> p0,
    math.Point<double> control,
    math.Point<double> p1,
  ) {
    const steps = 12;
    for (var step = points.isEmpty ? 0 : 1; step <= steps; step++) {
      final t = step / steps;
      final mt = 1 - t;
      points.add(
        math.Point(
          mt * mt * p0.x + 2 * mt * t * control.x + t * t * p1.x,
          mt * mt * p0.y + 2 * mt * t * control.y + t * t * p1.y,
        ),
      );
    }
  }

  addQuadratic(spineTop, topControl, topOuter);
  addQuadratic(topOuter, outerControl, bottomOuter);
  addQuadratic(bottomOuter, bottomControl, spineBottom);
  return points;
}

double _signedDistance(
  double px,
  double py,
  List<math.Point<double>> polygon,
) {
  var inside = false;
  var minDistanceSquared = double.infinity;
  for (var i = 0; i < polygon.length; i++) {
    final a = polygon[i];
    final b = polygon[(i + 1) % polygon.length];
    if ((a.y > py) != (b.y > py)) {
      final intersectX = (b.x - a.x) * (py - a.y) / (b.y - a.y) + a.x;
      if (px < intersectX) inside = !inside;
    }
    final ex = b.x - a.x;
    final ey = b.y - a.y;
    final lengthSquared = ex * ex + ey * ey;
    final t = lengthSquared == 0
        ? 0.0
        : (((px - a.x) * ex + (py - a.y) * ey) / lengthSquared).clamp(0.0, 1.0);
    final dx = px - (a.x + t * ex);
    final dy = py - (a.y + t * ey);
    final distanceSquared = dx * dx + dy * dy;
    if (distanceSquared < minDistanceSquared) {
      minDistanceSquared = distanceSquared;
    }
  }
  final distance = math.sqrt(minDistanceSquared);
  return inside ? distance : -distance;
}

class _BookLayer {
  const _BookLayer({
    required this.left,
    required this.right,
    required this.color,
    required this.front,
  });

  final List<math.Point<double>> left;
  final List<math.Point<double>> right;
  final List<double> color;
  final bool front;
}
