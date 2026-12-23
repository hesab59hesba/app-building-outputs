// Generates the launcher icon for this habit tracker.
//
// Usage: dart run tool/icon_gen.dart <display name> <design style>
//
// Draws a Material 3 inspired checklist card: a warm white rounded card with
// two completed rows and one open row, finished with an amber check badge.
// The same name and style always produce the same icon.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _design = 1024;
const int _supersample = 2;
const int _canvas = _design * _supersample;

class _Palette {
  const _Palette({
    required this.background,
    required this.card,
    required this.ink,
    required this.primary,
    required this.mutedLine,
    required this.ring,
    required this.badge,
    required this.onBadge,
  });

  final int background;
  final int card;
  final int ink;
  final int primary;
  final int mutedLine;
  final int ring;
  final int badge;
  final int onBadge;
}

// Tonal variations of the app's teal primary. One is picked deterministically
// from the name and style so each app gets a distinct but on-brand icon.
const List<_Palette> _palettes = [
  _Palette(
    background: 0xFF0F7C66,
    card: 0xFFFFFBF2,
    ink: 0xFF1D3A34,
    primary: 0xFF0E7C66,
    mutedLine: 0xFFC4D7D1,
    ring: 0xFF9FBDB4,
    badge: 0xFFF2B441,
    onBadge: 0xFF2B1D02,
  ),
  _Palette(
    background: 0xFF0B6E7A,
    card: 0xFFFFFAF1,
    ink: 0xFF18343A,
    primary: 0xFF0B6E7A,
    mutedLine: 0xFFC0D5D9,
    ring: 0xFF9ABAC0,
    badge: 0xFFF0A93B,
    onBadge: 0xFF2C1B00,
  ),
  _Palette(
    background: 0xFF137A52,
    card: 0xFFFFFBF1,
    ink: 0xFF1B372B,
    primary: 0xFF12764F,
    mutedLine: 0xFFC2D7CC,
    ring: 0xFF9CBEAE,
    badge: 0xFFF3B34A,
    onBadge: 0xFF2C1D02,
  ),
  _Palette(
    background: 0xFF1C6B5A,
    card: 0xFFFFFBF3,
    ink: 0xFF1F362F,
    primary: 0xFF1C6B5A,
    mutedLine: 0xFFC5D5CF,
    ring: 0xFFA2BAB2,
    badge: 0xFFEFB64B,
    onBadge: 0xFF2B1D02,
  ),
];

img.Color _rgba(int argb, [int alpha = 255]) => img.ColorRgba8(
      (argb >> 16) & 0xFF,
      (argb >> 8) & 0xFF,
      argb & 0xFF,
      alpha,
    );

img.Color _white(double alpha) => img.ColorRgba8(255, 255, 255, alpha.round());
img.Color _black(double alpha) => img.ColorRgba8(0, 0, 0, alpha.round());

/// Stable FNV-1a hash so output never depends on runtime seeds.
int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

class _Pen {
  _Pen(this.image, {required this.unit, required this.center});

  final img.Image image;

  /// Canvas pixels per design unit (design space is 1024 wide).
  final double unit;
  final int center;

  int x(double value) => (center + (value - 512) * unit).round();
  int y(double value) => (center + (value - 512) * unit).round();
  int radius(double value) => (value * unit).round();
  int thickness(double value) => (value * unit).round();

  void roundedRect(
    double left,
    double top,
    double right,
    double bottom,
    double corner,
    img.Color color,
  ) {
    img.fillRect(
      image,
      x1: x(left),
      y1: y(top),
      x2: x(right),
      y2: y(bottom),
      radius: radius(corner),
      color: color,
      alphaBlend: true,
    );
  }

  void circle(double cx, double cy, double r, img.Color color,
      {bool smooth = true}) {
    img.fillCircle(
      image,
      x: x(cx),
      y: y(cy),
      radius: radius(r),
      color: color,
      antialias: smooth,
    );
  }

  void glow(double cx, double cy, double r, img.Color soft, int steps) {
    for (var i = 0; i < steps; i++) {
      final t = i / (steps - 1);
      final rr = r * (1 - 0.55 * t);
      img.fillCircle(
        image,
        x: x(cx),
        y: y(cy),
        radius: radius(rr),
        color: soft,
        antialias: true,
      );
    }
  }

