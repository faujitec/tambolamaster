// Letterboxes the raw logo on a square canvas so launcher / adaptive masks
// do not clip the artwork (zoomed-out look).
// Run: dart run tool/pad_launcher_icon.dart
//
// Args: [input.png] [output.png] [padFraction]
// Defaults: assets/tambola_logo_app_raw.png -> assets/tambola_logo_app.png, pad 0.03

import 'dart:io';
import 'dart:math';

import 'package:image/image.dart';

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final inputPath = args.isNotEmpty
      ? args[0]
      : '$root/assets/tambola_logo_app_raw.png';
  final outputPath = args.length > 1
      ? args[1]
      : '$root/assets/tambola_logo_app.png';
  final padFraction = args.length > 2
      ? double.tryParse(args[2]) ?? 0.03
      : 0.03;

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Missing input: $inputPath');
    exit(1);
  }

  const target = 1024;
  final pad = (target * padFraction).round().clamp(8, target ~/ 3);
  final inner = target - 2 * pad;

  final decoded = decodeImage(await inputFile.readAsBytes());
  if (decoded == null) {
    stderr.writeln('Could not decode PNG');
    exit(1);
  }

  final scale = min(inner / decoded.width, inner / decoded.height);
  final w = max(1, (decoded.width * scale).round());
  final h = max(1, (decoded.height * scale).round());
  final fitted = copyResize(
    decoded,
    width: w,
    height: h,
    interpolation: Interpolation.linear,
  );

  final bg = ColorRgb8(255, 255, 255);
  final canvas = Image(width: target, height: target, numChannels: 4);
  fill(canvas, color: bg);
  compositeImage(
    canvas,
    fitted,
    dstX: (target - w) ~/ 2,
    dstY: (target - h) ~/ 2,
  );

  await File(outputPath).writeAsBytes(encodePng(canvas));
  stdout.writeln(
    'Wrote $outputPath (${canvas.width}x${canvas.height}) pad=$padFraction',
  );
}
