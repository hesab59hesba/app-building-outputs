import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final displayName =
      args.isNotEmpty && args[0].trim().isNotEmpty ? args[0].trim() : 'موجز';
  final style = args.length > 1 ? args[1].trim().toLowerCase() : 'signature';

  final palette = _paletteFor(style);

  final full = _render(palette: palette, background: true);
  final foreground = _render(palette: palette, background: false);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icon for "$displayName" (style: $style) at ${dir.path}',
  );
}

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
  });

  final img.ColorRgba8 top;
  final img.ColorRgba8 bottom;
  final img.ColorRgba8 accent;
}

_Palette _paletteFor(String style) {
  if (style.contains('warm')) {
    return _Palette(
      top: img.ColorRgba8(15, 61, 53, 255),
      bottom: img.ColorRgba8(42, 107, 90, 255),
      accent: img.ColorRgba8(224, 137, 62, 255),
    );
  }
  if (style.contains('calm')) {
    return _Palette(
      top: img.ColorRgba8(19, 56, 66, 255),
      bottom: img.ColorRgba8(38, 103, 108, 255),
      accent: img.ColorRgba8(217, 164, 65, 255),
    );
  }
  return _Palette(
    top: img.ColorRgba8(15, 61, 53, 255),
    bottom: img.ColorRgba8(35, 106, 91, 255),
    accent: img.ColorRgba8(208, 122, 51, 255),
  );
}

img.Image _render({required _Palette palette, required bool background}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  if (background) {
    _paintBackground(image, palette);
  }

  _paintDigestMark(image, palette);
  return image;
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final color = img.ColorRgba8(
      _mix(palette.top.r, palette.bottom.r, t),
      _mix(palette.top.g, palette.bottom.g, t),
      _mix(palette.top.b, palette.bottom.b, t),
      255,
    );
    img.fillRect(image, x1: 0, y1: y, x2: _size - 1, y2: y, color: color);
  }

  img.fillCircle(
    image,
    x: 120,
    y: 930,
    radius: 340,
    color: img.ColorRgba8(207, 232, 223, 20),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 890,
    y: 130,
    radius: 230,
    color: img.ColorRgba8(233, 169, 107, 18),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 880,
    y: 870,
    radius: 90,
    color: img.ColorRgba8(207, 232, 223, 16),
    antialias: true,
  );
}

void _paintDigestMark(img.Image image, _Palette palette) {
  final cream = img.ColorRgba8(255, 247, 232, 255);
  final mintPage = img.ColorRgba8(207, 232, 223, 255);
  final tealInk = img.ColorRgba8(31, 94, 82, 255);
  final softInk = img.ColorRgba8(121, 160, 149, 255);

  img.fillRect(
    image,
    x1: 236,
    y1: 252,
    x2: 724,
    y2: 796,
    radius: 84,
    color: img.ColorRgba8(8, 36, 31, 64),
  );

  img.fillRect(
    image,
    x1: 222,
    y1: 214,
    x2: 712,
    y2: 754,
    radius: 84,
    color: mintPage,
  );

  img.fillRect(
    image,
    x1: 286,
    y1: 272,
    x2: 772,
    y2: 808,
    radius: 84,
    color: cream,
  );

  _sparkle(image,
      cx: 650, cy: 392, outer: 58, inner: 20, color: palette.accent);
  _sparkle(image, cx: 574, cy: 454, outer: 20, inner: 7, color: palette.accent);

  img.fillRect(
    image,
    x1: 352,
    y1: 512,
    x2: 708,
    y2: 548,
    radius: 18,
    color: tealInk,
  );
  img.fillRect(
    image,
    x1: 418,
    y1: 582,
    x2: 708,
    y2: 618,
    radius: 18,
    color: softInk,
  );
  img.fillRect(
    image,
    x1: 478,
    y1: 652,
    x2: 708,
    y2: 688,
    radius: 18,
    color: softInk,
  );
  img.fillRect(
    image,
    x1: 570,
    y1: 722,
    x2: 708,
    y2: 758,
    radius: 18,
    color: palette.accent,
  );
}

void _sparkle(
  img.Image image, {
  required int cx,
  required int cy,
  required int outer,
  required int inner,
  required img.Color color,
}) {
  final vertices = <img.Point>[];
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + i * math.pi / 4;
    final radius = i.isEven ? outer : inner;
    vertices.add(
      img.Point(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      ),
    );
  }
  img.fillPolygon(image, vertices: vertices, color: color);
  img.fillCircle(image,
      x: cx, y: cy, radius: (inner * 0.55).round(), color: color);
}

int _mix(num a, num b, double t) {
  return (a + (b - a) * t).round().clamp(0, 255);
}
