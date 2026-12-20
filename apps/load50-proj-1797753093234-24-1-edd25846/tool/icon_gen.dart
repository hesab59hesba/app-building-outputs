import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Draws a unique Material 3 inspired launcher icon for the habit tracker.
///
/// Usage: dart run tool/icon_gen.dart <display name> <design style>
void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 24-1';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern';

  final variant = _stableHash('$name|$style');
  final outputDir = Directory('assets/icon')..createSync(recursive: true);

  final fullIcon = _renderIcon(includeBackground: true, variant: variant);
  final foreground =
      _renderIcon(includeBackground: false, variant: variant);

  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(fullIcon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" ($style).');
}

const int _size = 1024;

img.Image _renderIcon({required bool includeBackground, required int variant}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  if (includeBackground) {
    _paintBackground(image, variant);
  }
  _paintChecklistSymbol(image);
  return image;
}

void _paintBackground(img.Image image, int variant) {
  final shiftX = (variant % 25) - 12;
  final shiftY = ((variant ~/ 25) % 25) - 12;
  final top = _rgb(0x08564D);
  final bottom = _rgb(0x0D7B6B);

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final t = ((x + y) / (_size * 2 - 2)).clamp(0.0, 1.0);
      final color = _mix(top, bottom, t);
      image.setPixelRgba(
        x,
        y,
        (color.r * 255).round(),
        (color.g * 255).round(),
        (color.b * 255).round(),
        255,
      );
    }
  }

  final orbX = 846.0 + shiftX;
  final orbY = 142.0 + shiftY;
  _drawCircle(
    image,
    cx: orbX,
    cy: orbY,
    radius: 360,
    colorAt: (_, __) => _rgb(0x55C9B2, 0.26),
  );
  _drawCircle(
    image,
    cx: orbX,
    cy: orbY,
    radius: 244,
    colorAt: (_, __) => _rgb(0x9BE8D7, 0.10),
  );
  _drawRing(
    image,
    cx: 96.0 - shiftX,
    cy: 116.0 - shiftY,
    radius: 206,
    halfWidth: 26,
    colorAt: (_, __) => _rgb(0x9BE8D7, 0.10),
  );
  _drawCircle(
    image,
    cx: 104.0 - shiftX,
    cy: 962.0 - shiftY,
    radius: 364,
    colorAt: (_, __) => _rgb(0x033C35, 0.52),
  );
  _drawCircle(
    image,
    cx: 918.0 + shiftX,
    cy: 934.0 - shiftY,
    radius: 128,
    colorAt: (_, __) => _rgb(0x45BFA7, 0.22),
  );
}

