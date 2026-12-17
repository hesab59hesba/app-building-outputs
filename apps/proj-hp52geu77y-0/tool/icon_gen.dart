import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _size = 1024;
const _center = 512.0;

const _leftChevron = [(437.6, 353.6), (322.8, 512.0), (437.6, 670.4)];
const _rightChevron = [(586.4, 353.6), (701.2, 512.0), (586.4, 670.4)];
const _slash = [(485.6, 614.0), (538.4, 410.0)];
const _dot = (699.2, 322.8, 28.8);
const _bracketRadius = 33.6;
const _slashRadius = 24.0;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.topGlow,
    required this.bottomGlow,
    required this.halo,
    required this.ring,
    required this.bracket,
    required this.accent,
  });

  final _Rgb backgroundTop;
  final _Rgb backgroundBottom;
  final _Rgb topGlow;
  final _Rgb bottomGlow;
  final _Rgb halo;
  final _Rgb ring;
  final _Rgb bracket;
  final _Rgb accent;
}

const _palettes = <String, _Palette>{
  'pine': _Palette(
    backgroundTop: _Rgb(31, 84, 70),
    backgroundBottom: _Rgb(14, 43, 36),
    topGlow: _Rgb(76, 155, 130),
    bottomGlow: _Rgb(213, 105, 65),
    halo: _Rgb(47, 110, 93),
    ring: _Rgb(255, 246, 228),
    bracket: _Rgb(248, 243, 231),
    accent: _Rgb(240, 110, 72),
  ),
  'night': _Palette(
    backgroundTop: _Rgb(27, 42, 64),
    backgroundBottom: _Rgb(12, 20, 32),
    topGlow: _Rgb(79, 126, 194),
    bottomGlow: _Rgb(217, 154, 88),
    halo: _Rgb(38, 62, 94),
    ring: _Rgb(226, 236, 255),
    bracket: _Rgb(245, 247, 250),
    accent: _Rgb(112, 170, 255),
  ),
};

Future<void> main(List<String> args) async {
  final rawName = args.isNotEmpty ? args.first.trim() : '';
  final displayName = rawName.isEmpty ? 'أكواد ومشاركات' : rawName;
  final styleName =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'pine';
  final palette = _paletteForStyle(styleName);

  final outDir = Directory('assets/icon');
  await outDir.create(recursive: true);
  final fullFile = File('${outDir.path}/app_icon.png');
  final foregroundFile = File('${outDir.path}/app_icon_foreground.png');
  await fullFile.writeAsBytes(
    img.encodePng(_renderFull(palette), level: 6),
  );
  await foregroundFile.writeAsBytes(
    img.encodePng(_renderForeground(palette), level: 6),
  );

  stdout
    ..writeln('Generated icon for "$displayName" using "$styleName" style.')
    ..writeln(fullFile.path)
    ..writeln(foregroundFile.path);
}

_Palette _paletteForStyle(String style) {
  final key = style.toLowerCase();
  final preset = _palettes[key];
  if (preset != null) {
    return preset;
  }
  final darkHint = key.contains('night') ||
      key.contains('dark') ||
      key.contains('midnight') ||
      key.contains('noir');
  return _palettes[darkHint ? 'night' : 'pine']!;
}

img.Image _renderFull(_Palette palette) {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  for (var y = 0; y < _size; y++) {
    final py = y + 0.5;
    for (var x = 0; x < _size; x++) {
      final px = x + 0.5;
      final base = _background(px, py, palette);
      final mark = _markCoverage(px, py);
      final bracket = _mix(base, palette.bracket, mark.$1);
      final accent = _mix(bracket, palette.accent, mark.$2);
      canvas.setPixelRgba(
        x,
        y,
        accent.r.round().clamp(0, 255),
        accent.g.round().clamp(0, 255),
        accent.b.round().clamp(0, 255),
        255,
      );
    }
  }
  return canvas;
}

