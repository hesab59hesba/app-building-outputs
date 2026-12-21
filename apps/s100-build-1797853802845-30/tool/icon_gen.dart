import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _center = 512;

final img.ColorRgba8 _deep = img.ColorRgba8(10, 76, 68, 255);
final img.ColorRgba8 _deepMid = img.ColorRgba8(15, 99, 87, 255);
final img.ColorRgba8 _deepInner = img.ColorRgba8(11, 83, 74, 255);
final img.ColorRgba8 _mint = img.ColorRgba8(155, 231, 209, 255);
final img.ColorRgba8 _mintSoft = img.ColorRgba8(92, 184, 164, 255);
final img.ColorRgba8 _cream = img.ColorRgba8(255, 247, 233, 255);
final img.ColorRgba8 _coral = img.ColorRgba8(255, 134, 103, 255);
final img.ColorRgba8 _bar = img.ColorRgba8(143, 193, 180, 255);
final img.ColorRgba8 _transparent = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final rotation = _stableHash('$name|$style') % 30;

  final full = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(full, color: _deep);
  _drawBackdrop(full);
  _drawSymbol(full, rotation);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _transparent);
  _drawSymbol(foreground, rotation);

  final output = Directory('assets/icon')..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote app_icon.png and app_icon_foreground.png');
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

void _drawBackdrop(img.Image image) {
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 486,
    color: _deepMid,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 402,
    color: _deepInner,
    antialias: true,
  );
}

void _drawSymbol(img.Image image, int rotation) {
  const ringRadius = 276;
  const dotRadius = 22;

  for (var i = 0; i < 30; i += 1) {
    final angle = -math.pi / 2 + (2 * math.pi * i) / 30;
    final x = (_center + math.cos(angle) * ringRadius).round();
    final y = (_center + math.sin(angle) * ringRadius).round();
    final index = (i + rotation) % 30;
    final color = index % 5 == 0 ? _coral : (index < 24 ? _mint : _mintSoft);
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: dotRadius,
      color: color,
      antialias: true,
    );
  }

  img.fillRect(
    image,
    x1: 362,
    y1: 360,
    x2: 662,
    y2: 688,
    radius: 58,
    color: img.ColorRgba8(6, 52, 46, 255),
  );
  img.fillRect(
    image,
    x1: 362,
    y1: 348,
    x2: 662,
    y2: 676,
    radius: 58,
    color: _cream,
  );

  const rowYs = <int>[420, 512, 604];
  for (var i = 0; i < rowYs.length; i += 1) {
    final y = rowYs[i];
    final circleColor = i == 2 ? _coral : _deep;
    final checkColor = i == 2 ? _cream : _mint;

    img.fillCircle(
      image,
      x: 430,
      y: y,
      radius: 24,
      color: circleColor,
      antialias: true,
    );
    _drawCheck(image, 430, y, checkColor);

    img.fillRect(
      image,
      x1: 474,
      y1: y - 11,
      x2: 606,
      y2: y + 11,
      radius: 11,
      color: _bar,
    );
  }
}

void _drawCheck(img.Image image, int x, int y, img.Color color) {
  img.drawLine(
    image,
    x1: x - 12,
    y1: y + 1,
    x2: x - 3,
    y2: y + 10,
    color: color,
    thickness: 13,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: x - 3,
    y1: y + 10,
    x2: x + 14,
    y2: y - 11,
    color: color,
    thickness: 13,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x - 12,
    y: y + 1,
    radius: 6,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x - 3,
    y: y + 10,
    radius: 6,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x + 14,
    y: y - 11,
    radius: 6,
    color: color,
    antialias: true,
  );
}