void _paintChecklistSymbol(img.Image image) {
  const cardCx = 500.0;
  const cardCy = 546.0;
  const cardHalfW = 228.0;
  const cardHalfH = 266.0;
  const cardRadius = 84.0;
  const cream = _Rgba(1.0, 0.973, 0.914);
  const creamBottom = _Rgba(1.0, 0.949, 0.855);
  const darkInk = _Rgba(0.125, 0.290, 0.267);
  const mutedInk = _Rgba(0.718, 0.800, 0.769);
  const pendingRing = _Rgba(0.565, 0.667, 0.635);
  const lime = _Rgba(0.776, 0.941, 0.435);
  const tickInk = _Rgba(0.067, 0.243, 0.216);
  const badgeAmberTop = _Rgba(1.0, 0.792, 0.431);
  const badgeAmberBottom = _Rgba(1.0, 0.647, 0.278);

  // Soft layered shadow keeps the card legible on both icon layers.
  for (final layer in <List<double>>[
    <double>[16, 0.07],
    <double>[9, 0.09],
    <double>[3, 0.11],
  ]) {
    final spread = layer[0];
    _drawRoundBox(
      image,
      cx: cardCx,
      cy: cardCy + 18,
      halfW: cardHalfW + spread,
      halfH: cardHalfH + spread,
      radius: cardRadius + spread,
      colorAt: (_, __) => _rgba(0x00231E, layer[1]),
    );
  }
  _drawCircle(
    image,
    cx: 730,
    cy: 314,
    radius: 100,
    colorAt: (_, __) => _rgba(0x00231E, 0.18),
  );

  // Main card.
  _drawRoundBox(
    image,
    cx: cardCx,
    cy: cardCy,
    halfW: cardHalfW,
    halfH: cardHalfH,
    radius: cardRadius,
    colorAt: (x, y) {
      final t = ((y - (cardCy - cardHalfH)) / (cardHalfH * 2)).clamp(0.0, 1.0);
      return _mix(cream, creamBottom, t);
    },
  );

  // Three checklist rows: two checked, one waiting.
  const circleX = 366.0;
  const circleRadius = 38.0;
  const rows = <double>[410, 540, 670];
  const lineStarts = <double>[434, 434, 434];
  const lineEnds = <double>[672, 630, 588];

  for (var index = 0; index < rows.length; index++) {
    final y = rows[index];
    final checked = index < 2;

    if (checked) {
      _drawCircle(
        image,
        cx: circleX,
        cy: y,
        radius: circleRadius,
        colorAt: (_, __) => lime,
      );
      _drawCheck(
        image,
        cx: circleX,
        cy: y,
        scale: circleRadius,
        thickness: 10,
        color: tickInk,
      );
      _drawCapsule(
        image,
        ax: lineStarts[index],
        ay: y,
        bx: lineEnds[index],
        by: y,
        radius: 13,
        colorAt: (_, __) => darkInk,
      );
    } else {
      _drawRing(
        image,
        cx: circleX,
        cy: y,
        radius: circleRadius,
        halfWidth: 5,
        colorAt: (_, __) => pendingRing,
      );
      _drawCapsule(
        image,
        ax: lineStarts[index],
        ay: y,
        bx: lineEnds[index],
        by: y,
        radius: 13,
        colorAt: (_, __) => mutedInk,
      );
    }
  }

  // Amber completion badge overlapping the top-right corner.
  _drawCircle(
    image,
    cx: 730,
    cy: 298,
    radius: 94,
    colorAt: (_, __) => cream,
  );
  _drawCircle(
    image,
    cx: 730,
    cy: 298,
    radius: 82,
    colorAt: (x, y) {
      final t = (((x - 730) + (y - 298)) / 164).clamp(0.0, 1.0);
      return _mix(badgeAmberTop, badgeAmberBottom, t);
    },
  );
  _drawCheck(
    image,
    cx: 730,
    cy: 298,
    scale: 82,
    thickness: 18,
    color: const _Rgba(1.0, 0.976, 0.925),
  );
}

void _drawCheck(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required double thickness,
  required _Rgba color,
}) {
  final ax = cx - 0.44 * scale;
  final ay = cy + 0.02 * scale;
  final bx = cx - 0.12 * scale;
  final by = cy + 0.34 * scale;
  final dx = cx + 0.48 * scale;
  final dy = cy - 0.34 * scale;
  _drawCapsule(
    image,
    ax: ax,
    ay: ay,
    bx: bx,
    by: by,
    radius: thickness / 2,
    colorAt: (_, __) => color,
  );
  _drawCapsule(
    image,
    ax: bx,
    ay: by,
    bx: dx,
    by: dy,
    radius: thickness / 2,
    colorAt: (_, __) => color,
  );
}

void _drawRoundBox(
  img.Image image, {
  required double cx,
  required double cy,
  required double halfW,
  required double halfH,
  required double radius,
  required _ColorAt colorAt,
}) {
  final minX = math.max(0, (cx - halfW - 2).floor());
  final maxX = math.min(image.width - 1, (cx + halfW + 2).ceil());
  final minY = math.max(0, (cy - halfH - 2).floor());
  final maxY = math.min(image.height - 1, (cy + halfH + 2).ceil());

  for (var y = minY; y <= maxY; y++) {
    final py = y + 0.5;
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5;
      final qx = (px - cx).abs() - halfW + radius;
      final qy = (py - cy).abs() - halfH + radius;
      final outsideX = math.max(qx, 0.0);
      final outsideY = math.max(qy, 0.0);
      final distance = math.sqrt(outsideX * outsideX + outsideY * outsideY) +
          math.min(math.max(qx, qy), 0.0) -
          radius;
      final coverage = (0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) {
        _blend(image, x, y, colorAt(px, py), coverage);
      }
    }
  }
}

