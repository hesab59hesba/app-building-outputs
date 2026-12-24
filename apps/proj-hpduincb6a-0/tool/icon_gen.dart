import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

final img.ColorRgba8 _accent = img.ColorRgba8(47, 111, 104, 255);
final img.ColorRgba8 _paper = img.ColorRgba8(247, 243, 236, 255);
final img.ColorRgba8 _ink = img.ColorRgba8(31, 29, 26, 255);
final img.ColorRgba8 _transparent = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'مصاريفي';
  final style = args.length > 1 ? args[1] : 'minimal';

  final opaque = _render(opaqueBackground: true);
  final foreground = _render(opaqueBackground: false);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'icon_gen: wrote app_icon.png and app_icon_foreground.png for '
    '"$name" ($style)',
  );
}

/// Draws a minimal daily-expense mark: a paper ledger with three entry rows
/// and a coin overlapping its lower-right corner. The whole symbol sits inside
/// the central 66% of the canvas so it stays safe under adaptive masks.
img.Image _render({required bool opaqueBackground}) {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(canvas, color: opaqueBackground ? _accent : _transparent);

  img.fillRect(
    canvas,
    x1: 246,
    y1: 228,
    x2: 670,
    y2: 748,
    radius: 72,
    color: _ink,
  );
  img.fillRect(
    canvas,
    x1: 264,
    y1: 246,
    x2: 652,
    y2: 730,
    radius: 56,
    color: _paper,
  );

  const rows = [(366, 592), (446, 548), (526, 566)];
  for (final row in rows) {
    final y = row.$1;
    final barEnd = row.$2;
    img.fillCircle(
      canvas,
      x: 340,
      y: y,
      radius: 20,
      color: _accent,
      antialias: true,
    );
    img.fillRect(
      canvas,
      x1: 384,
      y1: y - 16,
      x2: barEnd,
      y2: y + 16,
      radius: 16,
      color: _ink,
    );
  }

  img.fillCircle(
    canvas,
    x: 662,
    y: 680,
    radius: 116,
    color: _ink,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 662,
    y: 680,
    radius: 94,
    color: _paper,
    antialias: true,
  );
  img.fillRect(
    canvas,
    x1: 618,
    y1: 669,
    x2: 706,
    y2: 691,
    radius: 11,
    color: _accent,
  );
  img.fillRect(
    canvas,
    x1: 651,
    y1: 636,
    x2: 673,
    y2: 724,
    radius: 11,
    color: _accent,
  );

  return canvas;
}
