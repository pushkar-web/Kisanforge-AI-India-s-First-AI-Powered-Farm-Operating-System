import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

void main() async {
  print('🎨 Generating KisanForge AI launcher icon...');
  
  // Create a 1024x1024 icon (will be scaled down by flutter_launcher_icons)
  final int size = 1024;
  final image = img.Image(width: size, height: size);
  
  // Colors
  final green1 = img.ColorRgba8(34, 197, 94, 255);    // #22C55E - Primary green
  final green2 = img.ColorRgba8(22, 163, 74, 255);    // #16A34A - Darker green
  final white = img.ColorRgba8(255, 255, 255, 255);
  final gold = img.ColorRgba8(251, 191, 36, 255);     // #FBBF24 - Golden sun
  
  // Draw gradient background
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      // Radial gradient from center
      final dx = x - size / 2;
      final dy = y - size / 2;
      final distance = (dx * dx + dy * dy) / (size * size / 4);
      final t = distance.clamp(0.0, 1.0);
      
      final r = ((1 - t) * green1.r + t * green2.r).toInt();
      final g = ((1 - t) * green1.g + t * green2.g).toInt();
      final b = ((1 - t) * green1.b + t * green2.b).toInt();
      
      image.setPixel(x, y, img.ColorRgba8(r, g, b, 255));
    }
  }
  
  // Draw rounded rectangle background (with rounded corners)
  final cornerRadius = size * 0.18;
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      // Check corners
      bool inCorner = false;
      
      // Top-left corner
      if (x < cornerRadius && y < cornerRadius) {
        final dx = cornerRadius - x;
        final dy = cornerRadius - y;
        if (dx * dx + dy * dy > cornerRadius * cornerRadius) inCorner = true;
      }
      // Top-right corner
      if (x > size - cornerRadius && y < cornerRadius) {
        final dx = x - (size - cornerRadius);
        final dy = cornerRadius - y;
        if (dx * dx + dy * dy > cornerRadius * cornerRadius) inCorner = true;
      }
      // Bottom-left corner
      if (x < cornerRadius && y > size - cornerRadius) {
        final dx = cornerRadius - x;
        final dy = y - (size - cornerRadius);
        if (dx * dx + dy * dy > cornerRadius * cornerRadius) inCorner = true;
      }
      // Bottom-right corner
      if (x > size - cornerRadius && y > size - cornerRadius) {
        final dx = x - (size - cornerRadius);
        final dy = y - (size - cornerRadius);
        if (dx * dx + dy * dy > cornerRadius * cornerRadius) inCorner = true;
      }
      
      if (inCorner) {
        image.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0)); // Transparent
      }
    }
  }
  
  // Draw a stylized wheat/plant icon in the center
  final centerX = size ~/ 2;
  final centerY = size ~/ 2;
  
  // Draw main stem
  final stemWidth = size * 0.04;
  final stemHeight = size * 0.45;
  final stemTop = centerY - (stemHeight * 0.4).toInt();
  final stemBottom = centerY + (stemHeight * 0.6).toInt();
  
  for (int y = stemTop; y < stemBottom; y++) {
    for (int x = (centerX - stemWidth / 2).toInt(); x < (centerX + stemWidth / 2).toInt(); x++) {
      if (x >= 0 && x < size && y >= 0 && y < size) {
        image.setPixel(x, y, white);
      }
    }
  }
  
  // Draw leaves/wheat grains (3 on each side)
  void drawLeaf(int startX, int startY, double angle, double length, double width) {
    for (double t = 0; t < 1; t += 0.01) {
      final x = startX + (length * t * (angle > 0 ? 1 : -1)).toInt();
      final y = startY - (length * t * 0.5).toInt();
      final w = (width * (1 - t * 0.7)).toInt();
      
      for (int dy = -w; dy <= w; dy++) {
        final px = x;
        final py = y + dy;
        if (px >= 0 && px < size && py >= 0 && py < size) {
          image.setPixel(px, py, white);
        }
      }
    }
  }
  
  // Left leaves
  drawLeaf(centerX - 10, stemTop + 60, -1, size * 0.12, size * 0.025);
  drawLeaf(centerX - 10, stemTop + 140, -1, size * 0.15, size * 0.03);
  drawLeaf(centerX - 10, stemTop + 220, -1, size * 0.12, size * 0.025);
  
  // Right leaves
  drawLeaf(centerX + 10, stemTop + 100, 1, size * 0.12, size * 0.025);
  drawLeaf(centerX + 10, stemTop + 180, 1, size * 0.15, size * 0.03);
  drawLeaf(centerX + 10, stemTop + 260, 1, size * 0.12, size * 0.025);
  
  // Draw sun/AI circle at top
  final sunRadius = size * 0.08;
  final sunCenterY = stemTop - sunRadius.toInt() - 20;
  
  for (int y = (sunCenterY - sunRadius).toInt(); y < (sunCenterY + sunRadius).toInt(); y++) {
    for (int x = (centerX - sunRadius).toInt(); x < (centerX + sunRadius).toInt(); x++) {
      final dx = x - centerX;
      final dy = y - sunCenterY;
      if (dx * dx + dy * dy < sunRadius * sunRadius) {
        image.setPixel(x, y, gold);
      }
    }
  }
  
  // Draw sun rays
  for (int i = 0; i < 8; i++) {
    final angle = i * 3.14159 / 4;
    final rayLength = size * 0.05;
    final rayStart = sunRadius + 10;
    
    for (double t = 0; t < 1; t += 0.02) {
      final x = centerX + ((rayStart + rayLength * t) * (i < 4 ? 1 : -1) * (i % 2 == 0 ? 0.7 : 1) * (angle < 3.14 ? 1 : -1)).toInt();
      final y = sunCenterY + ((rayStart + rayLength * t) * (i < 2 || i > 5 ? -1 : 1) * 0.7).toInt();
      
      for (int dy = -3; dy <= 3; dy++) {
        for (int dx = -3; dx <= 3; dx++) {
          if (x + dx >= 0 && x + dx < size && y + dy >= 0 && y + dy < size) {
            image.setPixel(x + dx, y + dy, gold);
          }
        }
      }
    }
  }
  
  // Save the image
  final pngBytes = img.encodePng(image);
  final outputPath = 'assets/icons/launcher_icon.png';
  final file = File(outputPath);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(pngBytes);
  
  print('✅ Icon generated at $outputPath');
  print('📱 Run: flutter pub run flutter_launcher_icons');
}
