import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

const double _badgeCx = 512;
const double _badgeCy = 512;
const double _badgeR = 282;

const List<int> _creamColor = <int>[0xFF, 0xF7, 0xE8];
const List<int> _inkColor = <int>[0x1C, 0x3D, 0x2D];
const List<int> _accentColor = <int>[0xF2, 0xB4, 0x50];

const List<double> _rowY = <double>[380, 510, 640];
const List<bool> _rowDone = <bool>[true, true, false];

const List<List<int>> _palettes = <List<int>>[
  <int>[0xFF16382A, 0xFF3E7A57],
  <int>[0xFF123B46, 0xFF2F7D82],
  <int>[0xFF33264F, 0xFF6C5AA3],
  <int>[0xFF472D20, 0xFF8A5A3B],
  <int>[0xFF1F3350, 0xFF3E6FA8],
];

typedef _Sdf = double Function(double x, double y);

int _hash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

List<double> _rgb(int value) => <double>[
      ((value >> 16) & 0xFF) / 255.0,
      ((value >> 8) & 0xFF) / 255.0,
      (value & 0xFF) / 255.0,
    ];

double _coverage(double sdf) {
  if (sdf <= -0.5) {
    return 1.0;
  }
  if (sdf >= 0.5) {
    return 0.0;
  }
  return 0.5 - sdf;
}

_Sdf _circleSdf(double cx, double cy, double radius) {
  return (double x, double y) {
    final double dx = x - cx;
    final double dy = y - cy;
    return math.sqrt(dx * dx + dy * dy) - radius;
  };
}

_Sdf _roundedRectSdf(
  double cx,
  double cy,
  double halfWidth,
  double halfHeight,
  double radius,
) {
  return (double x, double y) {
    final double qx = (x - cx).abs() - halfWidth + radius;
    final double qy = (y - cy).abs() - halfHeight + radius;
    final double ox = math.max(qx, 0.0);
    final double oy = math.max(qy, 0.0);
    return math.sqrt(ox * ox + oy * oy) +
        math.min(math.max(qx, qy), 0.0) -
        radius;
  };
}

_Sdf _segmentSdf(
  double ax,
  double ay,
  double bx,
  double by,
  double halfWidth,
) {
  return (double x, double y) {
    final double pax = x - ax;
    final double pay = y - ay;
    final double bax = bx - ax;
    final double bay = by - ay;
    final double lengthSquared = bax * bax + bay * bay;
    final double h =
        ((pax * bax + pay * bay) / lengthSquared).clamp(0.0, 1.0);
    final double dx = pax - bax * h;
    final double dy = pay - bay * h;
    return math.sqrt(dx * dx + dy * dy) - halfWidth;
  };
}

void _paint(
  img.Image target,
  _Sdf sdf,
  int left,
  int top,
  int right,
  int bottom,
  List<int> rgb,
  double alpha,
) {
  final int x0 = math.max(0, left);
  final int y0 = math.max(0, top);
  final int x1 = math.min(target.width - 1, right);
  final int y1 = math.min(target.height - 1, bottom);

  for (int y = y0; y <= y1; y++) {
    final double py = y + 0.5;
    for (int x = x0; x <= x1; x++) {
      final double px = x + 0.5;
      final double cov = _coverage(sdf(px, py));
      if (cov <= 0.0) {
        continue;
      }
      final double sourceA = cov * alpha;
      final img.Pixel dst = target.getPixel(x, y);
      final double dstA = dst.a / 255.0;
      final double outA = sourceA + dstA * (1.0 - sourceA);
      if (outA <= 0.0) {
        continue;
      }
      final double dstR = dst.r / 255.0;
      final double dstG = dst.g / 255.0;
      final double dstB = dst.b / 255.0;
      final double outR = (rgb[0] / 255.0 * sourceA +
              dstR * dstA * (1.0 - sourceA)) /
          outA;
      final double outG = (rgb[1] / 255.0 * sourceA +
              dstG * dstA * (1.0 - sourceA)) /
          outA;
      final double outB = (rgb[2] / 255.0 * sourceA +
              dstB * dstA * (1.0 - sourceA)) /
          outA;
      target.setPixelRgba(
        x,
        y,
        (outR * 255.0).round().clamp(0, 255),
        (outG * 255.0).round().clamp(0, 255),
        (outB * 255.0).round().clamp(0, 255),
        (outA * 255.0).round().clamp(0, 255),
      );
    }
  }
}

