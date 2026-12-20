import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _output = 1024;
const int _scale = 2;
const int _canvas = _output * _scale;

class _Palette {
  const _Palette(this.primary, this.deep, this.accent);

  final int primary;
  final int deep;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(0xFF5B5BD6, 0xFF2F2F86, 0xFF2FA36B),
  _Palette(0xFF00695C, 0xFF00413A, 0xFF3DA36A),
  _Palette(0xFF6750A4, 0xFF3E2C6E, 0xFF2E9E6B),
  _Palette(0xFF2F6BC4, 0xFF1A3C7A, 0xFF35A36B),
];

void main(List<String> args) {
  final rawName = args.isNotEmpty ? args[0].trim() : '';
  final name = rawName.isEmpty ? 'Habit Tracker' : rawName;
  final style = args.length > 1 ? args[1].trim() : 'modern';
  final seed = _hash('$name|$style');
  final palette = _palettes[seed % _palettes.length];

  final background = _downscale(_drawBackground(palette, seed));
  final foreground = _downscale(_drawForeground(palette));
  final combined = _composite(background, foreground);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(combined));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons in ${directory.path}');
}

int _hash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

int _red(int color) => (color >> 16) & 0xFF;
int _green(int color) => (color >> 8) & 0xFF;
int _blue(int color) => color & 0xFF;
int _alpha(int color) => (color >> 24) & 0xFF;

int _rgb(int r, int g, int b, [int a = 255]) =>
    ((a & 0xFF) << 24) | ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF);

int _lerpColor(int a, int b, double t) {
  final clamped = t.clamp(0.0, 1.0);
  final r = (_red(a) + (_red(b) - _red(a)) * clamped).round();
  final g = (_green(a) + (_green(b) - _green(a)) * clamped).round();
  final bl = (_blue(a) + (_blue(b) - _blue(a)) * clamped).round();
  return _rgb(r, g, bl);
}

int _withAlpha(int color, double alpha) =>
    _rgb(_red(color), _green(color), _blue(color), (alpha * 255).round());

int _s(num value) => (value * _scale).round();

void _blendPixel(img.Image image, int x, int y, int color) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height) return;
  final sourceAlpha = _alpha(color);
  if (sourceAlpha == 0) return;
  if (sourceAlpha == 255) {
    image.setPixelRgba(x, y, _red(color), _green(color), _blue(color), 255);
    return;
  }
  final existing = image.getPixel(x, y);
  final sa = sourceAlpha / 255.0;
  final da = existing.a.toInt() / 255.0;
  final outAlpha = sa + da * (1 - sa);
  if (outAlpha <= 0) return;
  final r = ((_red(color) * sa + existing.r * da * (1 - sa)) / outAlpha)
      .round()
      .clamp(0, 255);
  final g = ((_green(color) * sa + existing.g * da * (1 - sa)) / outAlpha)
      .round()
      .clamp(0, 255);
  final b = ((_blue(color) * sa + existing.b * da * (1 - sa)) / outAlpha)
      .round()
      .clamp(0, 255);
  image.setPixelRgba(x, y, r, g, b, (outAlpha * 255).round().clamp(0, 255));
}

void _fillCircleBlend(img.Image image, int cx, int cy, int radius, int color) {
  if (radius <= 0) return;
  final r2 = radius * radius;
  final x0 = math.max(0, cx - radius);
  final x1 = math.min(image.width - 1, cx + radius);
  final y0 = math.max(0, cy - radius);
  final y1 = math.min(image.height - 1, cy + radius);
  for (var y = y0; y <= y1; y += 1) {
    final dy = y - cy;
    for (var x = x0; x <= x1; x += 1) {
      final dx = x - cx;
      if (dx * dx + dy * dy <= r2) {
        _blendPixel(image, x, y, color);
      }
    }
  }
}

