import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _canvasSize = 2048;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exit(64);
  }

  final displayName = args[0];
  final style = args[1];
  final seed = _stableHash('$displayName|$style');
  final foreground = style.toLowerCase().contains('foreground');
  final sweep = 214 + (seed % 18);
  final arcOffset = (seed >> 4) % 12;

  final directory = Directory('assets/icon')..createSync(recursive: true);

  final appIcon = _newCanvas(opaque: true);
  _drawBackground(appIcon, seed);
  _drawSymbol(appIcon, sweep: sweep, arcOffset: arcOffset, foreground: false);
  final appIconFinal = _finish(appIcon);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIconFinal, level: 9));

  final mark = _newCanvas(opaque: false);
  _drawSymbol(mark, sweep: sweep, arcOffset: arcOffset, foreground: true);
  final markFinal = _finish(mark);
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(markFinal, level: 9));

  stdout.writeln(
    'Generated ${_outputSize}x$_outputSize icons for "$displayName" '
    '(${foreground ? 'foreground' : 'adaptive style'}).',
  );
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final codeUnit in value.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _newCanvas({required bool opaque}) {
  final canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(
    canvas,
    color: opaque
        ? img.ColorRgba8(4, 54, 51, 255)
        : img.ColorRgba8(0, 0, 0, 0),
  );
  return canvas;
}

img.Image _finish(img.Image canvas) {
  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );
}

void _drawBackground(img.Image image, int seed) {
  const top = <int>[4, 51, 48];
  const bottom = <int>[13, 121, 108];

  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 1760 - (seed % 80),
    y: 250 + (seed % 60),
    radius: 560,
    color: img.ColorRgba8(50, 190, 168, 62),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 240 + (seed % 70),
    y: 1820 - (seed % 70),
    radius: 540,
    color: img.ColorRgba8(126, 235, 205, 44),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 300,
    y: 280,
    radius: 310,
    color: img.ColorRgba8(160, 255, 226, 22),
    antialias: true,
  );

  final dotColor = img.ColorRgba8(170, 255, 231, 42);
  for (var row = 0; row < 4; row++) {
    for (var column = 0; column < 4; column++) {
      img.fillCircle(
        image,
        x: 150 + column * 58,
        y: 1420 + row * 58,
        radius: 8,
        color: dotColor,
        antialias: true,
      );
    }
  }
}

