import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

final img.ColorRgba8 _cream = img.ColorRgba8(0xF7, 0xF1, 0xE4, 0xFF);
final img.ColorRgba8 _mint = img.ColorRgba8(0xDC, 0xEB, 0xE5, 0xFF);
final img.ColorRgba8 _sand = img.ColorRgba8(0xF2, 0xDF, 0xBC, 0xFF);
final img.ColorRgba8 _teal = img.ColorRgba8(0x0F, 0x76, 0x6E, 0xFF);
final img.ColorRgba8 _tealDeep = img.ColorRgba8(0x0B, 0x5E, 0x55, 0xFF);
final img.ColorRgba8 _tealSlot = img.ColorRgba8(0x07, 0x3F, 0x3A, 0xFF);
final img.ColorRgba8 _tealSoft = img.ColorRgba8(0x8D, 0xBD, 0xB5, 0xFF);
final img.ColorRgba8 _tealFace = img.ColorRgba8(0x2A, 0x8F, 0x81, 0xFF);
final img.ColorRgba8 _paper = img.ColorRgba8(0xFF, 0xFB, 0xF2, 0xFF);
final img.ColorRgba8 _gold = img.ColorRgba8(0xF6, 0xBC, 0x45, 0xFF);
final img.ColorRgba8 _goldDeep = img.ColorRgba8(0xD9, 0x9A, 0x22, 0xFF);
final img.ColorRgba8 _goldLight = img.ColorRgba8(0xFF, 0xE3, 0xA0, 0xFF);
final img.ColorRgba8 _inkTeal = img.ColorRgba8(0x0B, 0x4F, 0x47, 0xFF);

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'صندوقي';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final img.Image full = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(full, color: _cream);
  _drawBackground(full);
  _drawSymbol(full, cx: 512, cy: 514, scale: 1.2);
  _save(full, 'assets/icon/app_icon.png');

  final img.Image foreground =
      img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, cx: 512, cy: 520, scale: 0.985);
  _save(foreground, 'assets/icon/app_icon_foreground.png');

  stdout.writeln(
    'Generated صندوقي icon for "$displayName" in style "$style" '
    '(deterministic, 1024x1024, opaque + adaptive foreground).',
  );
}

void _drawBackground(img.Image canvas) {
  img.fillCircle(
    canvas,
    x: 884,
    y: 128,
    radius: 300,
    color: _mint,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 70,
    y: 1010,
    radius: 290,
    color: _sand,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 128,
    y: 180,
    radius: 24,
    color: _gold,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 914,
    y: 856,
    radius: 26,
    color: _tealSoft,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 902,
    y: 782,
    radius: 12,
    color: _teal,
    antialias: true,
  );
}

