import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.tonal,
    required this.accent,
    required this.card,
    required this.ink,
    required this.muted,
  });

  final int background;
  final int tonal;
  final int accent;
  final int card;
  final int ink;
  final int muted;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: 0x265B4A,
    tonal: 0x3B7D66,
    accent: 0xF2B84B,
    card: 0xF4FBF6,
    ink: 0x1D3D33,
    muted: 0x8DB9A7,
  ),
  _Palette(
    background: 0x1F5C5C,
    tonal: 0x347C79,
    accent: 0xF6A96B,
    card: 0xF3FAF9,
    ink: 0x173C3B,
    muted: 0x8FBAB7,
  ),
  _Palette(
    background: 0x2B5A3B,
    tonal: 0x447A54,
    accent: 0xF4C152,
    card: 0xF6FBF4,
    ink: 0x1E3A28,
    muted: 0x93B89E,
  ),
];

const int _canvas = 1024;

img.Color _color(int rgb, [int alpha = 255]) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

_Palette _paletteFor(String seedText) {
  final hash = seedText.codeUnits.fold<int>(
    7,
    (acc, unit) => (acc * 31 + unit) & 0x7FFFFFFF,
  );
  return _palettes[hash % _palettes.length];
}

void _roundRect(
  img.Image image,
  int x,
  int y,
  int width,
  int height,
  int radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: x,
    y1: y,
    x2: x + width - 1,
    y2: y + height - 1,
    radius: radius,
    color: color,
  );
}

void _stroke(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final radius = thickness ~/ 2;
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _drawSymbol(img.Image image, _Palette palette, {required bool opaque}) {
  final bg = _color(palette.background);
  final tonal = _color(palette.tonal);
  final accent = _color(palette.accent);
  final card = _color(palette.card);
  final ink = _color(palette.ink);
  final muted = _color(palette.muted);
  final white = _color(0xFFFFFF);

  if (opaque) {
    img.fill(image, color: bg);
    img.fillCircle(
      image,
      x: 862,
      y: 146,
      radius: 176,
      color: _color(0xFFFFFF, 16),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 128,
      y: 890,
      radius: 146,
      color: _color(0x000000, 24),
      antialias: true,
    );
  } else {
    img.fill(image, color: _color(0x000000, 0));
  }

  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 330,
    color: tonal,
    antialias: true,
  );

  _roundRect(image, 262, 212, 500, 600, 100, card);

  _roundRect(image, 432, 180, 160, 64, 32, accent);
  _roundRect(image, 468, 200, 88, 14, 7, _color(palette.ink, 120));

  const List<int> rowCenters = <int>[366, 492, 618];
  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    const cx = 362;
    final done = i < 2;

    if (done) {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 42,
        color: bg,
        antialias: true,
      );
      _stroke(image, cx - 20, cy + 1, cx - 5, cy + 16, 14, white);
      _stroke(image, cx - 5, cy + 16, cx + 22, cy - 16, 14, white);
    } else {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 42,
        color: muted,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 31,
        color: card,
        antialias: true,
      );
    }

    _roundRect(
      image,
      432,
      cy - 14,
      246,
      29,
      14,
      done ? ink : muted,
    );
  }

  _roundRect(image, 362, 712, 312, 26, 13, _color(palette.muted, 84));
  _roundRect(image, 362, 712, 198, 26, 13, accent);
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <displayName> <style>',
    );
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final palette = _paletteFor('$name|$style');

  final opaqueIcon = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  _drawSymbol(opaqueIcon, palette, opaque: true);

  final foregroundIcon = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  _drawSymbol(foregroundIcon, palette, opaque: false);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  final opaqueFile = File('${outputDir.path}/app_icon.png');
  final foregroundFile = File('${outputDir.path}/app_icon_foreground.png');
  opaqueFile.writeAsBytesSync(img.encodePng(opaqueIcon));
  foregroundFile.writeAsBytesSync(img.encodePng(foregroundIcon));

  stdout.writeln(
    'Generated ${opaqueFile.path} and ${foregroundFile.path} '
    'for "$name" ($style)',
  );
}
