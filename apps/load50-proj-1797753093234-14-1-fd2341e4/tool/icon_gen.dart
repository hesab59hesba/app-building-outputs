import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

// Material 3 tonal palette anchors used by the app.
final img.Color _indigo = img.ColorRgb8(76, 95, 213);
final img.Color _indigoLight = img.ColorRgb8(104, 122, 232);
final img.Color _indigoDeep = img.ColorRgb8(54, 71, 176);
final img.Color _card = img.ColorRgb8(247, 246, 255);
final img.Color _cardShade = img.ColorRgba8(18, 26, 82, 72);
final img.Color _green = img.ColorRgb8(46, 125, 91);
final img.Color _greenLight = img.ColorRgb8(127, 216, 174);
final img.Color _line = img.ColorRgb8(185, 192, 232);
final img.Color _white = img.ColorRgb8(255, 255, 255);
final img.Color _transparent = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Load 14-1';
  final style = args.length > 1 ? args[1] : 'modern';

  final full = _drawFullIcon();
  final foreground = _drawForegroundIcon();

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File(
    '${dir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icon for $displayName ($style).');
}

img.Image _drawFullIcon() {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: _indigo);

  // Soft tonal shapes for depth.
  img.fillCircle(
    image,
    x: 196,
    y: 150,
    radius: 430,
    color: _indigoLight,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 900,
    y: 930,
    radius: 430,
    color: _indigoDeep,
    antialias: true,
  );

  _drawClipboard(image, left: 212, top: 196, right: 812, bottom: 832);

  return image;
}

img.Image _drawForegroundIcon() {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: _transparent);

  // A rounded badge keeps the symbol legible on any adaptive background and
  // stays inside the central 66 percent safe zone.
  _roundRect(
    image,
    left: 188,
    top: 188,
    right: 836,
    bottom: 836,
    radius: 156,
    color: _indigo,
  );

  _drawClipboard(image, left: 286, top: 268, right: 738, bottom: 756);

  return image;
}

void _drawClipboard(
  img.Image image, {
  required int left,
  required int top,
  required int right,
  required int bottom,
}) {
  final width = right - left;
  final height = bottom - top;
  final radius = (width * 0.13).round();
  final rowCount = 3;
  final rowSpacing = (height * 0.255).round();
  final firstRowY = top + (height * 0.32).round();
  final checkRadius = (width * 0.096).round();
  final circleX = left + (width * 0.23).round();
  final barStart = left + (width * 0.385).round();
  final barMaxEnd = right - (width * 0.155).round();
  final barThickness = (height * 0.058).round();
  final checkStroke = (checkRadius * 0.34).clamp(5, 24).round();

  // Shadow under the card.
  _roundRect(
    image,
    left: left,
    top: top + (height * 0.025).round(),
    right: right,
    bottom: bottom + (height * 0.025).round(),
    radius: radius,
    color: _cardShade,
  );

  // Card body.
  _roundRect(
    image,
    left: left,
    top: top,
    right: right,
    bottom: bottom,
    radius: radius,
    color: _card,
  );

  // Clipboard clip at the top edge.
  final clipWidth = (width * 0.22).round();
  final clipHeight = (height * 0.115).round();
  final clipLeft = left + ((width - clipWidth) / 2).round();
  final clipTop = top - (clipHeight * 0.55).round();
  _roundRect(
    image,
    left: clipLeft,
    top: clipTop,
    right: clipLeft + clipWidth,
    bottom: clipTop + clipHeight,
    radius: (clipHeight / 2).round(),
    color: _green,
  );
  _roundRect(
    image,
    left: clipLeft + (clipWidth * 0.22).round(),
    top: clipTop + (clipHeight * 0.3).round(),
    right: clipLeft + (clipWidth * 0.78).round(),
    bottom: clipTop + (clipHeight * 0.62).round(),
    radius: (clipHeight * 0.16).round(),
    color: _greenLight,
  );

  // Checklist rows: a completed check and a rounded task line.
  final barEnds = [1.0, 0.88, 0.72];
  for (var i = 0; i < rowCount; i++) {
    final centerY = firstRowY + rowSpacing * i;
    _drawCheck(
      image,
      centerX: circleX,
      centerY: centerY,
      radius: checkRadius,
      stroke: checkStroke,
    );

    final barEnd = barStart + ((barMaxEnd - barStart) * barEnds[i]).round();
    _roundRect(
      image,
      left: barStart,
      top: centerY - (barThickness ~/ 2),
      right: barEnd,
      bottom: centerY + (barThickness ~/ 2),
      radius: barThickness ~/ 2,
      color: _line,
    );
  }
}

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radius,
  required int stroke,
}) {
  img.fillCircle(
    image,
    x: centerX,
    y: centerY,
    radius: radius,
    color: _green,
    antialias: true,
  );

  final ax = centerX - (radius * 0.46).round();
  final ay = centerY + (radius * 0.02).round();
  final bx = centerX - (radius * 0.12).round();
  final by = centerY + (radius * 0.34).round();
  final cx = centerX + (radius * 0.48).round();
  final cy = centerY - (radius * 0.32).round();

  img.drawLine(
    image,
    x1: ax,
    y1: ay,
    x2: bx,
    y2: by,
    color: _white,
    thickness: stroke,
  );
  img.drawLine(
    image,
    x1: bx,
    y1: by,
    x2: cx,
    y2: cy,
    color: _white,
    thickness: stroke,
  );

  // Round caps and joint for a friendly, modern check.
  final capRadius = stroke ~/ 2;
  for (final point in [(ax, ay), (bx, by), (cx, cy)]) {
    img.fillCircle(
      image,
      x: point.$1,
      y: point.$2,
      radius: capRadius,
      color: _white,
    );
  }
}

void _roundRect(
  img.Image image, {
  required int left,
  required int top,
  required int right,
  required int bottom,
  required int radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: color,
  );
}
