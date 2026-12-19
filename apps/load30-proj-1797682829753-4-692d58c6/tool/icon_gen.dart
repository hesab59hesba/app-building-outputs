import 'dart:io';

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _scale = 2;
const int _canvasSize = _finalSize * _scale;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.blobLight,
    required this.blobDark,
    required this.accent,
  });

  final img.Color bgTop;
  final img.Color bgMid;
  final img.Color bgBottom;
  final img.Color blobLight;
  final img.Color blobDark;
  final img.Color accent;

  static final img.Color card = img.ColorRgba8(0xF5, 0xFB, 0xF8, 0xFF);
  static final img.Color done = img.ColorRgba8(0x00, 0x79, 0x6B, 0xFF);
  static final img.Color pillDone = img.ColorRgba8(0x8F, 0xD3, 0xC7, 0xFF);
  static final img.Color pillOpen = img.ColorRgba8(0xCD, 0xE4, 0xDF, 0xFF);
  static final img.Color openStroke = img.ColorRgba8(0x5D, 0x91, 0x88, 0xFF);
}

img.Color _rgb(int r, int g, int b) => img.ColorRgba8(r, g, b, 0xFF);

img.Color _lerpColor(img.Color a, img.Color b, double t) {
  int mix(int x, int y) => (x + (y - x) * t).round().clamp(0, 255);
  return img.ColorRgba8(
    mix(a.r.toInt(), b.r.toInt()),
    mix(a.g.toInt(), b.g.toInt()),
    mix(a.b.toInt(), b.b.toInt()),
    0xFF,
  );
}

_Palette _paletteFor(String name, String style) {
  int seed = 7;
  for (final int unit in name.codeUnits) {
    seed = (seed * 31 + unit) & 0x7FFFFFFF;
  }
  final List<img.Color> accents = <img.Color>[
    img.ColorRgba8(0xFF, 0x8A, 0x65, 0xFF),
    img.ColorRgba8(0xFF, 0xB7, 0x4D, 0xFF),
    img.ColorRgba8(0xF4, 0x8F, 0xB1, 0xFF),
  ];
  final img.Color accent = accents[seed % accents.length];
  final String styleText = style.toLowerCase();

  if (styleText.contains('dark') || styleText.contains('bold')) {
    return _Palette(
      bgTop: _rgb(0x00, 0x69, 0x5F),
      bgMid: _rgb(0x00, 0x56, 0x4E),
      bgBottom: _rgb(0x00, 0x3C, 0x36),
      blobLight: _rgb(0x0C, 0x80, 0x75),
      blobDark: _rgb(0x00, 0x2F, 0x2A),
      accent: accent,
    );
  }
  if (styleText.contains('light') || styleText.contains('calm')) {
    return _Palette(
      bgTop: _rgb(0x1F, 0xA8, 0x98),
      bgMid: _rgb(0x00, 0x89, 0x7B),
      bgBottom: _rgb(0x00, 0x69, 0x5C),
      blobLight: _rgb(0x45, 0xBF, 0xB0),
      blobDark: _rgb(0x00, 0x55, 0x4B),
      accent: accent,
    );
  }
  return _Palette(
    bgTop: _rgb(0x0E, 0x96, 0x87),
    bgMid: _rgb(0x00, 0x79, 0x6B),
    bgBottom: _rgb(0x00, 0x55, 0x4B),
    blobLight: _rgb(0x22, 0xA8, 0x99),
    blobDark: _rgb(0x00, 0x45, 0x3E),
    accent: accent,
  );
}

img.Image _paintBackground(_Palette palette) {
  final img.Image canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  for (int y = 0; y < _canvasSize; y++) {
    final double t = y / (_canvasSize - 1);
    final img.Color row = t < 0.55
        ? _lerpColor(palette.bgTop, palette.bgMid, t / 0.55)
        : _lerpColor(palette.bgMid, palette.bgBottom, (t - 0.55) / 0.45);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: row,
    );
  }
  img.fillCircle(
    canvas,
    x: (_canvasSize * 0.80).round(),
    y: (_canvasSize * 0.16).round(),
    radius: (_canvasSize * 0.34).round(),
    color: palette.blobLight,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: (_canvasSize * 0.14).round(),
    y: (_canvasSize * 0.88).round(),
    radius: (_canvasSize * 0.31).round(),
    color: palette.blobDark,
    antialias: true,
  );
  return canvas;
}

void _stroke(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required double width,
  required img.Color color,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: width,
    antialias: true,
  );
  final int cap = (width / 2).round();
  img.fillCircle(canvas, x: x1, y: y1, radius: cap, color: color, antialias: true);
  img.fillCircle(canvas, x: x2, y: y2, radius: cap, color: color, antialias: true);
}

/// Draws a rounded checklist card with two completed rows and one open row.
/// Geometry is described in a 1024 design space and scaled up for supersampling.
void _paintSymbol(img.Image canvas, _Palette palette) {
  int px(num value) => ((_finalSize / 2 + value) * _scale).round();
  int py(num value) => ((_finalSize / 2 + value) * _scale).round();
  int sz(num value) => (value * _scale).round();

  img.fillRect(
    canvas,
    x1: px(-240),
    y1: py(-282),
    x2: px(240),
    y2: py(282),
    radius: sz(116),
    color: _Palette.card,
  );

  img.fillCircle(
    canvas,
    x: px(232),
    y: py(-250),
    radius: sz(74),
    color: palette.accent,
    antialias: true,
  );

  const List<List<double>> rows = <List<double>>[
    <double>[-140, 150, 1],
    <double>[0, 176, 1],
    <double>[140, 114, 0],
  ];

  for (final List<double> row in rows) {
    final double y = row[0];
    final double pillEnd = row[1];
    final bool done = row[2] == 1;
    const double circleX = -128;

    img.fillRect(
      canvas,
      x1: px(-50),
      y1: py(y - 22),
      x2: px(pillEnd),
      y2: py(y + 22),
      radius: sz(22),
      color: done ? _Palette.pillDone : _Palette.pillOpen,
    );

    if (done) {
      img.fillCircle(
        canvas,
        x: px(circleX),
        y: py(y),
        radius: sz(48),
        color: _Palette.done,
        antialias: true,
      );
      const double stroke = 14;
      _stroke(
        canvas,
        x1: px(circleX - 21),
        y1: py(y + 1),
        x2: px(circleX - 6),
        y2: py(y + 17),
        width: stroke * _scale,
        color: _Palette.card,
      );
      _stroke(
        canvas,
        x1: px(circleX - 6),
        y1: py(y + 17),
        x2: px(circleX + 22),
        y2: py(y - 14),
        width: stroke * _scale,
        color: _Palette.card,
      );
    } else {
      img.fillCircle(
        canvas,
        x: px(circleX),
        y: py(y),
        radius: sz(48),
        color: _Palette.openStroke,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: px(circleX),
        y: py(y),
        radius: sz(36),
        color: _Palette.card,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: px(circleX),
        y: py(y),
        radius: sz(9),
        color: _Palette.openStroke,
        antialias: true,
      );
    }
  }
}

img.Image _downsample(img.Image hiRes) {
  return img.copyResize(
    hiRes,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final img.Image iconHi = _paintBackground(palette);
  _paintSymbol(iconHi, palette);
  final img.Image icon = _downsample(iconHi);

  final img.Image foregroundHi = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  _paintSymbol(foregroundHi, palette);
  final img.Image foreground = _downsample(foregroundHi);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);

  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" ($style) in ${output.path}');
}
