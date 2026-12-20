import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;
const double _center = 512;
const double _ringRadius = 260;
const int _ringStroke = 30;

final img.ColorRgba8 _background = img.ColorRgba8(14, 63, 53, 255);
final img.ColorRgba8 _halo = img.ColorRgba8(20, 80, 68, 255);
final img.ColorRgba8 _disc = img.ColorRgba8(18, 72, 61, 255);
final img.ColorRgba8 _ring = img.ColorRgba8(244, 251, 248, 255);
final img.ColorRgba8 _mint = img.ColorRgba8(143, 224, 191, 255);
final img.ColorRgba8 _transparent = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Daily Habits';
  final String style = args.length > 1 ? args[1] : 'Modern';

  final Directory outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);

  final img.Image full = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(full, color: _background);
  img.fillCircle(
    full,
    x: _center.round(),
    y: _center.round(),
    radius: 460,
    color: _halo,
    antialias: true,
  );
  img.fillCircle(
    full,
    x: _center.round(),
    y: _center.round(),
    radius: 330,
    color: _disc,
    antialias: true,
  );
  _drawHabitMark(full);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));

  final img.Image foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(foreground, color: _transparent);
  img.fillCircle(
    foreground,
    x: _center.round(),
    y: _center.round(),
    radius: 330,
    color: _disc,
    antialias: true,
  );
  _drawHabitMark(foreground);
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icon for "$name" in the $style style.');
}

void _drawHabitMark(img.Image image) {
  const double gapCenter = -math.pi / 3;
  const double gapHalf = 23 * math.pi / 180;
  const double startAngle = gapCenter + gapHalf;
  const double sweep = 2 * math.pi - gapHalf * 2;

  const int arcSteps = 700;
  for (int step = 0; step <= arcSteps; step++) {
    final double angle = startAngle + sweep * (step / arcSteps);
    final int x = (_center + _ringRadius * math.cos(angle)).round();
    final int y = (_center + _ringRadius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: _ringStroke,
      color: _ring,
      antialias: true,
    );
  }

  final int dotX = (_center + _ringRadius * math.cos(gapCenter)).round();
  final int dotY = (_center + _ringRadius * math.sin(gapCenter)).round();
  img.fillCircle(
    image,
    x: dotX,
    y: dotY,
    radius: 23,
    color: _mint,
    antialias: true,
  );

  _strokeSegment(image, 384, 516, 474, 604, 32, _mint);
  _strokeSegment(image, 474, 604, 656, 404, 32, _mint);
}

void _strokeSegment(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  final int dx = x2 - x1;
  final int dy = y2 - y1;
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(1, (length / 2).ceil());
  for (int step = 0; step <= steps; step++) {
    final double t = step / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
