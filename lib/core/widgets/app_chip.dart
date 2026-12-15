import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/accent_choice.dart';
import 'app_icon.dart';
import 'app_icon_image.dart';

/// App icon chip: real icon bytes when available, otherwise a stable tonal
/// glyph plate derived from the package name.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.size,
    this.iconBytes,
    this.fallbackIconAsset = 'assets/icons/app-window.svg',
    this.seed = '',
  });

  final double size;
  final Uint8List? iconBytes;
  final String fallbackIconAsset;
  final String seed;

  @override
  Widget build(BuildContext context) {
    if (iconBytes != null && iconBytes!.isNotEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: AppIconImage(bytes: iconBytes, size: size),
      );
    }
    final brightness = Theme.of(context).brightness;
    final index =
        seed.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
        AccentChoice.values.length;
    final tint = AccentChoice.values[index];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.softFor(brightness),
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      alignment: Alignment.center,
      child: AppIcon(
        fallbackIconAsset,
        size: size * 0.54,
        color: tint.accentFor(brightness),
      ),
    );
  }
}
