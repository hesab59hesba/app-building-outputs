import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _out = 1024;
const int _ss = 2;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Daily Expenses';
  final style = args.length > 1 ? args[1] : 'signature';

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final opaque = _render(withBackground: true, style: style, name: name);
  final foreground = _render(withBackground: false, style: style, name: name);

  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons for $name ($style)');
}

img.Image _render({
  required bool withBackground,
  required String style,
  required String name,
}) {
  final size = _out * _ss;
  final canvas = withBackground
      ? img.Image(width: size, height: size, numChannels: 3)
      : img.Image(width: size, height: size, numChannels: 4);

  if (withBackground) {
    _paintBackground(canvas);
  }
  // Keep the adaptive foreground comfortably inside the circular safe zone.
  _artScale = withBackground ? 1.0 : 0.74;
  _paintSymbol(canvas);

  return img.copyResize(
    canvas,
    width: _out,
    height: _out,
    interpolation: img.Interpolation.average,
  );
}

double _artScale = 1.0;

int _coord(num value) => ((512 + (value - 512) * _artScale) * _ss).round();

int _len(num value) => (value * _artScale * _ss).round();

void _paintBackground(img.Image image) {
  const top = <int>[18, 98, 76];
  const bottom = <int>[7, 42, 32];
  final size = image.height;
  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    for (var x = 0; x < size; x++) {
      image.setPixelRgb(x, y, r, g, b);
    }
  }

  // Warm dusk glow and a deep corner for depth.
  _circle(image, 830, 170, 330, img.ColorRgba8(240, 177, 96, 32));
  _circle(image, 150, 900, 310, img.ColorRgba8(64, 168, 134, 32));
  _circle(image, 900, 870, 220, img.ColorRgba8(6, 34, 26, 70));
}

void _paintSymbol(img.Image image) {
  final cream = img.ColorRgba8(248, 242, 230, 255);
  final ink = img.ColorRgba8(23, 53, 44, 255);
  final softLine = img.ColorRgba8(160, 176, 166, 255);
  final dotLine = img.ColorRgba8(201, 194, 178, 255);
  final emerald = img.ColorRgba8(15, 91, 69, 255);
  final deep = img.ColorRgba8(10, 58, 44, 255);
  final mintTile = img.ColorRgba8(216, 235, 224, 255);
  final amber = img.ColorRgba8(231, 163, 79, 255);
  final amberLight = img.ColorRgba8(246, 223, 192, 255);
  final amberDark = img.ColorRgba8(181, 101, 29, 255);
  final roseTile = img.ColorRgba8(244, 220, 228, 255);
  final rose = img.ColorRgba8(178, 58, 107, 255);

  // Soft layered shadow beneath the receipt.
  _roundRect(image, 316, 254, 424, 520, 62, img.ColorRgba8(4, 28, 21, 48));
  _roundRect(image, 310, 246, 424, 520, 62, img.ColorRgba8(4, 28, 21, 72));

  // Receipt body with a torn, zigzag lower edge.
  _roundRect(image, 300, 232, 424, 470, 58, cream);
  _roundRect(image, 300, 630, 424, 90, 0, cream);
  const left = 300.0;
  const right = 724.0;
  const edgeTop = 684.0;
  const edgeBottom = 748.0;
  const notch = 720.0;
  const teeth = 8;
  final step = (right - left) / teeth;
  final zigzag = <List<num>>[
    <num>[left, edgeTop],
    <num>[right, edgeTop],
    <num>[right, edgeBottom],
  ];
  for (var i = 0; i < teeth; i++) {
    final xRight = right - i * step;
    final xMid = xRight - step / 2;
    zigzag.add(<num>[xMid, notch]);
    if (i < teeth - 1) {
      zigzag.add(<num>[xRight - step, edgeBottom]);
    }
  }
  zigzag.add(<num>[left, edgeBottom]);
  _polygon(image, zigzag, cream);

  // Clip tab that pins the receipt.
  _roundRect(image, 462, 204, 100, 52, 26, deep);
  _circle(image, 512, 230, 10, amber);

  // Three expense rows: coloured category tile, title bar and note bar.
  _roundRect(image, 356, 298, 58, 58, 18, mintTile);
  _circle(image, 385, 327, 11, emerald);
  _roundRect(image, 434, 310, 168, 18, 9, ink);
  _roundRect(image, 434, 336, 104, 14, 7, softLine);

  _roundRect(image, 356, 386, 58, 58, 18, amberLight);
  _circle(image, 385, 415, 11, amberDark);
  _roundRect(image, 434, 398, 136, 18, 9, ink);
  _roundRect(image, 434, 424, 166, 14, 7, softLine);

  _roundRect(image, 356, 474, 58, 58, 18, roseTile);
  _circle(image, 385, 503, 11, rose);
  _roundRect(image, 434, 486, 150, 18, 9, ink);
  _roundRect(image, 434, 512, 92, 14, 7, softLine);

  // Perforated divider.
  for (var x = 356.0; x < 662; x += 22) {
    _roundRect(image, x, 562, 12, 6, 3, dotLine);
  }

  // Total row.
  _roundRect(image, 356, 596, 118, 24, 12, ink);
  _roundRect(image, 490, 596, 96, 24, 12, amber);

  // Amber coin with a recorded-check emblem, overlapping the corner.
  _circle(image, 720, 722, 104, img.ColorRgba8(3, 22, 16, 82));
  _circle(image, 712, 704, 102, img.ColorRgba8(205, 131, 48, 255));
  _circle(image, 712, 704, 94, img.ColorRgba8(239, 174, 91, 255));
  _circle(image, 712, 704, 80, img.ColorRgba8(249, 215, 158, 255));
  _circle(image, 712, 704, 73, img.ColorRgba8(239, 174, 91, 255));
  _circle(image, 664, 654, 12, img.ColorRgba8(255, 255, 255, 62));

  final check = img.ColorRgba8(11, 61, 46, 255);
  _thickSegment(image, 677, 707, 701, 731, 20, check);
  _thickSegment(image, 701, 731, 755, 673, 20, check);
}

void _circle(img.Image image, num cx, num cy, num radius, img.Color color) {
  img.fillCircle(
    image,
    x: _coord(cx),
    y: _coord(cy),
    radius: _len(radius),
    color: color,
    antialias: true,
  );
}

void _roundRect(
  img.Image image,
  num x,
  num y,
  num width,
  num height,
  num radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: _coord(x),
    y1: _coord(y),
    x2: _coord(x + width) - 1,
    y2: _coord(y + height) - 1,
    radius: _len(radius),
    color: color,
  );
}

void _polygon(img.Image image, List<List<num>> points, img.Color color) {
  img.fillPolygon(
    image,
    vertices: points
        .map((p) => img.Point(_coord(p[0]), _coord(p[1])))
        .toList(),
    color: color,
  );
}

void _thickSegment(
  img.Image image,
  num x1,
  num y1,
  num x2,
  num y2,
  num thickness,
  img.Color color,
) {
  final dx = (x2 - x1).toDouble();
  final dy = (y2 - y1).toDouble();
  final length = (dx * dx + dy * dy).abs() <= 0
      ? 1.0
      : math.sqrt(dx * dx + dy * dy);
  final half = thickness / 2;
  final ox = -dy / length * half;
  final oy = dx / length * half;
  _polygon(image, <List<num>>[
    <num>[x1 + ox, y1 + oy],
    <num>[x2 + ox, y2 + oy],
    <num>[x2 - ox, y2 - oy],
    <num>[x1 - ox, y1 - oy],
  ], color);
  _circle(image, x1, y1, half, color);
  _circle(image, x2, y2, half, color);
}
