import 'dart:io';

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _scale = 2;
const int _canvasSize = _finalSize * _scale;

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Load 43-1';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final _Palette palette = _paletteFor(displayName, style);
  final double cornerFactor =
      style.toLowerCase().contains('sharp') ? 0.18 : 0.24;

  final Directory outputDir = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image opaqueCanvas = _render(
    palette: palette,
    foreground: false,
    cornerFactor: cornerFactor,
  );
  final img.Image foregroundCanvas = _render(
    palette: palette,
    foreground: true,
    cornerFactor: cornerFactor,
  );

  final img.Image icon = img.copyResize(
    opaqueCanvas,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
  final img.Image foreground = img.copyResize(
    foregroundCanvas,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );

  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated habit checklist icon for "$displayName" ($style).',
  );
}

_Palette _paletteFor(String name, String style) {
  final String key = '${name.toLowerCase()}|${style.toLowerCase()}';
  var hash = 17;
  for (final int unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final List<_Palette> palettes = <_Palette>[
    _Palette(
      background: img.ColorRgba8(18, 63, 49, 255),
      backgroundTone: img.ColorRgba8(29, 87, 68, 255),
      backgroundAccent: img.ColorRgba8(233, 133, 99, 42),
      shadow: img.ColorRgba8(9, 38, 29, 255),
      card: img.ColorRgba8(248, 244, 234, 255),
      primary: img.ColorRgba8(47, 107, 84, 255),
      accent: img.ColorRgba8(232, 116, 88, 255),
      muted: img.ColorRgba8(183, 201, 190, 255),
      check: img.ColorRgba8(253, 250, 243, 255),
    ),
    _Palette(
      background: img.ColorRgba8(23, 54, 72, 255),
      backgroundTone: img.ColorRgba8(34, 79, 102, 255),
      backgroundAccent: img.ColorRgba8(244, 176, 92, 46),
      shadow: img.ColorRgba8(12, 31, 43, 255),
      card: img.ColorRgba8(247, 245, 237, 255),
      primary: img.ColorRgba8(42, 100, 108, 255),
      accent: img.ColorRgba8(232, 132, 76, 255),
      muted: img.ColorRgba8(181, 198, 203, 255),
      check: img.ColorRgba8(253, 250, 243, 255),
    ),
  ];
  return palettes[hash % palettes.length];
}

img.Image _render({
  required _Palette palette,
  required bool foreground,
  required double cornerFactor,
}) {
  final img.Image canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  int s(num value) => (value * _scale).round();

  if (foreground) {
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    img.fill(canvas, color: palette.background);
    img.fillCircle(
      canvas,
      x: s(872),
      y: s(122),
      radius: s(360),
      color: palette.backgroundTone,
    );
    img.fillCircle(
      canvas,
      x: s(138),
      y: s(900),
      radius: s(300),
      color: palette.backgroundAccent,
    );
  }

  final double cardSize = foreground ? 470 : 590;
  final double left = 512 - cardSize / 2;
  final double top = 512 - cardSize / 2;
  final double right = left + cardSize;
  final double bottom = top + cardSize;
  final double radius = cardSize * cornerFactor;

  if (!foreground) {
    img.fillRect(
      canvas,
      x1: s(left),
      y1: s(top + 16),
      x2: s(right),
      y2: s(bottom + 16),
      radius: s(radius),
      color: palette.shadow,
    );
  }

  img.fillRect(
    canvas,
    x1: s(left),
    y1: s(top),
    x2: s(right),
    y2: s(bottom),
    radius: s(radius),
    color: palette.card,
  );

  final double rowSpacing = cardSize * 0.235;
  final double circleRadius = cardSize * 0.096;
  final double circleX = left + cardSize * 0.18;
  final double lineLeft = circleX + circleRadius + cardSize * 0.072;
  final double lineRight = right - cardSize * 0.11;
  final double lineHeight = cardSize * 0.076;
  final double stroke = cardSize * 0.03;

  for (var row = 0; row < 3; row++) {
    final double centerY = 512 + (row - 1) * rowSpacing;
    final bool completed = row < 2;

    if (completed) {
      img.fillCircle(
        canvas,
        x: s(circleX),
        y: s(centerY),
        radius: s(circleRadius),
        color: palette.accent,
      );
      _drawCheck(
        canvas,
        centerX: s(circleX),
        centerY: s(centerY),
        radius: s(circleRadius),
        thickness: s(stroke),
        color: palette.check,
      );
    } else {
      img.fillCircle(
        canvas,
        x: s(circleX),
        y: s(centerY),
        radius: s(circleRadius),
        color: palette.primary,
      );
      img.fillCircle(
        canvas,
        x: s(circleX),
        y: s(centerY),
        radius: s(circleRadius - stroke * 0.78),
        color: palette.card,
      );
    }

    final img.Color lineColor = completed ? palette.primary : palette.muted;
    img.fillRect(
      canvas,
      x1: s(lineLeft),
      y1: s(centerY - lineHeight / 2),
      x2: s(lineRight),
      y2: s(centerY + lineHeight / 2),
      radius: s(lineHeight / 2),
      color: lineColor,
    );
  }

  return canvas;
}

void _drawCheck(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required int radius,
  required int thickness,
  required img.Color color,
}) {
  final int x1 = centerX - (radius * 0.4).round();
  final int y1 = centerY + (radius * 0.02).round();
  final int x2 = centerX - (radius * 0.08).round();
  final int y2 = centerY + (radius * 0.33).round();
  final int x3 = centerX + (radius * 0.45).round();
  final int y3 = centerY - (radius * 0.32).round();

  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
  );
  img.drawLine(
    canvas,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
  );

  final int capRadius = (thickness / 2).round();
  img.fillCircle(canvas, x: x1, y: y1, radius: capRadius, color: color);
  img.fillCircle(canvas, x: x2, y: y2, radius: capRadius, color: color);
  img.fillCircle(canvas, x: x3, y: y3, radius: capRadius, color: color);
}

class _Palette {
  _Palette({
    required this.background,
    required this.backgroundTone,
    required this.backgroundAccent,
    required this.shadow,
    required this.card,
    required this.primary,
    required this.accent,
    required this.muted,
    required this.check,
  });

  final img.Color background;
  final img.Color backgroundTone;
  final img.Color backgroundAccent;
  final img.Color shadow;
  final img.Color card;
  final img.Color primary;
  final img.Color accent;
  final img.Color muted;
  final img.Color check;
}
