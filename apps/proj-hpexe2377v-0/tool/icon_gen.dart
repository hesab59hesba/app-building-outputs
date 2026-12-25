import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _masterSize = 2048;
const int _outputSize = 1024;

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
        'Usage: dart run tool/icon_gen.dart "<display name>" "<style>"');
    exitCode = 64;
    return;
  }

  final displayName = args[0];
  final style = args[1];

  final full = _buildFullIcon();
  final foreground = _buildForeground();

  final iconDir = Directory('assets/icon')..createSync(recursive: true);
  final iconFile = File('${iconDir.path}/app_icon.png');
  final foregroundFile = File('${iconDir.path}/app_icon_foreground.png');

  final iconBytes = img.encodePng(_downsample(full));
  final foregroundBytes = img.encodePng(_downsample(foreground));

  iconFile.writeAsBytesSync(iconBytes);
  foregroundFile.writeAsBytesSync(foregroundBytes);

  stdout.writeln('Generated icon for "$displayName" ($style):');
  stdout.writeln('  ${iconFile.path} (${iconBytes.length} bytes)');
  stdout.writeln('  ${foregroundFile.path} (${foregroundBytes.length} bytes)');
}

img.Image _downsample(img.Image source) {
  return img.copyResize(
    source,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );
}

img.Image _buildFullIcon() {
  final canvas =
      img.Image(width: _masterSize, height: _masterSize, numChannels: 4);
  img.fillLinearGradient(
    canvas,
    x1: 0,
    y1: 0,
    x2: _masterSize.toDouble(),
    y2: _masterSize.toDouble(),
    colors: <img.Color>[
      img.ColorRgba8(63, 148, 130, 255),
      img.ColorRgba8(44, 119, 104, 255),
      img.ColorRgba8(25, 79, 69, 255),
    ],
    stops: const <num>[0.0, 0.48, 1.0],
  );

  final glow =
      img.Image(width: _masterSize, height: _masterSize, numChannels: 4);
  img.fillRadialGradient(
    glow,
    x: 1024,
    y: 780,
    radius: 860,
    colors: <img.Color>[
      img.ColorRgba8(255, 202, 120, 66),
      img.ColorRgba8(255, 202, 120, 0),
    ],
  );
  img.compositeImage(canvas, glow);
  _drawSymbol(canvas);
  return canvas;
}

img.Image _buildForeground() {
  final canvas =
      img.Image(width: _masterSize, height: _masterSize, numChannels: 4);
  _drawSymbol(canvas);
  return canvas;
}

