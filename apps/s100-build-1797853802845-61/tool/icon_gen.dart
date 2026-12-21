import 'dart:io';

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _supersample = 2;

int _p(num value) => (value * _supersample).round();

void _roundedRect(
  img.Image image, {
  required num x1,
  required num y1,
  required num x2,
  required num y2,
  required num radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: _p(x1),
    y1: _p(y1),
    x2: _p(x2),
    y2: _p(y2),
    radius: _p(radius),
    color: color,
  );
}

void _circle(
  img.Image image, {
  required num x,
  required num y,
  required num radius,
  required img.Color color,
}) {
  img.fillCircle(
    image,
    x: _p(x),
    y: _p(y),
    radius: _p(radius),
    color: color,
    antialias: true,
  );
}

void _line(
  img.Image image, {
  required num x1,
  required num y1,
  required num x2,
  required num y2,
  required num thickness,
  required img.Color color,
}) {
  img.drawLine(
    image,
    x1: _p(x1),
    y1: _p(y1),
    x2: _p(x2),
    y2: _p(y2),
    color: color,
    thickness: thickness * _supersample,
    antialias: true,
  );
  _circle(image, x: x1, y: y1, radius: thickness / 2, color: color);
  _circle(image, x: x2, y: y2, radius: thickness / 2, color: color);
}

img.Color _accentFor(String style) {
  final s = style.toLowerCase();
  if (s.contains('cool') || s.contains('blue') || s.contains('calm')) {
    return img.ColorRgb8(0x8F, 0xD3, 0xE8);
  }
  if (s.contains('rose') || s.contains('coral') || s.contains('expressive')) {
    return img.ColorRgb8(0xF0, 0x8E, 0x7A);
  }
  return img.ColorRgb8(0xE9, 0xA9, 0x3F);
}

void _paintBackground(img.Image image, img.Color accent) {
  const top = [0x24, 0x50, 0x3F];
  const bottom = [0x46, 0x86, 0x6E];
  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: img.ColorRgb8(r, g, b),
    );
  }

  _circle(
    image,
    x: 110,
    y: 70,
    radius: 290,
    color: img.ColorRgba8(255, 255, 255, 16),
  );
  _circle(
    image,
    x: 940,
    y: 960,
    radius: 310,
    color: img.ColorRgba8(255, 255, 255, 12),
  );
  _circle(image, x: 892, y: 136, radius: 44, color: accent);
  _circle(
    image,
    x: 124,
    y: 892,
    radius: 22,
    color: img.ColorRgba8(0xF5, 0xF8, 0xF2, 110),
  );
}

void _paintCheckmark(
  img.Image image, {
  required num cx,
  required num cy,
  required img.Color color,
}) {
  _line(
    image,
    x1: cx - 25,
    y1: cy + 2,
    x2: cx - 6,
    y2: cy + 21,
    thickness: 15,
    color: color,
  );
  _line(
    image,
    x1: cx - 6,
    y1: cy + 21,
    x2: cx + 28,
    y2: cy - 20,
    thickness: 15,
    color: color,
  );
}

void _paintRow(
  img.Image image, {
  required num cy,
  required bool done,
  required num barEnd,
  required img.Color accent,
  required img.Color barDone,
  required img.Color barTodo,
  required img.Color circleTodo,
  required img.Color circleTodoInner,
  required img.Color check,
}) {
  const cx = 328.0;
  if (done) {
    _circle(image, x: cx, y: cy, radius: 52, color: accent);
    _paintCheckmark(image, cx: cx, cy: cy, color: check);
    _roundedRect(
      image,
      x1: 420,
      y1: cy - 16,
      x2: barEnd,
      y2: cy + 16,
      radius: 16,
      color: barDone,
    );
  } else {
    _circle(image, x: cx, y: cy, radius: 52, color: circleTodo);
    _circle(image, x: cx, y: cy, radius: 36, color: circleTodoInner);
    _roundedRect(
      image,
      x1: 420,
      y1: cy - 16,
      x2: barEnd,
      y2: cy + 16,
      radius: 16,
      color: barTodo,
    );
  }
}

img.Image _renderMark(
    {required bool withBackground, required img.Color accent}) {
  final image = withBackground
      ? img.Image(
          width: _finalSize * _supersample,
          height: _finalSize * _supersample,
          numChannels: 3,
        )
      : img.Image(
          width: _finalSize * _supersample,
          height: _finalSize * _supersample,
          numChannels: 4,
        );

  final cream = img.ColorRgb8(0xF5, 0xF8, 0xF2);
  final check = img.ColorRgb8(0x1E, 0x44, 0x38);
  final barDone = img.ColorRgb8(0x8F, 0xB3, 0xA2);
  final barTodo = img.ColorRgb8(0xCB, 0xDC, 0xD2);
  final circleTodo = img.ColorRgb8(0xC7, 0xD9, 0xCC);
  final circleTodoInner = img.ColorRgb8(0xE7, 0xF0, 0xE9);

  if (withBackground) {
    _paintBackground(image, accent);
    _roundedRect(
      image,
      x1: 212,
      y1: 236,
      x2: 812,
      y2: 836,
      radius: 132,
      color: img.ColorRgba8(0x08, 0x22, 0x1A, 90),
    );
  }

  _roundedRect(
    image,
    x1: 212,
    y1: 212,
    x2: 812,
    y2: 812,
    radius: 132,
    color: cream,
  );

  _paintRow(
    image,
    cy: 342,
    done: true,
    barEnd: 744,
    accent: accent,
    barDone: barDone,
    barTodo: barTodo,
    circleTodo: circleTodo,
    circleTodoInner: circleTodoInner,
    check: check,
  );
  _paintRow(
    image,
    cy: 512,
    done: true,
    barEnd: 744,
    accent: accent,
    barDone: barDone,
    barTodo: barTodo,
    circleTodo: circleTodo,
    circleTodoInner: circleTodoInner,
    check: check,
  );
  _paintRow(
    image,
    cy: 682,
    done: false,
    barEnd: 628,
    accent: accent,
    barDone: barDone,
    barTodo: barTodo,
    circleTodo: circleTodo,
    circleTodoInner: circleTodoInner,
    check: check,
  );

  return img.copyResize(
    image,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.linear,
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 61';
  final style = args.length > 1 ? args[1] : 'modern';
  final accent = _accentFor(style);

  final full = _renderMark(withBackground: true, accent: accent);
  final foreground = _renderMark(withBackground: false, accent: accent);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" ($style).');
}