  void stroke(double x1, double y1, double x2, double y2, double width,
      img.Color color) {
    final ax = x(x1), ay = y(y1);
    final bx = x(x2), by = y(y2);
    final dx = (bx - ax).toDouble();
    final dy = (by - ay).toDouble();
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;

    final half = width * unit / 2;
    final nx = -dy / length * half;
    final ny = dx / length * half;

    // A solid quad plus round caps avoids seams between rasterized lines.
    img.fillPolygon(
      image,
      vertices: [
        img.Point(ax + nx, ay + ny),
        img.Point(bx + nx, by + ny),
        img.Point(bx - nx, by - ny),
        img.Point(ax - nx, ay - ny),
      ],
      color: color,
    );
    img.fillCircle(
      image,
      x: ax,
      y: ay,
      radius: half.round(),
      color: color,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: bx,
      y: by,
      radius: half.round(),
      color: color,
      antialias: true,
    );
  }

  void checkMark(double cx, double cy, double size, double width,
      img.Color color) {
    final a = (cx - size * 0.46, cy + size * 0.04);
    final b = (cx - size * 0.10, cy + size * 0.40);
    final c = (cx + size * 0.50, cy - size * 0.38);
    stroke(a.$1, a.$2, b.$1, b.$2, width, color);
    stroke(b.$1, b.$2, c.$1, c.$2, width, color);
  }
}

void _drawBackdrop(_Pen pen, _Palette palette, int hash) {
  img.fill(pen.image, color: _rgba(palette.background));

  // Soft tonal shapes keep the flat background lively without adding noise.
  final drift = (hash % 5 - 2) * 16.0;
  pen.glow(880 + drift, 96, 470, _white(0.06), 6);
  pen.glow(110, 950 - drift, 520, _black(0.07), 6);

  // A faint oversized rounded square echoes the card silhouette.
  pen.roundedRect(560 + drift, 610, 1040, 1090, 180, _white(0.08));
}

void _drawSymbol(_Pen pen, _Palette palette, {required bool withShadow}) {
  // Checklist card.
  if (withShadow) {
    pen.roundedRect(236, 226, 792, 820, 120, _black(0.22));
  }
  pen.roundedRect(230, 202, 790, 794, 118, _rgba(palette.card));

  // A thin tonal strip at the top of the card hints at today's date header.
  pen.roundedRect(300, 262, 420, 286, 12, _rgba(palette.ring, 150));

  // Row 1: completed.
  const rowOne = 362.0;
  pen.circle(356, rowOne, 54, _rgba(palette.primary));
  pen.checkMark(356, rowOne, 58, 17, _white(255));
  pen.roundedRect(452, rowOne - 16, 694, rowOne + 16, 16, _rgba(palette.ink));

  // Row 2: completed.
  const rowTwo = 512.0;
  pen.circle(356, rowTwo, 54, _rgba(palette.primary));
  pen.checkMark(356, rowTwo, 58, 17, _white(255));
  pen.roundedRect(452, rowTwo - 16, 656, rowTwo + 16, 16, _rgba(palette.ink));

  // Row 3: still open.
  const rowThree = 662.0;
  pen.circle(356, rowThree, 54, _rgba(palette.card));
  pen.circle(356, rowThree, 54, _rgba(palette.ring));
  pen.circle(356, rowThree, 40, _rgba(palette.card));
  pen.roundedRect(
      452, rowThree - 16, 612, rowThree + 16, 16, _rgba(palette.mutedLine));

  // Amber check badge overlapping the card's lower right corner.
  pen.circle(742, 752, 96, _rgba(palette.card));
  pen.circle(742, 752, 84, _rgba(palette.badge));
  pen.checkMark(742, 752, 82, 21, _rgba(palette.onBadge));
}

img.Image _render({
  required String name,
  required String style,
  required int hash,
  required bool withBackdrop,
}) {
  final palette = _palettes[hash % _palettes.length];
  final image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(image, color: _rgba(0x000000, 0));

  final pen = _Pen(image, unit: _supersample.toDouble(), center: _canvas ~/ 2);

  if (withBackdrop) {
    _drawBackdrop(pen, palette, hash);
  }
  _drawSymbol(pen, palette, withShadow: withBackdrop);

  final output = img.copyResize(
    image,
    width: _design,
    height: _design,
    interpolation: img.Interpolation.cubic,
  );

  return output;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final hash = _stableHash('$name|$style');

  final outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final icon = _render(name: name, style: style, hash: hash, withBackdrop: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground =
      _render(name: name, style: style, hash: hash, withBackdrop: false);
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  final palette = _palettes[hash % _palettes.length];
  stdout.writeln(
    'icon_gen: "$name" [$style] -> palette '
    '#${palette.background.toRadixString(16).padLeft(6, '0')} '
    '(${icon.width}x${icon.height}, foreground ${foreground.width}x${foreground.height})',
  );
  stdout.writeln('icon_gen: wrote assets/icon/app_icon.png');
  stdout.writeln('icon_gen: wrote assets/icon/app_icon_foreground.png');
}
