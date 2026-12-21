import 'dart:io';

import 'package:image/image.dart' as img;

const int _tealDeep = 0xFF063B3A;
const int _teal = 0xFF0B6B65;
const int _tealBright = 0xFF108077;
const int _cardColor = 0xFFF6FFFC;
const int _trackColor = 0xFFBFE3DD;
const int _trackMuted = 0xFFD8EAE6;
const List<int> _accents = <int>[
  0xFFFF8A65,
  0xFFFFB74D,
  0xFFB39DDB,
  0xFFF48FB1,
];

void main(List<String> args) {
  final String name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 51';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _hash('$name|$style');
  final int accent = _accents[seed % _accents.length];
  final bool sharp = style.toLowerCase().contains('sharp');

  final background = img.Image(width: 1024, height: 1024);
  _paintBackground(background, accent);
  _paintChecklist(
    background,
    accent: accent,
    scale: 1.0,
    cornerFactor: sharp ? 0.55 : 1.0,
    withShadow: true,
    withHalo: false,
  );

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintChecklist(
    foreground,
    accent: accent,
    scale: 0.75,
    cornerFactor: sharp ? 0.55 : 1.0,
    withShadow: false,
    withHalo: true,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for $name ($style) in ${directory.path}.',
  );
}

void _paintBackground(img.Image canvas, int accent) {
  final top = _rgb(_tealDeep);
  final bottom = _rgb(_tealBright);
  for (var y = 0; y < canvas.height; y++) {
    final t = y / (canvas.height - 1);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: canvas.width - 1,
      y2: y,
      color: img.ColorRgb8(
        (top.r + (bottom.r - top.r) * t).round(),
        (top.g + (bottom.g - top.g) * t).round(),
        (top.b + (bottom.b - top.b) * t).round(),
      ),
    );
  }

  img.fillCircle(
    canvas,
    x: 856,
    y: 152,
    radius: 330,
    color: _rgba(accent, 42),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 138,
    y: 884,
    radius: 280,
    color: _rgba(0xFFFFFFFF, 18),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 164,
    y: 176,
    radius: 90,
    color: _rgba(0xFFFFFFFF, 14),
    antialias: true,
  );
}

void _paintChecklist(
  img.Image canvas, {
  required int accent,
  required double scale,
  required double cornerFactor,
  required bool withShadow,
  required bool withHalo,
}) {
  int t(int base) => (512 + (base - 512) * scale).round();
  int px(double value) => (value * scale).round().clamp(1, 4096);
  final radius = (96 * scale * cornerFactor).round();

  if (withHalo) {
    img.fillRect(
      canvas,
      x1: t(224),
      y1: t(204),
      x2: t(800),
      y2: t(820),
      radius: radius + px(10),
      color: _rgb(_tealDeep),
    );
  }
  if (withShadow) {
    img.fillRect(
      canvas,
      x1: t(240),
      y1: t(230),
      x2: t(800),
      y2: t(830),
      radius: radius,
      color: _rgba(0x000000, 55),
    );
  }

  img.fillRect(
    canvas,
    x1: t(232),
    y1: t(212),
    x2: t(792),
    y2: t(812),
    radius: radius,
    color: _rgb(_cardColor),
  );

  img.fillRect(
    canvas,
    x1: t(292),
    y1: t(276),
    x2: t(732),
    y2: t(296),
    radius: px(10),
    color: _rgb(_trackColor),
  );
  img.fillRect(
    canvas,
    x1: t(292),
    y1: t(276),
    x2: t(565),
    y2: t(296),
    radius: px(10),
    color: _rgb(accent),
  );

  final rows = <_ChecklistRow>[
    _ChecklistRow(
      top: 352,
      boxColor: accent,
      checked: true,
      barWidth: 270,
      barColor: _trackColor,
    ),
    _ChecklistRow(
      top: 462,
      boxColor: _teal,
      checked: true,
      barWidth: 310,
      barColor: _trackColor,
    ),
    _ChecklistRow(
      top: 572,
      boxColor: null,
      checked: false,
      barWidth: 230,
      barColor: _trackMuted,
    ),
  ];

  for (final row in rows) {
    final boxRadius = px(20);
    if (row.boxColor != null) {
      img.fillRect(
        canvas,
        x1: t(292),
        y1: t(row.top),
        x2: t(356),
        y2: t(row.top + 64),
        radius: boxRadius,
        color: _rgb(row.boxColor!),
      );
    } else {
      img.fillRect(
        canvas,
        x1: t(292),
        y1: t(row.top),
        x2: t(356),
        y2: t(row.top + 64),
        radius: boxRadius,
        color: _rgb(_teal),
      );
      img.fillRect(
        canvas,
        x1: t(301),
        y1: t(row.top + 9),
        x2: t(347),
        y2: t(row.top + 55),
        radius: px(13),
        color: _rgb(_cardColor),
      );
    }

    if (row.checked) {
      _drawCheck(
        canvas,
        x: t(292),
        y: t(row.top),
        scale: scale,
        color: _rgb(0xFFFFFF),
      );
    }

    img.fillRect(
      canvas,
      x1: t(380),
      y1: t(row.top + 19),
      x2: t(380 + row.barWidth),
      y2: t(row.top + 45),
      radius: px(13),
      color: _rgb(row.barColor),
    );
  }

  for (var i = 0; i < 5; i++) {
    final color = i == 0
        ? accent
        : i < 3
            ? _teal
            : _trackMuted;
    img.fillCircle(
      canvas,
      x: t(432 + i * 40),
      y: t(706),
      radius: px(11),
      color: _rgb(color),
      antialias: true,
    );
  }
}

void _drawCheck(
  img.Image canvas, {
  required int x,
  required int y,
  required double scale,
  required img.Color color,
}) {
  final points = <List<int>>[
    <int>[x + (18 * scale).round(), y + (34 * scale).round()],
    <int>[x + (29 * scale).round(), y + (45 * scale).round()],
    <int>[x + (49 * scale).round(), y + (21 * scale).round()],
  ];
  final thickness = (10 * scale).round().clamp(2, 40);

  for (var i = 0; i < points.length - 1; i++) {
    img.drawLine(
      canvas,
      x1: points[i][0],
      y1: points[i][1],
      x2: points[i + 1][0],
      y2: points[i + 1][1],
      color: color,
      thickness: thickness,
      antialias: true,
    );
  }
  for (final point in points) {
    img.fillCircle(
      canvas,
      x: point[0],
      y: point[1],
      radius: (thickness / 2).round(),
      color: color,
      antialias: true,
    );
  }
}

int _hash(String value) {
  var hash = 0;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgb8 _rgb(int hex) => img.ColorRgb8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
    );

img.ColorRgba8 _rgba(int hex, int alpha) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

class _ChecklistRow {
  const _ChecklistRow({
    required this.top,
    required this.boxColor,
    required this.checked,
    required this.barWidth,
    required this.barColor,
  });

  final int top;
  final int? boxColor;
  final bool checked;
  final int barWidth;
  final int barColor;
}
