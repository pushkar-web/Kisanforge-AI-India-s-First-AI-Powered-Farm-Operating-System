/// KisanForge AI - Placeholder Icon Generator
/// Creates a simple green icon placeholder until the final icon is ready

import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

void main() async {
  print('🌱 Generating KisanForge AI App Icons...\n');

  // Create a 1024x1024 icon
  final int size = 1024;
  final image = img.Image(width: size, height: size);

  // Colors
  final greenStart = img.ColorRgba8(34, 197, 94, 255); // #22C55E
  final greenEnd = img.ColorRgba8(21, 128, 61, 255); // #15803D
  final white = img.ColorRgba8(255, 255, 255, 255);

  // Fill with gradient
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      // Diagonal gradient
      final t = (x + y) / (2 * size);
      final r = (greenStart.r * (1 - t) + greenEnd.r * t).round();
      final g = (greenStart.g * (1 - t) + greenEnd.g * t).round();
      final b = (greenStart.b * (1 - t) + greenEnd.b * t).round();

      // Check if within rounded rectangle
      final cornerRadius = size * 0.2;
      if (_isInRoundedRect(x, y, size, size, cornerRadius)) {
        image.setPixel(x, y, img.ColorRgba8(r, g, b, 255));
      } else {
        image.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0));
      }
    }
  }

  // Draw a simple plant icon in the center
  _drawPlantIcon(image, size, white);

  // Save the icon
  final pngBytes = img.encodePng(image);
  await File('assets/icons/launcher_icon.png').writeAsBytes(pngBytes);

  print('✅ Created: assets/icons/launcher_icon.png');
  print('\n🚀 Now run: flutter pub run flutter_launcher_icons');
}

bool _isInRoundedRect(int x, int y, int width, int height, double radius) {
  // Check corners
  if (x < radius && y < radius) {
    return _isInCircle(x, y, radius, radius, radius);
  }
  if (x >= width - radius && y < radius) {
    return _isInCircle(x, y, width - radius, radius, radius);
  }
  if (x < radius && y >= height - radius) {
    return _isInCircle(x, y, radius, height - radius, radius);
  }
  if (x >= width - radius && y >= height - radius) {
    return _isInCircle(x, y, width - radius, height - radius, radius);
  }
  return true;
}

bool _isInCircle(int x, int y, double cx, double cy, double r) {
  final dx = x - cx;
  final dy = y - cy;
  return dx * dx + dy * dy <= r * r;
}

void _drawPlantIcon(img.Image image, int size, img.Color color) {
  final centerX = size ~/ 2;
  final centerY = size ~/ 2;

  // Draw stem
  final stemWidth = size ~/ 20;
  final stemHeight = size ~/ 3;
  for (int y = centerY - stemHeight ~/ 4; y < centerY + stemHeight; y++) {
    for (int x = centerX - stemWidth ~/ 2; x < centerX + stemWidth ~/ 2; x++) {
      image.setPixel(x, y, color);
    }
  }

  // Draw left leaf
  _drawLeaf(
      image, centerX - size ~/ 8, centerY - size ~/ 10, size ~/ 6, -0.5, color);

  // Draw right leaf
  _drawLeaf(
      image, centerX + size ~/ 8, centerY - size ~/ 10, size ~/ 6, 0.5, color);

  // Draw top sprout
  _drawSprout(image, centerX, centerY - stemHeight ~/ 3, size ~/ 10, color);
}

void _drawLeaf(img.Image image, int x, int y, int leafSize, double angle,
    img.Color color) {
  for (int dy = -leafSize; dy < leafSize; dy++) {
    for (int dx = -leafSize; dx < leafSize; dx++) {
      final rotX = (dx * 0.866 - dy * angle).round();
      final rotY = (dx * angle + dy * 0.866).round();
      final dist = (rotX * rotX / (leafSize * leafSize * 0.5) +
          rotY * rotY / (leafSize * leafSize * 2));
      if (dist < 1) {
        final px = x + dx;
        final py = y + dy;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          image.setPixel(px, py, color);
        }
      }
    }
  }
}

void _drawSprout(
    img.Image image, int x, int y, int sproutSize, img.Color color) {
  for (int dy = -sproutSize * 2; dy < sproutSize; dy++) {
    for (int dx = -sproutSize; dx < sproutSize; dx++) {
      final dist = dx * dx / (sproutSize * sproutSize * 0.3) +
          dy * dy / (sproutSize * sproutSize * 1.5);
      if (dist < 1) {
        final px = x + dx;
        final py = y + dy;
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          image.setPixel(px, py, color);
        }
      }
    }
  }
}