void _drawSymbol(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double scale,
}) {
  double x(double local) => cx + local * scale;
  double y(double local) => cy + local * scale;
  double s(double local) => local * scale;

  _fillRoundedRect(
    canvas,
    left: x(-280),
    top: y(-170),
    right: x(280),
    bottom: y(300),
    radius: s(90),
    color: _teal,
  );
  _fillRoundedRect(
    canvas,
    left: x(-236),
    top: y(-124),
    right: x(236),
    bottom: y(256),
    radius: s(60),
    color: _tealDeep,
  );

  _fillPill(canvas,
      left: x(-184),
      right: x(-30),
      centerY: y(112),
      thickness: s(20),
      color: _tealFace);
  _fillPill(canvas,
      left: x(-184),
      right: x(-92),
      centerY: y(154),
      thickness: s(20),
      color: _tealFace);

  _fillRoundedRect(
    canvas,
    left: x(-140),
    top: y(-350),
    right: x(140),
    bottom: y(-58),
    radius: s(34),
    color: _paper,
  );

  _fillPill(canvas,
      left: x(-95),
      right: x(95),
      centerY: y(-300),
      thickness: s(22),
      color: _teal);
  _fillPill(canvas,
      left: x(-95),
      right: x(56),
      centerY: y(-256),
      thickness: s(20),
      color: _tealSoft);
  _fillPill(canvas,
      left: x(-95),
      right: x(26),
      centerY: y(-212),
      thickness: s(20),
      color: _tealSoft);
  img.fillCircle(
    canvas,
    x: x(82).round(),
    y: y(-212).round(),
    radius: s(15).round(),
    color: _goldDeep,
    antialias: true,
  );

  _fillRoundedRect(
    canvas,
    left: x(-144),
    top: y(-96),
    right: x(144),
    bottom: y(-46),
    radius: s(25),
    color: _tealSlot,
  );

  img.fillCircle(
    canvas,
    x: x(198).round(),
    y: y(202).round(),
    radius: s(114).round(),
    color: _goldDeep,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: x(198).round(),
    y: y(202).round(),
    radius: s(94).round(),
    color: _gold,
    antialias: true,
  );

  img.fillCircle(
    canvas,
    x: x(242).round(),
    y: y(128).round(),
    radius: s(13).round(),
    color: _goldLight,
    antialias: true,
  );

  final int stemLeft = x(189).round();
  final int stemTop = y(185).round();
  final int stemRight = x(207).round();
  final int stemBottom = y(228).round();
  _fillRoundedRect(
    canvas,
    left: stemLeft.toDouble(),
    top: stemTop.toDouble(),
    right: stemRight.toDouble(),
    bottom: stemBottom.toDouble(),
    radius: s(9),
    color: _inkTeal,
  );

  final int junctionX = x(198).round();
  final int junctionY = y(187).round();
  final int leftX = x(158).round();
  final int leftY = y(149).round();
  final int rightX = x(238).round();
  final int rightY = y(149).round();

  img.drawLine(
    canvas,
    x1: junctionX,
    y1: junctionY,
    x2: leftX,
    y2: leftY,
    color: _inkTeal,
    thickness: math.max(2, s(18)),
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: junctionX,
    y1: junctionY,
    x2: rightX,
    y2: rightY,
    color: _inkTeal,
    thickness: math.max(2, s(18)),
    antialias: true,
  );

  final int nodeRadius = math.max(2, s(15).round());
  img.fillCircle(canvas,
      x: leftX, y: leftY, radius: nodeRadius, color: _inkTeal, antialias: true);
  img.fillCircle(canvas,
      x: rightX,
      y: rightY,
      radius: nodeRadius,
      color: _inkTeal,
      antialias: true);
  img.fillCircle(canvas,
      x: junctionX,
      y: junctionY,
      radius: nodeRadius,
      color: _inkTeal,
      antialias: true);
  img.fillCircle(canvas,
      x: junctionX,
      y: y(224).round(),
      radius: nodeRadius,
      color: _inkTeal,
      antialias: true);
}

void _fillRoundedRect(
  img.Image canvas, {
  required double left,
  required double top,
  required double right,
  required double bottom,
  required double radius,
  required img.Color color,
}) {
  final int l = left.round();
  final int t = top.round();
  final int r = right.round();
  final int b = bottom.round();
  final int maxRadius = math.min((r - l) ~/ 2, (b - t) ~/ 2);
  final int rad = math.min(radius.round(), math.max(0, maxRadius));
  if (rad <= 0) {
    img.fillRect(canvas, x1: l, y1: t, x2: r, y2: b, color: color);
    return;
  }

  final int c1x = l + rad;
  final int c2x = r - rad;
  final int c1y = t + rad;
  final int c2y = b - rad;

  img.fillRect(canvas, x1: c1x, y1: t, x2: c2x, y2: b, color: color);
  img.fillRect(canvas, x1: l, y1: c1y, x2: r, y2: c2y, color: color);

  img.fillCircle(canvas,
      x: c1x, y: c1y, radius: rad, color: color, antialias: true);
  img.fillCircle(canvas,
      x: c2x, y: c1y, radius: rad, color: color, antialias: true);
  img.fillCircle(canvas,
      x: c1x, y: c2y, radius: rad, color: color, antialias: true);
  img.fillCircle(canvas,
      x: c2x, y: c2y, radius: rad, color: color, antialias: true);
}

void _fillPill(
  img.Image canvas, {
  required double left,
  required double right,
  required double centerY,
  required double thickness,
  required img.Color color,
}) {
  _fillRoundedRect(
    canvas,
    left: left,
    top: centerY - thickness / 2,
    right: right,
    bottom: centerY + thickness / 2,
    radius: thickness / 2,
    color: color,
  );
}

void _save(img.Image image, String path) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}
