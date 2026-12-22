// Icon generator for 清诚大脑
// Generates a clean, modern brain-themed app icon
// Usage: dart run tool/generate_icon.dart

import 'dart:developer';
import 'dart:io';
import 'dart:math' hide log;
import 'package:image/image.dart' as img;

const size = 1024;
final outputDir = Directory('assets/icons');

void main() {
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  // Create the image with transparent background
  final image = img.Image(width: size, height: size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  final cx = size / 2;
  final cy = size / 2;
  final r = size * 0.42;

  // Background circle - deep blue gradient
  // Using solid color approximation since we're doing pixel-by-pixel

  // Darker outer ring
  final outerColor = img.ColorRgba8(30, 50, 120, 255);
  final innerColor1 = img.ColorRgba8(58, 86, 181, 255);
  final innerColor2 = img.ColorRgba8(76, 110, 215, 255);

  // Draw background circle with subtle gradient
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      final dx = x - cx;
      final dy = y - cy;
      final dist = sqrt(dx * dx + dy * dy);

      if (dist <= r) {
        // Radial gradient
        final t = dist / r;
        int rr, gg, bb;

        if (t < 0.3) {
          // Inner bright area
          final tt = t / 0.3;
          rr = (innerColor2.r + (innerColor1.r - innerColor2.r) * tt).round();
          gg = (innerColor2.g + (innerColor1.g - innerColor2.g) * tt).round();
          bb = (innerColor2.b + (innerColor1.b - innerColor2.b) * tt).round();
        } else {
          // Outer darker area
          final tt = (t - 0.3) / 0.7;
          rr = (innerColor1.r + (outerColor.r - innerColor1.r) * tt).round();
          gg = (innerColor1.g + (outerColor.g - innerColor1.g) * tt).round();
          bb = (innerColor1.b + (outerColor.b - innerColor1.b) * tt).round();
        }

        image.setPixelRgba(x, y, rr, gg, bb, 255);
      }
    }
  }

  // Draw brain hemisphere-like curves - left hemisphere
  _drawBrainCurve(image, cx - r * 0.15, cy, r * 0.55, isLeft: true);

  // Right hemisphere
  _drawBrainCurve(image, cx + r * 0.15, cy, r * 0.55, isLeft: false);

  // Draw center connection line
  final centerColor = img.ColorRgba8(255, 255, 255, 180);
  _drawLine(
    image,
    cx - r * 0.08,
    cy - r * 0.1,
    cx + r * 0.08,
    cy - r * 0.1,
    3,
    centerColor,
  );
  _drawLine(
    image,
    cx - r * 0.08,
    cy + r * 0.1,
    cx + r * 0.08,
    cy + r * 0.1,
    3,
    centerColor,
  );

  // Draw neural network dots (synapses)
  final dotColor = img.ColorRgba8(255, 255, 255, 200);
  final dots = [
    // Left hemisphere dots
    (cx - r * 0.35, cy - r * 0.25), (cx - r * 0.30, cy - r * 0.10),
    (cx - r * 0.38, cy + r * 0.05), (cx - r * 0.28, cy + r * 0.22),
    (cx - r * 0.22, cy - r * 0.30), (cx - r * 0.15, cy - r * 0.15),
    (cx - r * 0.20, cy + r * 0.00), (cx - r * 0.18, cy + r * 0.28),
    // Right hemisphere dots
    (cx + r * 0.35, cy - r * 0.25), (cx + r * 0.30, cy - r * 0.10),
    (cx + r * 0.38, cy + r * 0.05), (cx + r * 0.28, cy + r * 0.22),
    (cx + r * 0.22, cy - r * 0.30), (cx + r * 0.15, cy - r * 0.15),
    (cx + r * 0.20, cy + r * 0.00), (cx + r * 0.18, cy + r * 0.28),
    // Center dots
    (cx - r * 0.05, cy - r * 0.05), (cx + r * 0.05, cy - r * 0.05),
    (cx - r * 0.05, cy + r * 0.05), (cx + r * 0.05, cy + r * 0.05),
  ];

  for (final d in dots) {
    _drawDot(image, d.$1, d.$2, 6, dotColor);
  }

  // Draw connecting lines between dots (neural connections)
  final lineColor = img.ColorRgba8(180, 200, 255, 100);
  final connections = [
    (dots[0], dots[1]),
    (dots[1], dots[3]),
    (dots[4], dots[5]),
    (dots[5], dots[6]),
    (dots[6], dots[7]),
    (dots[8], dots[9]),
    (dots[9], dots[11]),
    (dots[12], dots[13]),
    (dots[13], dots[14]),
    (dots[14], dots[15]),
    (dots[16], dots[17]),
    (dots[17], dots[19]),
    (dots[16], dots[18]),
    (dots[18], dots[19]),
    (dots[0], dots[4]),
    (dots[1], dots[5]),
    (dots[3], dots[7]),
    (dots[8], dots[12]),
    (dots[9], dots[13]),
    (dots[11], dots[15]),
    (dots[0], dots[5]),
    (dots[2], dots[6]),
    (dots[8], dots[13]),
    (dots[10], dots[14]),
  ];

  for (final c in connections) {
    _drawLine(image, c.$1.$1, c.$1.$2, c.$2.$1, c.$2.$2, 1.5, lineColor);
  }

  // Save as PNG
  final pngBytes = img.encodePng(image);
  final outputFile = File('${outputDir.path}/icon.png');
  outputFile.writeAsBytesSync(pngBytes);
  log('Icon generated: $outputFile.path (${size}x$size)');
}

