import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Generates the Load 29-0 launcher icons.
///
/// Usage: dart run tool/icon_gen.dart "<display name>" "<design style>"
///
/// The artwork is a Material 3 Expressive checklist card: a warm cream card
/// on a deep tonal green field, four habit rows with check marks, and a
/// golden completion badge. Everything is drawn from primitives, supersampled
/// at 2x, then reduced to 1024x1024 so the output is deterministic and crisp.
const int _outputSize = 1024;
const int _supersample = 2;
const int _workSize = _outputSize * _supersample;

final img.ColorRgba8 _bgDeep = img.ColorRgba8(0x1D, 0x4C, 0x3A, 0xFF);
final img.ColorRgba8 _bgLift = img.ColorRgba8(0x28, 0x5F, 0x49, 0xFF);
final img.ColorRgba8 _bgShade = img.ColorRgba8(0x14, 0x38, 0x2B, 0xFF);
final img.ColorRgba8 _cream = img.ColorRgba8(0xF8, 0xF3, 0xE7, 0xFF);
final img.ColorRgba8 _primary = img.ColorRgba8(0x2E, 0x6F, 0x56, 0xFF);
final img.ColorRgba8 _ink = img.ColorRgba8(0x17, 0x3F, 0x30, 0xFF);
final img.ColorRgba8 _mutedRing = img.ColorRgba8(0x7C, 0x96, 0x86, 0xFF);
final img.ColorRgba8 _mutedBar = img.ColorRgba8(0xAE, 0xBE, 0xB3, 0xFF);
final img.ColorRgba8 _gold = img.ColorRgba8(0xF4, 0xC2, 0x4F, 0xFF);
final img.ColorRgba8 _white = img.ColorRgba8(0xFD, 0xFB, 0xF5, 0xFF);
final img.ColorRgba8 _shadow = img.ColorRgba8(0x08, 0x20, 0x16, 0x58);
final img.ColorRgba8 _transparent = img.ColorRgba8(0x00, 0x00, 0x00, 0x00);

void main(List<String> args) {
  final displayName = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern (Material 3)';

  final outputDir = Directory('assets/icon')..createSync(recursive: true);

  final icon = _renderFullIcon();
  final foreground = _renderForegroundIcon();

  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon), flush: true);
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln(
    'Generated 1024x1024 launcher icons for "$displayName" '
    'using style "$style" in ${outputDir.path}.',
  );
}

img.Image _renderFullIcon() {
  final canvas = img.Image(width: _workSize, height: _workSize, numChannels: 4);
  img.fill(canvas, color: _bgDeep);

  // Tonal background shapes: quiet depth in the Material 3 palette.
  final background = _Pen(canvas);
  background.circle(148, 92, 318, _bgLift);
  background.circle(946, 992, 396, _bgShade);

  final pen = _Pen(canvas, scale: 1.0, dx: -26, dy: -13);
  _drawChecklistSymbol(pen);

  return _downsample(canvas);
}

img.Image _renderForegroundIcon() {
  final canvas = img.Image(width: _workSize, height: _workSize, numChannels: 4);
  img.fill(canvas, color: _transparent);

  // The whole symbol, including the badge and its shadow, sits inside the
  // central 66% adaptive-icon safe zone after this transform.
  final pen = _Pen(canvas, scale: 0.84, dx: -10, dy: -10);
  _drawChecklistSymbol(pen);

  return _downsample(canvas);
}

void _drawChecklistSymbol(_Pen pen) {
  // Soft drop shadow and the rounded cream card.
  pen.roundedRect(196, 162, 828, 878, 132, _shadow, blend: true);
  pen.roundedRect(196, 148, 828, 864, 132, _cream);

  // Four habit rows. Three are checked; the last is waiting.
  const rowCenters = [286.0, 412.0, 538.0, 664.0];
  const barEnds = [724.0, 676.0, 628.0, 550.0];
  const circleX = 296.0;
  const barStart = 372.0;

  for (var i = 0; i < rowCenters.length; i++) {
    final y = rowCenters[i];
    final done = i < 3;

    if (done) {
      pen.circle(circleX, y, 38, _primary);
      pen.check(circleX, y, halfWidth: 17, thickness: 9.5, color: _white);
      pen.roundedRect(barStart, y - 18, barEnds[i], y + 18, 18, _primary);
    } else {
      pen.ring(circleX, y, 38, 29, _mutedRing, fill: _cream);
      pen.roundedRect(barStart, y - 18, barEnds[i], y + 18, 18, _mutedBar);
    }
  }

  // Golden completion badge with a deep green rim and check mark.
  const badgeX = 746.0;
  const badgeY = 752.0;
  pen.circle(badgeX, badgeY + 12, 138, _shadow);
  pen.circle(badgeX, badgeY, 138, _ink);
  pen.circle(badgeX, badgeY, 122, _gold);
  pen.check(badgeX, badgeY, halfWidth: 66, thickness: 34, color: _ink);
}

