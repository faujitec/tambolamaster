// Prints average corner hex for splash background matching (dart run tool/sample_splash_hex.dart).
import 'dart:io';

import 'package:image/image.dart';

String _hx(int v) => v.clamp(0, 255).toRadixString(16).padLeft(2, '0');

void main() {
  final f = File('assets/tambola_logo_app.png');
  if (!f.existsSync()) {
    stderr.writeln('Missing assets/tambola_logo_app.png');
    exit(1);
  }
  final img = decodeImage(f.readAsBytesSync());
  if (img == null) exit(1);
  var r = 0, g = 0, b = 0, n = 0;
  void s(int x, int y) {
    final p = img.getPixel(x, y);
    r += p.r.toInt();
    g += p.g.toInt();
    b += p.b.toInt();
    n++;
  }

  final w = img.width, h = img.height;
  s(0, 0);
  s(w - 1, 0);
  s(0, h - 1);
  s(w - 1, h - 1);
  r ~/= n;
  g ~/= n;
  b ~/= n;
  stdout.writeln('#${_hx(r)}${_hx(g)}${_hx(b)}'.toUpperCase());
  stdout.writeln(
    'sRGB ${r / 255.0} ${g / 255.0} ${b / 255.0}',
  );
}
