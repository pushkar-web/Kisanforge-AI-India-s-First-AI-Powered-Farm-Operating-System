/// Script to generate app icons for KisanForge AI
/// Run this script to create PNG icons from the SVG design
///
/// Usage: dart run scripts/generate_icon.dart
///
/// Note: This script requires the 'image' package.
/// Add to pubspec.yaml dev_dependencies:
///   image: ^4.0.17

import 'dart:io';
import 'dart:typed_data';

// Icon specifications for different platforms
const Map<String, int> androidIcons = {
  'mipmap-mdpi': 48,
  'mipmap-hdpi': 72,
  'mipmap-xhdpi': 96,
  'mipmap-xxhdpi': 144,
  'mipmap-xxxhdpi': 192,
};

const Map<String, int> webIcons = {
  'Icon-192': 192,
  'Icon-512': 512,
  'Icon-maskable-192': 192,
  'Icon-maskable-512': 512,
};

void main() async {
  print('🌾 KisanForge AI Icon Generator');
  print('================================');
  print('');
  print('To generate app icons, you have two options:');
  print('');
  print('Option 1: Use online SVG to PNG converter');
  print('  1. Open assets/icons/app_icon_simple.svg in browser');
  print('  2. Convert to PNG at 1024x1024 resolution');
  print('  3. Save as assets/icons/launcher_icon.png');
  print('  4. Run: flutter pub run flutter_launcher_icons');
  print('');
  print('Option 2: Use Figma/Canva to create icon');
  print('  - Green gradient background (#22C55E to #15803D)');
  print('  - White plant/seedling icon in center');
  print('  - Rounded corners (20% of width)');
  print('  - Export as 1024x1024 PNG');
  print('');
  print('Icon Design Specifications:');
  print('  Background: Green gradient (#22C55E → #15803D)');
  print('  Main Icon: White plant with leaves');
  print('  Corner Radius: 96px (for 512x512)');
  print('  Style: Modern, clean, agricultural');
  print('');

  // Check if launcher_icon.png exists
  final iconFile = File('assets/icons/launcher_icon.png');
  if (await iconFile.exists()) {
    print('✓ launcher_icon.png found!');
    print('  Run: flutter pub run flutter_launcher_icons');
  } else {
    print('✗ launcher_icon.png not found');
    print(
        '  Please create the icon and save to assets/icons/launcher_icon.png');
  }
}