void _drawSymbol(
  img.Image image, {
  required int sweep,
  required int arcOffset,
  required bool foreground,
}) {
  const centerX = 1024;
  const centerY = 1040;
  const ringRadius = 592;
  const ringThickness = 58;

  // Full tonal track behind the progress arc.
  _drawArc(
    image,
    cx: centerX,
    cy: centerY,
    radius: ringRadius,
    thickness: ringThickness,
    startDegrees: 0,
    sweepDegrees: 360,
    color: foreground
        ? img.ColorRgba8(45, 130, 118, 255)
        : img.ColorRgba8(37, 115, 105, 255),
    stepDegrees: 0.8,
  );

  final start = -90 + arcOffset.toDouble();
  final end = start + sweep.toDouble();
  _drawArc(
    image,
    cx: centerX,
    cy: centerY,
    radius: ringRadius,
    thickness: ringThickness,
    startDegrees: start,
    sweepDegrees: sweep.toDouble(),
    color: img.ColorRgba8(121, 238, 205, 255),
    stepDegrees: 0.8,
  );

  final endPoint = _pointOnCircle(centerX, centerY, ringRadius, end);
  img.fillCircle(
    image,
    x: endPoint.$1,
    y: endPoint.$2,
    radius: 46,
    color: img.ColorRgba8(215, 255, 114, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: endPoint.$1,
    y: endPoint.$2,
    radius: 19,
    color: img.ColorRgba8(246, 255, 231, 255),
    antialias: true,
  );

  // Soft layered shadow keeps the card grounded without looking glossy.
  for (var layer = 8; layer >= 1; layer--) {
    final spread = layer * 7;
    img.fillRect(
      image,
      x1: 614 - spread,
      y1: 684 - spread,
      x2: 1434 + spread,
      y2: 1498 + spread,
      radius: 168 + spread,
      color: img.ColorRgba8(0, 30, 27, 10 + (8 - layer) * 6),
    );
  }

  const cardLeft = 614;
  const cardRight = 1434;
  const cardTop = 650;
  const cardBottom = 1470;

  img.fillRect(
    image,
    x1: cardLeft,
    y1: cardTop,
    x2: cardRight,
    y2: cardBottom,
    radius: 152,
    color: img.ColorRgba8(244, 252, 248, 255),
  );

  // Header accent tab: three small pills suggest a simple daily ritual.
  img.fillRect(
    image,
    x1: 730,
    y1: 716,
    x2: 900,
    y2: 750,
    radius: 17,
    color: img.ColorRgba8(0, 121, 107, 255),
  );
  img.fillRect(
    image,
    x1: 922,
    y1: 716,
    x2: 1010,
    y2: 750,
    radius: 17,
    color: img.ColorRgba8(174, 222, 209, 255),
  );
  img.fillRect(
    image,
    x1: 1032,
    y1: 716,
    x2: 1182,
    y2: 750,
    radius: 17,
    color: img.ColorRgba8(210, 235, 226, 255),
  );

  const rowXs = 808;
  const rowOneY = 876;
  const rowTwoY = 1062;
  const rowThreeY = 1248;
  const circleRadius = 58;

  _drawCheckedRow(
    image,
    centerX: rowXs,
    centerY: rowOneY,
    radius: circleRadius,
    lineWidth: 322,
    lineY: rowOneY,
    done: true,
  );
  _drawCheckedRow(
    image,
    centerX: rowXs,
    centerY: rowTwoY,
    radius: circleRadius,
    lineWidth: 374,
    lineY: rowTwoY,
    done: true,
  );
  _drawCheckedRow(
    image,
    centerX: rowXs,
    centerY: rowThreeY,
    radius: circleRadius,
    lineWidth: 270,
    lineY: rowThreeY,
    done: false,
  );
}

void _drawCheckedRow(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radius,
  required int lineWidth,
  required int lineY,
  required bool done,
}) {
  const lineStart = 904;
  const lineHeight = 46;

  if (done) {
    img.fillCircle(
      image,
      x: centerX,
      y: centerY,
      radius: radius,
      color: img.ColorRgba8(0, 121, 107, 255),
      antialias: true,
    );
    _drawCheck(
      image,
      centerX: centerX,
      centerY: centerY + 2,
      size: 62,
      thickness: 22,
      color: img.ColorRgba8(247, 255, 251, 255),
    );
    img.fillRect(
      image,
      x1: lineStart,
      y1: lineY - lineHeight ~/ 2,
      x2: lineStart + lineWidth,
      y2: lineY + lineHeight ~/ 2,
      radius: lineHeight ~/ 2,
      color: img.ColorRgba8(76, 142, 131, 255),
    );
  } else {
    img.fillCircle(
      image,
      x: centerX,
      y: centerY,
      radius: radius + 4,
      color: img.ColorRgba8(112, 166, 155, 255),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: centerX,
      y: centerY,
      radius: radius - 17,
      color: img.ColorRgba8(244, 252, 248, 255),
      antialias: true,
    );
    img.fillRect(
      image,
      x1: lineStart,
      y1: lineY - lineHeight ~/ 2,
      x2: lineStart + lineWidth,
      y2: lineY + lineHeight ~/ 2,
      radius: lineHeight ~/ 2,
      color: img.ColorRgba8(176, 207, 198, 255),
    );
  }
}

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int size,
  required int thickness,
  required img.Color color,
}) {
  final startX = (centerX - size * 0.44).round();
  final startY = (centerY + size * 0.02).round();
  final middleX = (centerX - size * 0.12).round();
  final middleY = (centerY + size * 0.33).round();
  final endX = (centerX + size * 0.48).round();
  final endY = (centerY - size * 0.32).round();

  img.drawLine(
    image,
    x1: startX,
    y1: startY,
    x2: middleX,
    y2: middleY,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: middleX,
    y1: middleY,
    x2: endX,
    y2: endY,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final capRadius = (thickness / 2).round();
  img.fillCircle(
    image,
    x: startX,
    y: startY,
    radius: capRadius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: middleX,
    y: middleY,
    radius: capRadius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: endX,
    y: endY,
    radius: capRadius,
    color: color,
    antialias: true,
  );
}

void _drawArc(
  img.Image image, {
  required int cx,
  required int cy,
  required int radius,
  required int thickness,
  required double startDegrees,
  required double sweepDegrees,
  required img.Color color,
  required double stepDegrees,
}) {
  final stampRadius = (thickness / 2).round();
  final fullCircle = sweepDegrees.abs() >= 359.999;
  final steps = (sweepDegrees.abs() / stepDegrees).ceil();
  final count = fullCircle ? (360 / stepDegrees).ceil() : steps;

  for (var index = 0; index <= (fullCircle ? count - 1 : count); index++) {
    final degrees = startDegrees + index * stepDegrees;
    final point = _pointOnCircle(cx, cy, radius, degrees);
    img.fillCircle(
      image,
      x: point.$1,
      y: point.$2,
      radius: stampRadius,
      color: color,
      antialias: true,
    );
  }
}

(int, int) _pointOnCircle(int cx, int cy, int radius, double degrees) {
  final radians = degrees * math.pi / 180;
  return (
    (cx + radius * math.cos(radians)).round(),
    (cy + radius * math.sin(radians)).round(),
  );
}