void _drawCircle(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required _ColorAt colorAt,
}) {
  final minX = math.max(0, (cx - radius - 2).floor());
  final maxX = math.min(image.width - 1, (cx + radius + 2).ceil());
  final minY = math.max(0, (cy - radius - 2).floor());
  final maxY = math.min(image.height - 1, (cy + radius + 2).ceil());

  for (var y = minY; y <= maxY; y++) {
    final dy = y + 0.5 - cy;
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final distance = math.sqrt(dx * dx + dy * dy) - radius;
      final coverage = (0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) {
        _blend(image, x, y, colorAt(x + 0.5, y + 0.5), coverage);
      }
    }
  }
}

void _drawRing(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double halfWidth,
  required _ColorAt colorAt,
}) {
  final outer = radius + halfWidth;
  final minX = math.max(0, (cx - outer - 2).floor());
  final maxX = math.min(image.width - 1, (cx + outer + 2).ceil());
  final minY = math.max(0, (cy - outer - 2).floor());
  final maxY = math.min(image.height - 1, (cy + outer + 2).ceil());

  for (var y = minY; y <= maxY; y++) {
    final dy = y + 0.5 - cy;
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final distance =
          (math.sqrt(dx * dx + dy * dy) - radius).abs() - halfWidth;
      final coverage = (0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) {
        _blend(image, x, y, colorAt(x + 0.5, y + 0.5), coverage);
      }
    }
  }
}

void _drawCapsule(
  img.Image image, {
  required double ax,
  required double ay,
  required double bx,
  required double by,
  required double radius,
  required _ColorAt colorAt,
}) {
  final minX = math.max(0, (math.min(ax, bx) - radius - 2).floor());
  final maxX =
      math.min(image.width - 1, (math.max(ax, bx) + radius + 2).ceil());
  final minY = math.max(0, (math.min(ay, by) - radius - 2).floor());
  final maxY =
      math.min(image.height - 1, (math.max(ay, by) + radius + 2).ceil());
  final abx = bx - ax;
  final aby = by - ay;
  final lengthSquared = abx * abx + aby * aby;

  for (var y = minY; y <= maxY; y++) {
    final py = y + 0.5 - ay;
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5 - ax;
      final projection = lengthSquared == 0
          ? 0.0
          : ((px * abx + py * aby) / lengthSquared).clamp(0.0, 1.0);
      final dx = px - abx * projection;
      final dy = py - aby * projection;
      final distance = math.sqrt(dx * dx + dy * dy) - radius;
      final coverage = (0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) {
        _blend(image, x, y, colorAt(x + 0.5, y + 0.5), coverage);
      }
    }
  }
}

void _blend(img.Image image, int x, int y, _Rgba source, double coverage) {
  final sourceAlpha = (source.a * coverage).clamp(0.0, 1.0);
  if (sourceAlpha <= 0) {
    return;
  }
  final destination = image.getPixel(x, y);
  final destinationAlpha = destination.a / 255.0;
  final outAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
  if (outAlpha <= 0.0001) {
    return;
  }
  final outR =
      (source.r * sourceAlpha + destination.r / 255.0 * destinationAlpha * (1 - sourceAlpha)) /
          outAlpha;
  final outG =
      (source.g * sourceAlpha + destination.g / 255.0 * destinationAlpha * (1 - sourceAlpha)) /
          outAlpha;
  final outB =
      (source.b * sourceAlpha + destination.b / 255.0 * destinationAlpha * (1 - sourceAlpha)) /
          outAlpha;
  image.setPixelRgba(
    x,
    y,
    (outR * 255).round().clamp(0, 255),
    (outG * 255).round().clamp(0, 255),
    (outB * 255).round().clamp(0, 255),
    (outAlpha * 255).round().clamp(0, 255),
  );
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

_Rgba _rgb(int hex, [double alpha = 1.0]) {
  return _rgba(hex, alpha);
}

_Rgba _rgba(int hex, double alpha) {
  return _Rgba(
    ((hex >> 16) & 0xFF) / 255.0,
    ((hex >> 8) & 0xFF) / 255.0,
    (hex & 0xFF) / 255.0,
    alpha,
  );
}

_Rgba _mix(_Rgba a, _Rgba b, double t) {
  return _Rgba(
    a.r + (b.r - a.r) * t,
    a.g + (b.g - a.g) * t,
    a.b + (b.b - a.b) * t,
    a.a + (b.a - a.a) * t,
  );
}

typedef _ColorAt = _Rgba Function(double x, double y);

class _Rgba {
  const _Rgba(this.r, this.g, this.b, [this.a = 1.0]);

  final double r;
  final double g;
  final double b;
  final double a;
}
