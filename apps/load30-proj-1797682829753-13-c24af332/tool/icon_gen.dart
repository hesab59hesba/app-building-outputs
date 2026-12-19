import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const List<List<int>> _accentPalette = <List<int>>[
  <int>[95, 211, 165],
  <int>[242, 182, 91],
  <int>[127, 196, 240],
  <int>[229, 143, 122],
];

int _stableHash(String input) {
  int hash = 0x811C9DC5;
  for (final int code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

int _clampColor(int value) => value < 0 ? 0 : (value > 255 ? 255 : value);

void main(List<String> args) {
  final String name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load Test 13';
  final String style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'Modern';

  final int seed = _stableHash('$name|$style');
  final int shift = (seed & 0xFF) % 11 - 5;
  final List<int> accentRgb = _accentPalette[seed % _accentPalette.length];
  final img.Color accent = img.ColorRgba8(
    accentRgb[0],
    accentRgb[1],
    accentRgb[2],
    255,
  );

  final img.Image background = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _paintBackground(background, shift, accentRgb);

  _drawChecklist(background, scale: 1.0, accent: accent, withShadow: true);

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(foreground, scale: 0.92, accent: accent, withShadow: false);

  final Directory outputDir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated app icons for "$name" ($style) in ${outputDir.path}',
  );
}

void _paintBackground(img.Image image, int shift, List<int> accentRgb) {
  final double baseR = _clampColor(10 + shift).toDouble();
  final double baseG = _clampColor(55 + shift).toDouble();
  final double baseB = _clampColor(47 + shift).toDouble();
  final List<List<double>> glows = <List<double>>[
    <double>[150, 120, 780, 0.88, 36, 122, 102],
    <double>[
      910,
      950,
      640,
      0.22,
      accentRgb[0].toDouble(),
      accentRgb[1].toDouble(),
      accentRgb[2].toDouble()
    ],
    <double>[
      930,
      90,
      430,
      0.16,
      accentRgb[0].toDouble(),
      accentRgb[1].toDouble(),
      accentRgb[2].toDouble()
    ],
  ];

  for (final img.Pixel pixel in image) {
    double r = baseR;
    double g = baseG;
    double b = baseB;
    for (final List<double> glow in glows) {
      final double dx = pixel.x - glow[0];
      final double dy = pixel.y - glow[1];
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double t = 1 - distance / glow[2];
      if (t > 0) {
        final double smooth = t * t * (3 - 2 * t);
        final double weight = smooth * glow[3];
        r += (glow[4] - r) * weight;
        g += (glow[5] - g) * weight;
        b += (glow[6] - b) * weight;
      }
    }
    pixel.r = r.round().clamp(0, 255);
    pixel.g = g.round().clamp(0, 255);
    pixel.b = b.round().clamp(0, 255);
    pixel.a = 255;
  }
}

void _drawChecklist(
  img.Image image, {
  required double scale,
  required img.Color accent,
  required bool withShadow,
}) {
  int p(int value) => (512 + (value - 512) * scale).round();
  int r(int value) => (value * scale).round();

  final img.Color cream = img.ColorRgba8(243, 251, 246, 255);
  final img.Color ink = img.ColorRgba8(20, 64, 52, 255);
  final img.Color muted = img.ColorRgba8(124, 167, 150, 255);
  final img.Color green = img.ColorRgba8(47, 156, 116, 255);
  final img.Color ring = img.ColorRgba8(196, 226, 212, 255);
  final img.Color barMuted = img.ColorRgba8(184, 214, 200, 255);
  final img.Color track = img.ColorRgba8(215, 236, 225, 255);

  if (withShadow) {
    img.fillRect(
      image,
      x1: p(226),
      y1: p(222),
      x2: p(820),
      y2: p(840),
      radius: r(84),
      color: img.ColorRgba8(0, 0, 0, 46),
    );
  }

  img.fillRect(
    image,
    x1: p(214),
    y1: p(196),
    x2: p(810),
    y2: p(824),
    radius: r(84),
    color: cream,
  );

  img.fillRect(
    image,
    x1: p(390),
    y1: p(270),
    x2: p(652),
    y2: p(300),
    radius: r(15),
    color: ink,
  );
  img.fillRect(
    image,
    x1: p(390),
    y1: p(316),
    x2: p(528),
    y2: p(334),
    radius: r(9),
    color: muted,
  );

  img.fillCircle(
    image,
    x: p(744),
    y: p(291),
    radius: r(28),
    color: accent,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: p(744),
    y: p(291),
    radius: r(11),
    color: cream,
    antialias: true,
  );

  const List<int> rows = <int>[450, 575, 700];
  const List<int> barEnds = <int>[704, 648, 684];
  for (int i = 0; i < rows.length; i++) {
    final int cy = rows[i];
    final bool checked = i < 2;
    if (checked) {
      img.fillCircle(
        image,
        x: p(330),
        y: p(cy),
        radius: r(44),
        color: green,
        antialias: true,
      );
      _drawCheck(image, cx: p(330), cy: p(cy), scale: scale, color: cream);
    } else {
      img.fillCircle(
        image,
        x: p(330),
        y: p(cy),
        radius: r(44),
        color: ring,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: p(330),
        y: p(cy),
        radius: r(30),
        color: cream,
        antialias: true,
      );
    }
    img.fillRect(
      image,
      x1: p(408),
      y1: p(cy - 16),
      x2: p(barEnds[i]),
      y2: p(cy + 16),
      radius: r(16),
      color: checked ? ink : barMuted,
    );
  }

  img.fillRect(
    image,
    x1: p(300),
    y1: p(778),
    x2: p(724),
    y2: p(794),
    radius: r(8),
    color: track,
  );
  img.fillRect(
    image,
    x1: p(300),
    y1: p(778),
    x2: p(556),
    y2: p(794),
    radius: r(8),
    color: accent,
  );
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required img.Color color,
}) {
  final int ax = cx - (19 * scale).round();
  final int ay = cy - (1 * scale).round();
  final int bx = cx - (5 * scale).round();
  final int by = cy + (16 * scale).round();
  final int dx = cx + (22 * scale).round();
  final int dy = cy - (18 * scale).round();
  final int thickness = (15 * scale).round();
  final int cap = (thickness / 2).round();

  img.drawLine(
    image,
    x1: ax,
    y1: ay,
    x2: bx,
    y2: by,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: bx,
    y1: by,
    x2: dx,
    y2: dy,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.fillCircle(image,
      x: ax, y: ay, radius: cap, color: color, antialias: true);
  img.fillCircle(image,
      x: bx, y: by, radius: cap, color: color, antialias: true);
  img.fillCircle(image,
      x: dx, y: dy, radius: cap, color: color, antialias: true);
}
