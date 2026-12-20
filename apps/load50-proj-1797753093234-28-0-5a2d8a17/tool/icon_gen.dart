import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 28-0';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';

  final spec = _IconSpec.fromSeed(_stableHash('$name|${style.toLowerCase()}'));

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final iconFile = File('${directory.path}/app_icon.png');
  final foregroundFile = File(
    '${directory.path}/app_icon_foreground.png',
  );

  iconFile.writeAsBytesSync(img.encodePng(_renderIcon(spec), level: 6));
  foregroundFile.writeAsBytesSync(
    img.encodePng(_renderForeground(spec), level: 6),
  );

  stdout.writeln(
    'Generated ${iconFile.path} for "$name" ($style style): '
    '1024x1024, opaque.',
  );
  stdout.writeln(
    'Generated ${foregroundFile.path}: 1024x1024, transparent, '
    'emblem inside the central 66% safe zone.',
  );
}

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

class _IconSpec {
  final int accent;
  final int shortBarEnd;
  final bool accentOnFirstRow;

  const _IconSpec({
    required this.accent,
    required this.shortBarEnd,
    required this.accentOnFirstRow,
  });

  factory _IconSpec.fromSeed(int seed) {
    const accents = <int>[0xFFFFD166, 0xFFFFC078, 0xFFFFB36B];
    return _IconSpec(
      accent: accents[seed % accents.length],
      shortBarEnd: 612 + ((seed >> 16) % 3) * 18,
      accentOnFirstRow: ((seed >> 8) & 1) == 0,
    );
  }
}

img.Color _rgba(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.Image _blankCanvas({required bool opaque}) {
  final image =
      img.Image(width: _canvasSize, height: _canvasSize, numChannels: 4);
  if (opaque) {
    img.fill(image, color: _rgba(0x006B57));
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }
  return image;
}

void _disc(img.Image image, int cx, int cy, int radius, img.Color color) {
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _pill(img.Image image, int x1, int y1, int x2, int y2, img.Color color) {
  img.fillRect(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    radius: (y2 - y1) / 2,
    color: color,
  );
}

void _stroke(
  img.Image image,
  List<int> start,
  List<int> end,
  int radius,
  img.Color color,
) {
  final dx = end[0] - start[0];
  final dy = end[1] - start[1];
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance * 2).ceil());

  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    _disc(
      image,
      (start[0] + dx * t).round(),
      (start[1] + dy * t).round(),
      radius,
      color,
    );
  }
}

void _checkMark(img.Image image, int cx, int cy, img.Color color) {
  const radius = 8;
  final points = <List<int>>[
    [cx - 22, cy + 1],
    [cx - 6, cy + 16],
    [cx + 24, cy - 17],
  ];

  for (var i = 0; i < points.length - 1; i++) {
    _stroke(image, points[i], points[i + 1], radius, color);
  }
}

void _drawEmblem(img.Image image, _IconSpec spec) {
  final cream = _rgba(0xF6FFF9);
  final ink = _rgba(0x053E33);
  final primary = _rgba(0x006B57);
  final muted = _rgba(0xB4D6CB);
  final accent = _rgba(spec.accent);

  _disc(image, 512, 524, 318, _rgba(0x00382D, 96));

  _disc(image, 512, 512, 318, cream);

  const rowCenters = <int>[392, 512, 632];

  for (var row = 0; row < 2; row++) {
    final cy = rowCenters[row];
    final useAccent = (row == 0 && spec.accentOnFirstRow) ||
        (row == 1 && !spec.accentOnFirstRow);
    final circleColor = useAccent ? accent : primary;
    final checkColor = useAccent ? ink : cream;

    _disc(image, 388, cy, 44, circleColor);
    _checkMark(image, 388, cy, checkColor);
    _pill(image, 462, cy - 25, 686, cy + 25, ink);
  }

  const todoY = 632;
  _disc(image, 388, todoY, 44, muted);
  _disc(image, 388, todoY, 29, cream);
  _pill(image, 462, todoY - 25, spec.shortBarEnd, todoY + 25, muted);
}

img.Image _renderIcon(_IconSpec spec) {
  final image = _blankCanvas(opaque: true);

  _disc(image, 870, 96, 430, _rgba(0x0A7862));
  _disc(image, 72, 946, 386, _rgba(0x004B3D));
  _disc(image, 512, 512, 354, _rgba(0x0C836B));

  _disc(image, 178, 188, 24, _rgba(spec.accent));
  _disc(image, 234, 146, 10, _rgba(0xF6FFF9));
  _disc(image, 884, 850, 18, _rgba(spec.accent));
  _disc(image, 836, 892, 8, _rgba(0xF6FFF9));

  _drawEmblem(image, spec);
  return image;
}

img.Image _renderForeground(_IconSpec spec) {
  final image = _blankCanvas(opaque: false);
  _drawEmblem(image, spec);
  return image;
}
