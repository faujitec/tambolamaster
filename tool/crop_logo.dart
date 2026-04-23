// Tight logo: flood-fill from image edges through "background" pixels, bbox foreground,
// square pad with AppColors.base, upscale for launcher/splash mipmaps.
// Run: dart run tool/crop_logo.dart [input.png] [output.png]

import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:image/image.dart';

/// True for transparent, pure/near-white, and very flat light greys (sheet margins).
/// Keeps pastel blues (squircle) as foreground via chroma / channel gap.
bool _isBackgroundPixel(Pixel p) {
  final a = p.a.toInt();
  if (a < 32) return true;
  final r = p.r.toInt();
  final g = p.g.toInt();
  final b = p.b.toInt();
  final mx = max(r, max(g, b));
  final mn = min(r, min(g, b));
  final chroma = mx - mn;
  final lum = (r + g + b) / 3.0;
  if (r >= 250 && g >= 250 && b >= 250) return true;
  if (lum >= 246 && chroma <= 14) return true;
  if (lum >= 240 && chroma <= 10) return true;
  return false;
}

/// Exterior = background 4-connected to any image-edge pixel.
/// Foreground bbox = tight box around every pixel not marked exterior.
({int x, int y, int w, int h})? _contentBoundsFlood(Image img) {
  final w = img.width;
  final h = img.height;
  if (w < 2 || h < 2) return null;

  final ext = List<bool>.filled(w * h, false);
  final q = ListQueue<int>();

  void enqueue(int x, int y) {
    if (x < 0 || x >= w || y < 0 || y >= h) return;
    final i = y * w + x;
    if (ext[i]) return;
    if (!_isBackgroundPixel(img.getPixel(x, y))) return;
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

  var minX = w;
  var minY = h;
  var maxX = -1;
  var maxY = -1;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      if (ext[i]) continue;
      if (minX > x) minX = x;
      if (minY > y) minY = y;
      if (maxX < x) maxX = x;
      if (maxY < y) maxY = y;
    }
  }
  if (maxX < minX || maxY < minY) return null;
  return (x: minX, y: minY, w: maxX - minX + 1, h: maxY - minY + 1);
}

bool _isMarginPixel(Pixel p) {
  final a = p.a.toInt();
  if (a < 28) return true;
  final r = p.r.toInt();
  final g = p.g.toInt();
  final b = p.b.toInt();
  if (r >= 248 && g >= 248 && b >= 248) return true;
  return (r + g + b) >= 748 && (r - b).abs() <= 8 && (g - b).abs() <= 8;
}

bool _columnMostlyMargin(Image img, int x) {
  var n = 0;
  for (var y = 0; y < img.height; y++) {
    if (_isMarginPixel(img.getPixel(x, y))) n++;
  }
  return n >= (img.height * 0.992).ceil();
}

bool _rowMostlyMargin(Image img, int y) {
  var n = 0;
  for (var x = 0; x < img.width; x++) {
    if (_isMarginPixel(img.getPixel(x, y))) n++;
  }
  return n >= (img.width * 0.992).ceil();
}

({int x, int y, int w, int h}) _contentBoundsColumnRow(Image img) {
  var minX = 0;
  while (minX < img.width && _columnMostlyMargin(img, minX)) {
    minX++;
  }
  var maxX = img.width - 1;
  while (maxX >= minX && _columnMostlyMargin(img, maxX)) {
    maxX--;
  }
  var minY = 0;
  while (minY < img.height && _rowMostlyMargin(img, minY)) {
    minY++;
  }
  var maxY = img.height - 1;
  while (maxY >= minY && _rowMostlyMargin(img, maxY)) {
    maxY--;
  }
  final ww = maxX - minX + 1;
  final hh = maxY - minY + 1;
  return (x: minX, y: minY, w: ww, h: hh);
}

({int x, int y, int w, int h}) _contentBounds(Image img) {
  final flood = _contentBoundsFlood(img);
  if (flood != null && flood.w > 2 && flood.h > 2) {
    return flood;
  }
  return _contentBoundsColumnRow(img);
}

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final inputPath = args.isNotEmpty
      ? args[0]
      : '$root/assets/_logo_raw_import.png';
  final outputPath = args.length > 1
      ? args[1]
      : '$root/assets/tambola_logo_app.png';

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Missing input: $inputPath');
    exit(1);
  }

  final bytes = await inputFile.readAsBytes();
  final decoded = decodePng(bytes);
  if (decoded == null) {
    stderr.writeln('Could not decode PNG');
    exit(1);
  }

  final img = decoded;
  final b = _contentBounds(img);
  if (b.w <= 0 || b.h <= 0) {
    stderr.writeln('Trim found empty content; aborting.');
    exit(1);
  }

  final cropped = copyCrop(img, x: b.x, y: b.y, width: b.w, height: b.h);
  final side = max(cropped.width, cropped.height);

  final pad = ColorRgb8(0xE0, 0xE5, 0xEC);
  final square = Image(
    width: side,
    height: side,
    numChannels: max(3, cropped.numChannels),
  );
  fill(square, color: pad);
  final ox = (side - cropped.width) ~/ 2;
  final oy = (side - cropped.height) ~/ 2;
  compositeImage(square, cropped, dstX: ox, dstY: oy);

  const targetSide = 1152;
  final out = square.width >= targetSide
      ? square
      : copyResize(
          square,
          width: targetSide,
          height: targetSide,
          interpolation: Interpolation.linear,
        );

  await File(outputPath).writeAsBytes(encodePng(out));
  stdout.writeln(
    'Wrote $outputPath (${out.width}x${out.height}) from crop ${b.w}x${b.h} @ (${b.x},${b.y})',
  );
}