void _fillRingBlend(
  img.Image image,
  int cx,
  int cy,
  int radius,
  int thickness,
  int color,
) {
  final outer = radius * radius;
  final innerRadius = math.max(0, radius - thickness);
  final inner = innerRadius * innerRadius;
  final x0 = math.max(0, cx - radius);
  final x1 = math.min(image.width - 1, cx + radius);
  final y0 = math.max(0, cy - radius);
  final y1 = math.min(image.height - 1, cy + radius);
  for (var y = y0; y <= y1; y += 1) {
    final dy = y - cy;
    for (var x = x0; x <= x1; x += 1) {
      final dx = x - cx;
      final d2 = dx * dx + dy * dy;
      if (d2 <= outer && d2 >= inner) {
        _blendPixel(image, x, y, color);
      }
    }
  }
}

bool _insideRoundRect(
  int x,
  int y,
  int left,
  int top,
  int right,
  int bottom,
  int radius,
) {
  if (x < left || x > right || y < top || y > bottom) return false;
  final r = math.min(radius, math.min(right - left, bottom - top) ~/ 2);
  int cx;
  int cy;
  if (x < left + r && y < top + r) {
    cx = left + r;
    cy = top + r;
  } else if (x > right - r && y < top + r) {
    cx = right - r;
    cy = top + r;
  } else if (x < left + r && y > bottom - r) {
    cx = left + r;
    cy = bottom - r;
  } else if (x > right - r && y > bottom - r) {
    cx = right - r;
    cy = bottom - r;
  } else {
    return true;
  }
  final dx = x - cx;
  final dy = y - cy;
  return dx * dx + dy * dy <= r * r;
}

void _fillRoundRect(
  img.Image image,
  int left,
  int top,
  int right,
  int bottom,
  int radius,
  int color,
) {
  final x0 = math.max(0, left);
  final x1 = math.min(image.width - 1, right);
  final y0 = math.max(0, top);
  final y1 = math.min(image.height - 1, bottom);
  for (var y = y0; y <= y1; y += 1) {
    for (var x = x0; x <= x1; x += 1) {
      if (_insideRoundRect(x, y, left, top, right, bottom, radius)) {
        _blendPixel(image, x, y, color);
      }
    }
  }
}

void _strokeLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int width,
  int color,
) {
  final radius = math.max(1, (width / 2).round());
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / math.max(1.0, radius * 0.55)).ceil());
  for (var i = 0; i <= steps; i += 1) {
    final t = i / steps;
    final x = (x1 + dx * t).round();
    final y = (y1 + dy * t).round();
    _fillCircleBlend(image, x, y, radius, color);
  }
}

img.Image _drawBackground(_Palette palette, int seed) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  final diagonal = 2 * _canvas;
  for (var y = 0; y < _canvas; y += 1) {
    for (var x = 0; x < _canvas; x += 1) {
      final t = (x + y) / diagonal;
      final color = _lerpColor(palette.deep, palette.primary, t);
      image.setPixelRgba(x, y, _red(color), _green(color), _blue(color), 255);
    }
  }

  final flip = (seed & 1) == 1;
  final light = _lerpColor(palette.primary, 0xFFFFFFFF, 0.35);
  final glowX = flip ? 1024 - 820 : 820;
  final glowY = flip ? 1024 - 170 : 170;
  final accentX = flip ? 1024 - 140 : 140;
  final accentY = flip ? 1024 - 870 : 870;

  _fillCircleBlend(image, _s(glowX), _s(glowY), _s(330), _withAlpha(light, 0.10));
  _fillCircleBlend(
    image,
    _s(accentX),
    _s(accentY),
    _s(280),
    _withAlpha(palette.accent, 0.16),
  );
  _fillRingBlend(
    image,
    _s(flip ? 150 : 870),
    _s(flip ? 170 : 840),
    _s(160),
    _s(24),
    _withAlpha(palette.accent, 0.24),
  );
  return image;
}