void _drawBrainCurve(
  img.Image image,
  double cx,
  double cy,
  double r, {
  required bool isLeft,
}) {
  // Draw brain-like wavy curves
  for (int i = 0; i < 360; i++) {
    final angle = i * pi / 180;
    // Create wavy pattern for brain folds
    final wave = sin(angle * 5) * r * 0.08;
    final wave2 = sin(angle * 11) * r * 0.04;

    final x = cx + cos(angle) * (r + wave + wave2);
    final y = cy + sin(angle) * (r + wave - wave2) * 0.7;

    if (x >= 0 && x < image.width && y >= 0 && y < image.height) {
      // Draw the outline with varying opacity
      final opacity = (160 + (55 * sin(angle * 3)).round()).clamp(0, 255);
      image.setPixelRgba(x.round(), y.round(), 255, 255, 255, opacity);

      // Thicker stroke
      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          if (dx == 0 && dy == 0) continue;
          final nx = x.round() + dx;
          final ny = y.round() + dy;
          if (nx >= 0 && nx < image.width && ny >= 0 && ny < image.height) {
            image.setPixelRgba(nx, ny, 255, 255, 255, (opacity * 0.4).round());
          }
        }
      }
    }
  }
}

void _drawDot(img.Image image, double x, double y, double r, img.Color color) {
  final ix = x.round();
  final iy = y.round();
  final ir = r.round();

  for (int dy = -ir; dy <= ir; dy++) {
    for (int dx = -ir; dx <= ir; dx++) {
      if (dx * dx + dy * dy <= ir * ir) {
        final px = ix + dx;
        final py = iy + dy;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          // Soft edge
          final dist = sqrt(dx * dx + dy * dy);
          final alpha =
              (dist < ir * 0.8
                      ? 255
                      : (255 * (1 - (dist - ir * 0.8) / (ir * 0.2))).round())
                  .clamp(0, 255);
          image.setPixelRgba(
            px,
            py,
            color.r,
            color.g,
            color.b,
            ((color.a * alpha) ~/ 255).clamp(0, 255),
          );
        }
      }
    }
  }
}

void _drawLine(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double w,
  img.Color color,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final len = sqrt(dx * dx + dy * dy);
  if (len == 0) return;

  final steps = len.ceil();
  for (int i = 0; i <= steps; i++) {
    final t = i / steps;
    final x = (x1 + dx * t).round();
    final y = (y1 + dy * t).round();
    for (int wy = -w.round(); wy <= w.round(); wy++) {
      for (int wx = -w.round(); wx <= w.round(); wx++) {
        final px = x + wx;
        final py = y + wy;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          image.setPixelRgba(px, py, color.r, color.g, color.b, color.a);
        }
      }
    }
  }
}
