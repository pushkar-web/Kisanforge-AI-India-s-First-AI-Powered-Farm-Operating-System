import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

void main() {
  print('Creating KisanForge AI App Icon...');

  // Create a 1024x1024 icon (will be scaled down for different densities)
  final int size = 1024;
  final image = img.Image(width: size, height: size);

  // Colors
  final primaryGreen = img.ColorRgba8(22, 163, 74, 255); // #16A34A
  final lightGreen = img.ColorRgba8(34, 197, 94, 255); // #22C55E
  final darkGreen = img.ColorRgba8(21, 128, 61, 255); // #15803D
  final white = img.ColorRgba8(255, 255, 255, 255);
  final leafGreen = img.ColorRgba8(74, 222, 128, 255); // #4ADE80

  // Fill with gradient background (green)
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      // Create a radial gradient from center
      final centerX = size / 2;
      final centerY = size / 2;
      final distance = sqrt(pow(x - centerX, 2) + pow(y - centerY, 2));
      final maxDistance = size / 2;
      final ratio = (distance / maxDistance).clamp(0.0, 1.0);

      // Interpolate between light green (center) and primary green (edges)
      final r =
          (lightGreen.r + (primaryGreen.r - lightGreen.r) * ratio).round();
      final g =
          (lightGreen.g + (primaryGreen.g - lightGreen.g) * ratio).round();
      final b =
          (lightGreen.b + (primaryGreen.b - lightGreen.b) * ratio).round();

      image.setPixel(x, y, img.ColorRgba8(r, g, b, 255));
    }
  }

  // Draw a stylized leaf/plant icon in white
  final centerX = size ~/ 2;
  final centerY = size ~/ 2;

  // Main leaf shape - large curved leaf
  drawLeaf(image, centerX, centerY - 50, 280, white, angle: -0.2);

  // Second smaller leaf
  drawLeaf(image, centerX - 100, centerY + 80, 180, white, angle: -0.8);

  // Third smaller leaf on right
  drawLeaf(image, centerX + 100, centerY + 80, 180, white, angle: 0.8);

  // Draw stem
  drawStem(image, centerX, centerY + 100, 300, 40, white);

  // Add a small circular accent (like a seed/sun)
  drawFilledCircle(image, centerX, centerY - 180, 60, white);

  // Add AI circuit pattern dots
  drawFilledCircle(image, centerX - 200, centerY - 100, 25, white);
  drawFilledCircle(image, centerX + 200, centerY - 100, 25, white);
  drawFilledCircle(image, centerX - 150, centerY + 200, 20, white);
  drawFilledCircle(image, centerX + 150, centerY + 200, 20, white);

  // Connect dots with lines (AI network pattern)
  drawThickLine(
      image, centerX - 200, centerY - 100, centerX, centerY - 180, 8, white);
  drawThickLine(
      image, centerX + 200, centerY - 100, centerX, centerY - 180, 8, white);

  // Save the icon
  final pngData = img.encodePng(image);
  final outputPath = 'assets/icons/launcher_icon.png';
  File(outputPath).writeAsBytesSync(pngData);

  print('✓ App icon created: $outputPath');
  print('✓ Size: ${size}x${size} pixels');
  print('');
  print('Now run: dart run flutter_launcher_icons');
}

void drawLeaf(img.Image image, int cx, int cy, int leafSize, img.Color color,
    {double angle = 0}) {
  // Draw a leaf shape using filled ellipse with rotation
  final cosA = cos(angle);
  final sinA = sin(angle);

  for (int dy = -leafSize; dy <= leafSize; dy++) {
    for (int dx = -leafSize ~/ 2; dx <= leafSize ~/ 2; dx++) {
      // Rotate point
      final rx = (dx * cosA - dy * sinA).round();
      final ry = (dx * sinA + dy * cosA).round();

      // Leaf equation: ellipse that tapers at ends
      final normalizedY = dy / leafSize;
      final width = (leafSize / 3) * (1 - normalizedY * normalizedY);

      if (dx.abs() <= width) {
        final px = cx + rx;
        final py = cy + ry;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          image.setPixel(px, py, color);
        }
      }
    }
  }
}

void drawStem(img.Image image, int cx, int startY, int height, int thickness,
    img.Color color) {
  for (int y = startY; y < startY + height && y < image.height; y++) {
    for (int x = cx - thickness ~/ 2; x <= cx + thickness ~/ 2; x++) {
      if (x >= 0 && x < image.width) {
        // Taper the stem
        final progress = (y - startY) / height;
        final currentThickness = thickness * (1 - progress * 0.5);
        if ((x - cx).abs() <= currentThickness / 2) {
          image.setPixel(x, y, color);
        }
      }
    }
  }
}

void drawFilledCircle(
    img.Image image, int cx, int cy, int radius, img.Color color) {
  for (int y = cy - radius; y <= cy + radius; y++) {
    for (int x = cx - radius; x <= cx + radius; x++) {
      if (x >= 0 && x < image.width && y >= 0 && y < image.height) {
        final distance = sqrt(pow(x - cx, 2) + pow(y - cy, 2));
        if (distance <= radius) {
          image.setPixel(x, y, color);
        }
      }
    }
  }
}

void drawThickLine(img.Image image, int x1, int y1, int x2, int y2,
    int thickness, img.Color color) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final steps = max(dx.abs(), dy.abs());

  if (steps == 0) return;

  for (int i = 0; i <= steps; i++) {
    final x = x1 + (dx * i / steps).round();
    final y = y1 + (dy * i / steps).round();

    // Draw thick point
    for (int ty = -thickness ~/ 2; ty <= thickness ~/ 2; ty++) {
      for (int tx = -thickness ~/ 2; tx <= thickness ~/ 2; tx++) {
        final px = x + tx;
        final py = y + ty;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          if (tx * tx + ty * ty <= (thickness / 2) * (thickness / 2)) {
            image.setPixel(px, py, color);
          }
        }
      }
    }
  }
}