img.Image _downsample(img.Image source) {
  final width = source.width ~/ _supersample;
  final height = source.height ~/ _supersample;
  final result = img.Image(width: width, height: height, numChannels: 4);
  final pixel = source.getPixel(0, 0);
  final samples = _supersample * _supersample;

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var alphaSum = 0.0;
      var redSum = 0.0;
      var greenSum = 0.0;
      var blueSum = 0.0;

      for (var oy = 0; oy < _supersample; oy++) {
        for (var ox = 0; ox < _supersample; ox++) {
          source.getPixel(
            x * _supersample + ox,
            y * _supersample + oy,
            pixel,
          );
          final alpha = pixel.a.toDouble();
          alphaSum += alpha;
          redSum += pixel.r * alpha;
          greenSum += pixel.g * alpha;
          blueSum += pixel.b * alpha;
        }
      }

      if (alphaSum == 0) {
        result.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        result.setPixelRgba(
          x,
          y,
          (redSum / alphaSum).round(),
          (greenSum / alphaSum).round(),
          (blueSum / alphaSum).round(),
          (alphaSum / samples).round(),
        );
      }
    }
  }

  return result;
}

/// A tiny drawing helper that maps 1024-space design coordinates onto the
/// supersampled canvas, with an optional scale and offset around the center.
class _Pen {
  _Pen(this.image, {this.scale = 1.0, this.dx = 0, this.dy = 0});

  final img.Image image;
  final double scale;
  final double dx;
  final double dy;

  double _x(num value) => (value - 512) * scale + 512 + dx;
  double _y(num value) => (value - 512) * scale + 512 + dy;

  int _px(num x) => (_x(x) * _supersample).round();
  int _py(num y) => (_y(y) * _supersample).round();
  int _pl(num length) => (length * scale * _supersample).round();

  void circle(num cx, num cy, num radius, img.Color color) {
    img.fillCircle(
      image,
      x: _px(cx),
      y: _py(cy),
      radius: _pl(radius),
      color: color,
    );
  }

  void ring(
    num cx,
    num cy,
    num outerRadius,
    num innerRadius,
    img.Color color, {
    required img.Color fill,
  }) {
    circle(cx, cy, outerRadius, color);
    circle(cx, cy, innerRadius, fill);
  }

  void roundedRect(
    num x1,
    num y1,
    num x2,
    num y2,
    num radius,
    img.Color color, {
    bool blend = false,
  }) {
    img.fillRect(
      image,
      x1: _px(x1),
      y1: _py(y1),
      x2: _px(x2),
      y2: _py(y2),
      radius: _pl(radius),
      color: color,
      alphaBlend: blend,
    );
  }

  /// A rounded check mark centered near ([cx], [cy]).
  ///
  /// The two strokes are built as thick quads with circular caps and a
  /// circular join, which keeps the ends clean at any size.
  void check(
    num cx,
    num cy, {
    required num halfWidth,
    required num thickness,
    required img.Color color,
  }) {
    final w = halfWidth.toDouble();
    final points = <List<double>>[
      [_px(cx - w).toDouble(), _py(cy + w * 0.02).toDouble()],
      [_px(cx - w * 0.28).toDouble(), _py(cy + w * 0.68).toDouble()],
      [_px(cx + w).toDouble(), _py(cy - w * 0.66).toDouble()],
    ];
    final halfStroke = thickness * scale * _supersample / 2;

    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final dx = b[0] - a[0];
      final dy = b[1] - a[1];
      final length = math.sqrt(dx * dx + dy * dy);
      if (length == 0) continue;

      final nx = -dy / length * halfStroke;
      final ny = dx / length * halfStroke;
      img.fillPolygon(
        image,
        vertices: [
          img.Point(a[0] + nx, a[1] + ny),
          img.Point(b[0] + nx, b[1] + ny),
          img.Point(b[0] - nx, b[1] - ny),
          img.Point(a[0] - nx, a[1] - ny),
        ],
        color: color,
      );
    }

    final capRadius = halfStroke.ceil();
    for (final point in points) {
      img.fillCircle(
        image,
        x: point[0].round(),
        y: point[1].round(),
        radius: capRadius,
        color: color,
      );
    }
  }
}
