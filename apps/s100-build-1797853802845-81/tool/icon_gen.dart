import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 81';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableSeed(name, style);
  final double sparkleRotation = ((seed % 7) - 3) * 0.045;

  final img.Image icon = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _drawBackground(icon, seed);
  _drawSymbol(icon, sparkleRotation);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _drawSymbol(foreground, sparkleRotation);

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    '${output.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated Stress 81 launcher icons for "$name" ($style).');
}

int _stableSeed(String name, String style) {
  int hash = 17;
  for (final int unit in '$name|$style'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgba(int r, int g, int b, int a) => img.ColorRgba8(r, g, b, a);

void _drawBackground(img.Image canvas, int seed) {
  final int shift = seed % 37;

  img.fill(canvas, color: _rgba(71, 68, 207, 255));
  img.fillCircle(
    canvas,
    x: 895 + shift ~/ 3,
    y: 905 - shift ~/ 2,
    radius: 530,
    color: _rgba(96, 92, 235, 255),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 74 + shift ~/ 2,
    y: 62 + shift ~/ 3,
    radius: 390,
    color: _rgba(55, 51, 174, 255),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 140 + shift ~/ 2,
    y: 862 - shift ~/ 2,
    radius: 28,
    color: _rgba(255, 181, 46, 255),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 892 - shift ~/ 2,
    y: 136 + shift ~/ 2,
    radius: 22,
    color: _rgba(66, 211, 174, 255),
    antialias: true,
  );
}

void _drawSymbol(img.Image canvas, double sparkleRotation) {
  final img.Color shadow = _rgba(23, 18, 92, 92);
  final img.Color card = _rgba(251, 250, 255, 255);
  final img.Color doneGreen = _rgba(11, 143, 110, 255);
  final img.Color checkWhite = _rgba(255, 255, 255, 255);
  final img.Color pendingRing = _rgba(201, 199, 242, 255);
  final img.Color textStrong = _rgba(44, 42, 120, 255);
  final img.Color textMuted = _rgba(196, 194, 232, 255);

  const int cardLeft = 276;
  const int cardTop = 248;
  const int cardRight = 748;
  const int cardBottom = 760;
  const int cardRadius = 86;
  const List<int> rowCenters = <int>[360, 504, 648];

  img.fillRect(
    canvas,
    x1: cardLeft,
    y1: cardTop + 16,
    x2: cardRight,
    y2: cardBottom + 16,
    radius: cardRadius,
    color: shadow,
  );
  img.fillRect(
    canvas,
    x1: cardLeft,
    y1: cardTop,
    x2: cardRight,
    y2: cardBottom,
    radius: cardRadius,
    color: card,
  );

  for (int row = 0; row < rowCenters.length; row++) {
    final int centerY = rowCenters[row];
    final bool done = row < 2;
    const int circleX = 334;
    const int circleRadius = 38;

    if (done) {
      img.fillCircle(
        canvas,
        x: circleX,
        y: centerY,
        radius: circleRadius,
        color: doneGreen,
        antialias: true,
      );
      img.drawLine(
        canvas,
        x1: circleX - 19,
        y1: centerY + 1,
        x2: circleX - 5,
        y2: centerY + 15,
        color: checkWhite,
        thickness: 13,
        antialias: true,
      );
      img.drawLine(
        canvas,
        x1: circleX - 5,
        y1: centerY + 15,
        x2: circleX + 21,
        y2: centerY - 14,
        color: checkWhite,
        thickness: 13,
        antialias: true,
      );
    } else {
      img.fillCircle(
        canvas,
        x: circleX,
        y: centerY,
        radius: circleRadius,
        color: pendingRing,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: circleX,
        y: centerY,
        radius: 28,
        color: card,
        antialias: true,
      );
    }

    final int lineRight = done ? 700 : 652;
    img.fillRect(
      canvas,
      x1: 392,
      y1: centerY - 16,
      x2: lineRight,
      y2: centerY + 16,
      radius: 16,
      color: done ? textStrong : textMuted,
    );
  }

  const double sparkleX = 734;
  const double sparkleY = 284;
  const double outerRadius = 46;
  const double innerRadius = 14;

  img.fillPolygon(
    canvas,
    vertices: _sparkleVertices(
      sparkleX + 4,
      sparkleY + 7,
      outerRadius,
      innerRadius,
      sparkleRotation,
    ),
    color: _rgba(30, 24, 110, 76),
  );
  img.fillPolygon(
    canvas,
    vertices: _sparkleVertices(
      sparkleX,
      sparkleY,
      outerRadius,
      innerRadius,
      sparkleRotation,
    ),
    color: _rgba(255, 181, 46, 255),
  );
  img.fillCircle(
    canvas,
    x: sparkleX.round(),
    y: sparkleY.round(),
    radius: 7,
    color: _rgba(255, 232, 170, 255),
    antialias: true,
  );
}

List<img.Point> _sparkleVertices(
  double centerX,
  double centerY,
  double outerRadius,
  double innerRadius,
  double rotation,
) {
  final List<img.Point> vertices = <img.Point>[];
  for (int index = 0; index < 8; index++) {
    final double radius = index.isEven ? outerRadius : innerRadius;
    final double angle = rotation - math.pi / 2 + index * math.pi / 4;
    vertices.add(
      img.Point(
        centerX + math.cos(angle) * radius,
        centerY + math.sin(angle) * radius,
      ),
    );
  }
  return vertices;
}
