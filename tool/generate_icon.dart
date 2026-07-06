import 'dart:io';
import 'dart:math';
import 'package:image/image.dart';

const size = 1024;
const primary = 0xFF00695C; // teal
const accent = 0xFF4DB6AC; // lighter teal
const yellow = 0xFFFFB300; // secondary
const white = 0xFFFFFFFF;

void main() {
  final img = Image(width: size, height: size);

  // Gradient background
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = ((x + y) / (size * 2)).clamp(0.0, 1.0);
      final r = lerpChannel(primary >> 16, accent >> 16, t);
      final g = lerpChannel((primary >> 8) & 0xFF, (accent >> 8) & 0xFF, t);
      final b = lerpChannel(primary & 0xFF, accent & 0xFF, t);
      img.setPixel(x, y, ColorUint8.rgb(r, g, b));
    }
  }

  // Subtle circular highlight behind the microphone
  final cx = size ~/ 2;
  final cy = size ~/ 2;
  fillCircle(
    img,
    x: cx,
    y: cy - 40,
    radius: 260,
    color: ColorUint8.rgba(
      (accent >> 16) & 0xFF,
      (accent >> 8) & 0xFF,
      accent & 0xFF,
      64,
    ),
  );

  // Draw microphone icon
  drawMicrophone(img, cx, cy - 20, 220);

  // Yellow accent dot at bottom
  fillCircle(
    img,
    x: cx,
    y: size - 130,
    radius: 70,
    color: ColorUint8.rgba(
      (yellow >> 16) & 0xFF,
      (yellow >> 8) & 0xFF,
      yellow & 0xFF,
      255,
    ),
  );

  final encoded = encodePng(img);
  File('assets/icon.png').writeAsBytesSync(encoded);
  File('assets/icon_foreground.png').writeAsBytesSync(encoded);
  // ignore: avoid_print
  print('Generated assets/icon.png and assets/icon_foreground.png');
}

int lerpChannel(int a, int b, double t) {
  return (a + (b - a) * t).round().clamp(0, 255);
}

void drawMicrophone(Image img, int cx, int cy, int scale) {
  final c = ColorUint8.rgba(255, 255, 255, 255);
  final stroke = (scale * 0.12).round().clamp(4, 40);
  final headRadius = (scale * 0.28).round();
  final headY = cy - headRadius - (scale * 0.05).round();

  // Microphone head
  fillCircle(img, x: cx, y: headY, radius: headRadius, color: c);

  // Neck
  drawLine(
    img,
    x1: cx,
    y1: headY + headRadius + (scale * 0.08).round(),
    x2: cx,
    y2: cy + (scale * 0.35).round(),
    color: c,
    thickness: stroke,
  );

  // Base arc
  final arcRadius = (scale * 0.35).round();
  final arcY = headY + headRadius + (scale * 0.05).round();
  for (var i = 0; i <= 180; i++) {
    final rad = i * pi / 180;
    final x = (cx + arcRadius * cos(rad)).round();
    final y = (arcY + arcRadius * sin(rad)).round();
    fillCircle(img, x: x, y: y, radius: stroke ~/ 2, color: c);
  }

  // Base stand
  drawLine(
    img,
    x1: cx - (scale * 0.3).round(),
    y1: cy + (scale * 0.42).round(),
    x2: cx + (scale * 0.3).round(),
    y2: cy + (scale * 0.42).round(),
    color: c,
    thickness: stroke,
  );
}