img.Image _renderForeground(_Palette palette) {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  for (var y = 0; y < _size; y++) {
    final py = y + 0.5;
    for (var x = 0; x < _size; x++) {
      final px = x + 0.5;
      final mark = _markCoverage(px, py);
      final bracketAlpha = mark.$1;
      final accentAlpha = mark.$2 * (1 - bracketAlpha);
      final alpha = bracketAlpha + accentAlpha;
      if (alpha <= 0) {
        canvas.setPixelRgba(x, y, 0, 0, 0, 0);
        continue;
      }
      final color = _Rgb(
        (palette.bracket.r * bracketAlpha + palette.accent.r * accentAlpha) /
            alpha,
        (palette.bracket.g * bracketAlpha + palette.accent.g * accentAlpha) /
            alpha,
        (palette.bracket.b * bracketAlpha + palette.accent.b * accentAlpha) /
            alpha,
      );
      canvas.setPixelRgba(
        x,
        y,
        color.r.round().clamp(0, 255),
        color.g.round().clamp(0, 255),
        color.b.round().clamp(0, 255),
        (alpha * 255).round().clamp(0, 255),
      );
    }
  }
  return canvas;
}

_Rgb _background(double px, double py, _Palette palette) {
  final gradient = _smoothstep((px * 0.32 + py * 0.68) / _size);
  var color = _mix(palette.backgroundTop, palette.backgroundBottom, gradient);

  final topGlow = 1 - _smoothstep(_distance(px, py, 812, 140) / 560);
  color = _mix(color, palette.topGlow, topGlow * topGlow * 0.56);

  final bottomGlow = 1 - _smoothstep(_distance(px, py, 160, 900) / 500);
  color = _mix(color, palette.bottomGlow, bottomGlow * bottomGlow * 0.17);

  final halo = 1 - _smoothstep(_distance(px, py, _center, _center) / 370);
  color = _mix(color, palette.halo, halo * halo * 0.38);

  final ring = (3.2 - (_distance(px, py, _center, _center) - 438).abs())
      .clamp(0.0, 1.0)
      .toDouble();
  return _mix(color, palette.ring, ring * 0.075);
}

(double, double) _markCoverage(double px, double py) {
  final bracketDistance = math.min(
        _polylineDistance(px, py, _leftChevron),
        _polylineDistance(px, py, _rightChevron),
      ) -
      _bracketRadius;
  final slashDistance =
      _segmentDistance(px, py, _slash[0], _slash[1]) - _slashRadius;
  final dotDistance = _distance(px, py, _dot.$1, _dot.$2) - _dot.$3;

  final bracket = (0.5 - bracketDistance).clamp(0.0, 1.0).toDouble();
  final accent = math
      .max(0.5 - slashDistance, 0.5 - dotDistance)
      .clamp(0.0, 1.0)
      .toDouble();
  return (bracket, accent);
}

double _polylineDistance(double px, double py, List<(double, double)> points) {
  var best = double.infinity;
  for (var index = 0; index < points.length - 1; index++) {
    best = math.min(
      best,
      _segmentDistance(px, py, points[index], points[index + 1]),
    );
  }
  return best;
}

double _segmentDistance(
  double px,
  double py,
  (double, double) from,
  (double, double) to,
) {
  final vx = to.$1 - from.$1;
  final vy = to.$2 - from.$2;
  final wx = px - from.$1;
  final wy = py - from.$2;
  final t =
      ((wx * vx + wy * vy) / (vx * vx + vy * vy)).clamp(0.0, 1.0).toDouble();
  final dx = wx - vx * t;
  final dy = wy - vy * t;
  return math.sqrt(dx * dx + dy * dy);
}

double _distance(double x1, double y1, double x2, double y2) {
  final dx = x1 - x2;
  final dy = y1 - y2;
  return math.sqrt(dx * dx + dy * dy);
}

double _smoothstep(double value) {
  final t = value.clamp(0.0, 1.0).toDouble();
  return t * t * (3 - 2 * t);
}

_Rgb _mix(_Rgb from, _Rgb to, double amount) {
  final t = amount.clamp(0.0, 1.0).toDouble();
  return _Rgb(
    from.r + (to.r - from.r) * t,
    from.g + (to.g - from.g) * t,
    from.b + (to.b - from.b) * t,
  );
}