void _paintCircle(
  img.Image target,
  double cx,
  double cy,
  double radius,
  List<int> rgb,
  double alpha,
) {
  final int bound = (radius + 2).ceil();
  _paint(
    target,
    _circleSdf(cx, cy, radius),
    (cx - bound).floor(),
    (cy - bound).floor(),
    (cx + bound).ceil(),
    (cy + bound).ceil(),
    rgb,
    alpha,
  );
}

void _paintSymbol(img.Image target) {
  for (int i = 0; i < _rowY.length; i++) {
    final double y = _rowY[i];
    final bool done = _rowDone[i];

    _paint(
      target,
      _roundedRectSdf(562, y, 180, 22, 22),
      378,
      (y - 26).floor(),
      746,
      (y + 26).ceil(),
      _inkColor,
      done ? 1.0 : 0.38,
    );

    final double cx = 318;

    if (done) {
      _paintCircle(target, cx, y, 36, _accentColor, 1.0);

      _paint(
        target,
        _segmentSdf(cx - 15, y + 1, cx - 4, y + 12, 5.5),
        (cx - 24).floor(),
        (y - 10).floor(),
        (cx + 4).ceil(),
        (y + 20).ceil(),
        _inkColor,
        1.0,
      );
      _paint(
        target,
        _segmentSdf(cx - 4, y + 12, cx + 17, y - 12, 5.5),
        (cx - 12).floor(),
        (y - 20).floor(),
        (cx + 26).ceil(),
        (y + 20).ceil(),
        _inkColor,
        1.0,
      );
    } else {
      _paintCircle(target, cx, y, 36, _inkColor, 0.42);
      _paintCircle(target, cx, y, 25, _creamColor, 1.0);
    }
  }
}

img.Image _buildMain(List<int> palette) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  final List<double> top = _rgb(palette[0]);
  final List<double> bottom = _rgb(palette[1]);

  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final int r = ((top[0] + (bottom[0] - top[0]) * t) * 255.0).round();
    final int g = ((top[1] + (bottom[1] - top[1]) * t) * 255.0).round();
    final int b = ((top[2] + (bottom[2] - top[2]) * t) * 255.0).round();
    for (int x = 0; x < _size; x++) {
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  _paintCircle(image, 300, 210, 520, <int>[255, 255, 255], 0.07);
  _paintCircle(image, 820, 880, 420, <int>[0, 0, 0], 0.10);

  _paintCircle(
    image,
    _badgeCx,
    _badgeCy + 14,
    _badgeR + 12,
    _inkColor,
    0.28,
  );
  _paintCircle(image, _badgeCx, _badgeCy, _badgeR, _creamColor, 1.0);
  _paintSymbol(image);

  return image;
}

img.Image _buildForeground() {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      image.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }

  _paintCircle(
    image,
    _badgeCx,
    _badgeCy + 14,
    _badgeR + 12,
    _inkColor,
    0.22,
  );
  _paintCircle(image, _badgeCx, _badgeCy, _badgeR, _creamColor, 1.0);
  _paintSymbol(image);

  return image;
}

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Stress 1';
  final String style = args.length > 1 ? args[1] : 'modern';

  final int seed = _hash('$displayName|$style');
  final List<int> palette = _palettes[seed % _palettes.length];

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);

  final img.Image mainIcon = _buildMain(palette);
  final img.Image foreground = _buildForeground();

  final File mainFile = File('${output.path}/app_icon.png');
  final File foregroundFile =
      File('${output.path}/app_icon_foreground.png');
  mainFile.writeAsBytesSync(img.encodePng(mainIcon));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated ${mainFile.path} and ${foregroundFile.path} '
    'for "$displayName" ($style, palette ${seed % _palettes.length}).',
  );
}
