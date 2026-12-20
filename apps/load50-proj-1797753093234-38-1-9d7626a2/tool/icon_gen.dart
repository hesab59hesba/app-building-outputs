import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final seed = _stableHash('$name|$style');
  final accentRow = seed % 3;

  final background = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(background, color: _rgba(7, 94, 87));
  _circle(background, 842, 174, 336, _rgba(11, 117, 107));
  _circle(background, 142, 930, 308, _rgba(5, 74, 69));
  _circle(background, 512, 512, 392, _rgba(9, 104, 95));
  _drawSymbol(background, accentRow);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _drawSymbol(foreground, accentRow);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 9));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln('Generated launcher icon for $name ($style).');
}

void _drawSymbol(img.Image image, int accentRow) {
  final card = _rgba(244, 251, 248);
  final mint = _rgba(185, 231, 222);
  final teal = _rgba(0, 106, 96);
  final amber = _rgba(242, 169, 59);
  final amberDark = _rgba(178, 106, 0);
  final checkOnAmber = _rgba(56, 39, 7);
  final white = _rgba(255, 255, 255);

  img.fillRect(
    image,
    x1: 300,
    y1: 224,
    x2: 724,
    y2: 800,
    radius: 96,
    color: card,
  );
  img.fillRect(
    image,
    x1: 430,
    y1: 190,
    x2: 594,
    y2: 252,
    radius: 31,
    color: mint,
  );

  const rowCenters = [386, 512, 638];
  for (var row = 0; row < rowCenters.length; row++) {
    final centerY = rowCenters[row];
    final isAccent = row == accentRow;
    final circleColor = isAccent ? amber : teal;
    final barColor = isAccent ? amberDark : teal;
    final checkColor = isAccent ? checkOnAmber : white;

    _circle(image, 396, centerY, 38, circleColor);
    _check(image, 396, centerY, checkColor);

    img.fillRect(
      image,
      x1: 468,
      y1: centerY - 17,
      x2: 654,
      y2: centerY + 17,
      radius: 17,
      color: barColor,
    );
  }
}

void _check(img.Image image, int centerX, int centerY, img.Color color) {
  const thickness = 12;
  const cap = 6;
  final startX = centerX - 18;
  final startY = centerY;
  final midX = centerX - 5;
  final midY = centerY + 14;
  final endX = centerX + 20;
  final endY = centerY - 15;

  img.drawLine(
    image,
    x1: startX,
    y1: startY,
    x2: midX,
    y2: midY,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: midX,
    y1: midY,
    x2: endX,
    y2: endY,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  _circle(image, startX, startY, cap, color);
  _circle(image, midX, midY, cap, color);
  _circle(image, endX, endY, cap, color);
}

void _circle(img.Image image, int x, int y, int radius, img.Color color) {
  img.fillCircle(
    image,
    x: x,
    y: y,
    radius: radius,
    color: color,
    antialias: true,
  );
}

img.Color _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

int _stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}
