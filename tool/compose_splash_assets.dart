// Builds theme-colored splash PNGs with a smaller centered logo and no black mat.
// - Knocks out edge-connected near-black pixels (original PNG background).
// - Scales logo to [scaleOfFit] of the size that would maximally fit a 1024² canvas.
//
// Run from project root: dart run tool/compose_splash_assets.dart
//
// Source: assets/splash_logo_source.png (created from assets/splash_logo.png once if missing)
// Outputs: assets/splash_logo_light.png, assets/splash_logo_dark.png

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:image/image.dart';

const _target = 1024;
const _scaleOfFit = 0.5; // half of previous “max fit” size

final _light = ColorRgb8(0xE0, 0xE5, 0xEC);
final _dark = ColorRgb8(0x20, 0x25, 0x2D);

bool _isBlackMat(Pixel p) {
  if (p.a.toInt() < 20) return true;
  final r = p.r.toInt();
  final g = p.g.toInt();
  final b = p.b.toInt();
  final mx = max(r, max(g, b));
  final mn = min(r, min(g, b));
  final chroma = mx - mn;
  final sum = r + g + b;
  if (sum < 55) return true;
  if (sum < 100 && chroma < 40) return true;
  return false;
}

/// 4-connected flood from edges through black-mat pixels → transparent.
void _keyBlackMatting(Image img) {
  final w = img.width;
  final h = img.height;
  if (w < 2 || h < 2) return;

  final ext = List<bool>.filled(w * h, false);
  final q = ListQueue<int>();

  void enqueue(int x, int y) {
    if (x < 0 || x >= w || y < 0 || y >= h) return;
    final i = y * w + x;
    if (ext[i]) return;
    if (!_isBlackMat(img.getPixel(x, y))) return;
    ext[i] = true;
    q.addLast(i);
  }

  for (var x = 0; x < w; x++) {
    enqueue(x, 0);
    enqueue(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    enqueue(0, y);
    enqueue(w - 1, y);
  }

  while (q.isNotEmpty) {
    final i = q.removeFirst();
    final x = i % w;
    final y = i ~/ w;
    enqueue(x + 1, y);
    enqueue(x - 1, y);
    enqueue(x, y + 1);
    enqueue(x, y - 1);
  }

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (!ext[y * w + x]) continue;
      final p = img.getPixel(x, y);
      img.setPixelRgba(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt(), 0);
    }
  }
}

void _writeCentered(Image keyedSrc, ColorRgb8 canvasBg, String outPath) {
  final canvas = Image(width: _target, height: _target, numChannels: 4);
  fill(canvas, color: canvasBg);

  final fit = min(_target / keyedSrc.width, _target / keyedSrc.height) * _scaleOfFit;
  final nw = max(1, (keyedSrc.width * fit).round());
  final nh = max(1, (keyedSrc.height * fit).round());
  final scaled = copyResize(
    keyedSrc,
    width: nw,
    height: nh,
    interpolation: Interpolation.linear,
  );
  compositeImage(
    canvas,
    scaled,
    dstX: (_target - nw) ~/ 2,
    dstY: (_target - nh) ~/ 2,
  );
  File(outPath).writeAsBytesSync(encodePng(canvas));
}

Future<void> main() async {
  final root = Directory.current.path;
  final sourcePath = '$root/assets/splash_logo_source.png';
  final legacyPath = '$root/assets/splash_logo.png';

  if (!File(sourcePath).existsSync()) {
    final legacy = File(legacyPath);
    if (legacy.existsSync()) {
      await legacy.copy(sourcePath);
      stdout.writeln('Created $sourcePath from splash_logo.png (edit this for art changes).');
    } else {
      stderr.writeln('Missing $sourcePath and $legacyPath');
      exit(1);
    }
  }

  final bytes = await File(sourcePath).readAsBytes();
  final decoded = decodeImage(bytes);
  if (decoded == null) {
    stderr.writeln('Could not decode source PNG');
    exit(1);
  }

  _keyBlackMatting(decoded);

  final lightOut = '$root/assets/splash_logo_light.png';
  final darkOut = '$root/assets/splash_logo_dark.png';
  _writeCentered(decoded, _light, lightOut);
  _writeCentered(decoded, _dark, darkOut);

  stdout.writeln('Wrote $lightOut and $darkOut (scaleOfFit=$_scaleOfFit).');
}
