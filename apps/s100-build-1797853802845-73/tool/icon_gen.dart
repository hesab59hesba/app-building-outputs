import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

const _Rgb _backgroundTop = _Rgb(0, 84, 72);
const _Rgb _backgroundBottom = _Rgb(0, 43, 37);
const _Rgb _cream = _Rgb(246, 250, 246);
const _Rgb _deepTeal = _Rgb(0, 46, 39);

const List<_Rgb> _accents = <_Rgb>[
  _Rgb(126, 232, 197),
  _Rgb(255, 190, 158),
  _Rgb(158, 211, 255),
  _Rgb(216, 194, 255),
];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1];
  final int seed = _stableHash('$name|${style.toLowerCase()}');
  final _Rgb accent = _accents[seed % _accents.length];

  final Directory outputDir = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image icon =
      _drawIcon(seed: seed, accent: accent, foreground: false);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final img.Image foreground =
      _drawIcon(seed: seed, accent: accent, foreground: true);
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated ${_canvasSize}x$_canvasSize icons for $name ($style) in ${outputDir.path}',
  );
}

img.Image _drawIcon({
  required int seed,
  required _Rgb accent,
  required bool foreground,
}) {
  final img.Image image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  if (foreground) {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
    _drawChecklist(
      image,
      seed: seed,
      accent: accent,
      width: 590,
      height: 554,
    );
    return image;
  }

  for (int y = 0; y < _canvasSize; y++) {
    final double t = y / (_canvasSize - 1);
    final _Rgb row = _lerp(_backgroundTop, _backgroundBottom, t);
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: img.ColorRgba8(row.r, row.g, row.b, 255),
    );
  }

  final int drift = (seed % 61) - 30;
  img.fillCircle(
    image,
    x: 852 + drift,
    y: 138,
    radius: 296,
    color: img.ColorRgba8(accent.r, accent.g, accent.b, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 108 - drift,
    y: 962,
    radius: 338,
    color: img.ColorRgba8(_cream.r, _cream.g, _cream.b, 12),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 700 - drift,
    y: 910,
    radius: 120,
    color: img.ColorRgba8(accent.r, accent.g, accent.b, 16),
    antialias: true,
  );

  _drawChecklist(
    image,
    seed: seed,
    accent: accent,
    width: 650,
    height: 610,
  );
  return image;
}

void _drawChecklist(
  img.Image image, {
  required int seed,
  required _Rgb accent,
  required int width,
  required int height,
}) {
  const int cx = _canvasSize ~/ 2;
  const int cy = _canvasSize ~/ 2;
  final int left = cx - width ~/ 2;
  final int top = cy - height ~/ 2;
  final double rowHeight = height / 3.0;
  final int boxSide = (width * 0.2).round().clamp(96, 136);
  final int boxRadius = (boxSide * 0.28).round();
  final int gap = (width * 0.085).round();
  final int barHeight = (rowHeight * 0.25).round().clamp(44, 58);
  final int barRadius = barHeight ~/ 2;
  final int checkThickness = (boxSide * 0.105).round().clamp(10, 18);
  final List<double> lengthFactors = <double>[
    1.0,
    0.86 - (seed % 5) * 0.012,
    0.72 - (seed % 7) * 0.009,
  ];

  for (int row = 0; row < 3; row++) {
    final int rowTop = top + (rowHeight * row).round();
    final int rowCenter = rowTop + (rowHeight / 2).round();
    final int boxTop = rowCenter - boxSide ~/ 2;
    final bool done = row < 2;

    if (done) {
      img.fillRect(
        image,
        x1: left,
        y1: boxTop,
        x2: left + boxSide,
        y2: boxTop + boxSide,
        radius: boxRadius,
        color: img.ColorRgba8(accent.r, accent.g, accent.b, 255),
      );
      _drawCheckMark(
        image,
        left: left,
        top: boxTop,
        side: boxSide,
        thickness: checkThickness,
      );
    } else {
      img.fillRect(
        image,
        x1: left,
        y1: boxTop,
        x2: left + boxSide,
        y2: boxTop + boxSide,
        radius: boxRadius,
        color: img.ColorRgba8(_cream.r, _cream.g, _cream.b, 56),
      );
    }

    final int barLeft = left + boxSide + gap;
    final int barRight =
        left + ((width * lengthFactors[row]).round()).clamp(0, width);
    final int barTop = rowCenter - barHeight ~/ 2;
    img.fillRect(
      image,
      x1: barLeft,
      y1: barTop,
      x2: barRight < barLeft + barHeight ? barLeft + barHeight : barRight,
      y2: barTop + barHeight,
      radius: barRadius,
      color: img.ColorRgba8(
        _cream.r,
        _cream.g,
        _cream.b,
        done ? 242 : 196,
      ),
    );
  }
}

void _drawCheckMark(
  img.Image image, {
  required int left,
  required int top,
  required int side,
  required int thickness,
}) {
  final int x1 = left + (side * 0.25).round();
  final int y1 = top + (side * 0.52).round();
  final int x2 = left + (side * 0.43).round();
  final int y2 = top + (side * 0.70).round();
  final int x3 = left + (side * 0.77).round();
  final int y3 = top + (side * 0.31).round();
  final img.Color color =
      img.ColorRgba8(_deepTeal.r, _deepTeal.g, _deepTeal.b, 255);
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
  );
  img.drawLine(
    image,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
  );
}

_Rgb _lerp(_Rgb a, _Rgb b, double t) {
  return _Rgb(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

int _stableHash(String value) {
  int hash = 0x811c9dc5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