img.Image _drawForeground(_Palette palette) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  const card = 0xFFFFFFFF;
  final primary = palette.primary;
  final accent = palette.accent;

  _fillRoundRect(
    image,
    _s(232) + _s(10),
    _s(196) + _s(16),
    _s(744) + _s(10),
    _s(772) + _s(16),
    _s(96),
    _withAlpha(palette.deep, 0.30),
  );
  _fillRoundRect(image, _s(232), _s(196), _s(744), _s(772), _s(96), card);

  const rowCenters = <int>[332, 494, 656];
  const lineEnds = <int>[688, 648, 580];
  for (var i = 0; i < rowCenters.length; i += 1) {
    final y = rowCenters[i];
    final done = i < 2;
    const cx = 392;

    if (done) {
      _fillCircleBlend(image, _s(cx), _s(y), _s(50), accent);
      _strokeLine(
        image,
        _s(cx - 22),
        _s(y + 1),
        _s(cx - 7),
        _s(y + 17),
        _s(15),
        card,
      );
      _strokeLine(
        image,
        _s(cx - 7),
        _s(y + 17),
        _s(cx + 24),
        _s(y - 18),
        _s(15),
        card,
      );
    } else {
      _fillCircleBlend(image, _s(cx), _s(y), _s(50), primary);
      _fillCircleBlend(image, _s(cx), _s(y), _s(34), card);
      _fillCircleBlend(
        image,
        _s(cx),
        _s(y),
        _s(14),
        _lerpColor(primary, card, 0.55),
      );
    }

    final lineColor = done
        ? _lerpColor(primary, card, 0.12)
        : _lerpColor(primary, card, 0.72);
    _fillRoundRect(
      image,
      _s(478),
      _s(y - 13),
      _s(lineEnds[i]),
      _s(y + 13),
      _s(13),
      lineColor,
    );
  }

  const badgeX = 712;
  const badgeY = 716;
  const badgeRadius = 108;
  _fillCircleBlend(
    image,
    _s(badgeX),
    _s(badgeY),
    _s(badgeRadius + 16),
    card,
  );
  _fillCircleBlend(
    image,
    _s(badgeX),
    _s(badgeY),
    _s(badgeRadius),
    accent,
  );
  _strokeLine(
    image,
    _s(badgeX - 44),
    _s(badgeY + 2),
    _s(badgeX - 12),
    _s(badgeY + 36),
    _s(28),
    card,
  );
  _strokeLine(
    image,
    _s(badgeX - 12),
    _s(badgeY + 36),
    _s(badgeX + 50),
    _s(badgeY - 34),
    _s(28),
    card,
  );

  return image;
}

img.Image _downscale(img.Image source) {
  return img.copyResize(
    source,
    width: _output,
    height: _output,
    interpolation: img.Interpolation.average,
  );
}

img.Image _composite(img.Image background, img.Image foreground) {
  final output = img.Image(width: _output, height: _output, numChannels: 4);
  for (var y = 0; y < _output; y += 1) {
    for (var x = 0; x < _output; x += 1) {
      final bg = background.getPixel(x, y);
      final fg = foreground.getPixel(x, y);
      final fa = fg.a.toInt() / 255.0;
      if (fa <= 0) {
        output.setPixelRgba(x, y, bg.r.toInt(), bg.g.toInt(), bg.b.toInt(), 255);
      } else if (fa >= 1) {
        output.setPixelRgba(x, y, fg.r.toInt(), fg.g.toInt(), fg.b.toInt(), 255);
      } else {
        final r = (fg.r * fa + bg.r * (1 - fa)).round().clamp(0, 255);
        final g = (fg.g * fa + bg.g * (1 - fa)).round().clamp(0, 255);
        final b = (fg.b * fa + bg.b * (1 - fa)).round().clamp(0, 255);
        output.setPixelRgba(x, y, r, g, b, 255);
      }
    }
  }
  return output;
}