void _drawSymbol(img.Image canvas) {
  final sun = img.Point(1024, 826);
  const rayStart = 212.0;
  const rayEnd = 316.0;
  const rayAngles = <double>[-165, -140, -115, -90, -65, -40, -15];

  final shadowColor = img.ColorRgba8(9, 39, 34, 88);
  final underlayColor = img.ColorRgba8(217, 196, 162, 255);
  final leftPageColor = img.ColorRgba8(255, 242, 216, 255);
  final rightPageColor = img.ColorRgba8(247, 230, 200, 255);
  final lineColor = img.ColorRgba8(214, 185, 140, 235);
  final ribbonColor = img.ColorRgba8(233, 121, 84, 255);
  final sunColor = img.ColorRgba8(247, 182, 90, 255);
  final rayColor = img.ColorRgba8(255, 201, 120, 255);

  final leftPage = _leftPage(0, 0);
  final rightPage = _rightPage(0, 0);

  img.fillPolygon(
    canvas,
    vertices: _leftPage(0, 28),
    color: shadowColor,
  );
  img.fillPolygon(
    canvas,
    vertices: _rightPage(0, 28),
    color: shadowColor,
  );

  img.fillPolygon(
    canvas,
    vertices: <img.Point>[
      img.Point(1058, 1364),
      img.Point(1146, 1364),
      img.Point(1146, 1636),
      img.Point(1102, 1590),
      img.Point(1058, 1636),
    ],
    color: ribbonColor,
  );

  img.fillPolygon(
    canvas,
    vertices: _leftPage(0, 14),
    color: underlayColor,
  );
  img.fillPolygon(
    canvas,
    vertices: _rightPage(0, 14),
    color: underlayColor,
  );

  for (final angle in rayAngles) {
    final radians = angle * math.pi / 180.0;
    final dx = math.cos(radians);
    final dy = math.sin(radians);
    _capsule(
      canvas,
      sun.x + dx * rayStart,
      sun.y + dy * rayStart,
      sun.x + dx * rayEnd,
      sun.y + dy * rayEnd,
      18,
      rayColor,
    );
  }

  img.fillCircle(
    canvas,
    x: sun.x.round(),
    y: sun.y.round(),
    radius: 146,
    color: sunColor,
  );

  img.fillPolygon(canvas, vertices: leftPage, color: leftPageColor);
  img.fillPolygon(canvas, vertices: rightPage, color: rightPageColor);

  _capsule(canvas, 654, 1296, 888, 1340, 8, lineColor);
  _capsule(canvas, 654, 1352, 888, 1396, 8, lineColor);
  _capsule(canvas, 692, 1406, 830, 1427, 8, lineColor);

  _capsule(canvas, 1160, 1340, 1394, 1296, 8, lineColor);
  _capsule(canvas, 1160, 1396, 1394, 1352, 8, lineColor);
  _capsule(canvas, 1218, 1427, 1356, 1406, 8, lineColor);
}

List<img.Point> _leftPage(num dx, num dy) {
  final top = _quadratic(
    img.Point(1010 + dx, 1274 + dy),
    img.Point(800 + dx, 1114 + dy),
    img.Point(520 + dx, 1159 + dy),
  );
  final bottom = _quadratic(
    img.Point(548 + dx, 1424 + dy),
    img.Point(800 + dx, 1409 + dy),
    img.Point(1010 + dx, 1506 + dy),
  );
  return <img.Point>[...top, ...bottom];
}

List<img.Point> _rightPage(num dx, num dy) {
  final top = _quadratic(
    img.Point(1038 + dx, 1274 + dy),
    img.Point(1248 + dx, 1114 + dy),
    img.Point(1528 + dx, 1159 + dy),
  );
  final bottom = _quadratic(
    img.Point(1500 + dx, 1424 + dy),
    img.Point(1248 + dx, 1409 + dy),
    img.Point(1038 + dx, 1506 + dy),
  );
  return <img.Point>[...top, ...bottom];
}

List<img.Point> _quadratic(img.Point p0, img.Point control, img.Point p1) {
  const steps = 28;
  final points = <img.Point>[];
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final u = 1 - t;
    points.add(
      img.Point(
        u * u * p0.x + 2 * u * t * control.x + t * t * p1.x,
        u * u * p0.y + 2 * u * t * control.y + t * t * p1.y,
      ),
    );
  }
  return points;
}

void _capsule(
  img.Image canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num radius,
  img.Color color,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  if (length == 0) {
    img.fillCircle(
      canvas,
      x: x1.round(),
      y: y1.round(),
      radius: radius.round(),
      color: color,
    );
    return;
  }
  final nx = -dy / length * radius;
  final ny = dx / length * radius;
  img.fillPolygon(
    canvas,
    vertices: <img.Point>[
      img.Point(x1 + nx, y1 + ny),
      img.Point(x2 + nx, y2 + ny),
      img.Point(x2 - nx, y2 - ny),
      img.Point(x1 - nx, y1 - ny),
    ],
    color: color,
  );
  img.fillCircle(
    canvas,
    x: x1.round(),
    y: y1.round(),
    radius: radius.round(),
    color: color,
  );
  img.fillCircle(
    canvas,
    x: x2.round(),
    y: y2.round(),
    radius: radius.round(),
    color: color,
  );
}
