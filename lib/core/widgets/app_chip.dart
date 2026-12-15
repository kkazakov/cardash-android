import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/accent_choice.dart';
import '../theme/app_colors.dart';
import 'app_icon.dart';
import 'app_icon_image.dart';

/// App icon chip: real icon bytes when available, otherwise a colored square
/// with a white glyph. Matches the Horizon App Deck and picker cards.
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
    final colors = context.colors;
    if (iconBytes != null && iconBytes!.isNotEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: AppIconImage(bytes: iconBytes, size: size),
      );
    }
    final brightness = Theme.of(context).brightness;
    final palette = [
      for (final choice in const [
        AccentChoice.green,
        AccentChoice.blue,
        AccentChoice.amber,
        AccentChoice.rose,
        AccentChoice.violet,
        AccentChoice.teal,
      ])
        choice.accentFor(brightness),
    ];
    final index = seed.isEmpty
        ? 0
        : seed.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
              palette.length;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette[index],
        borderRadius: BorderRadius.circular(size * 0.27),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.22),
            blurRadius: size * 0.14,
            offset: Offset(0, size * 0.05),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: AppIcon(fallbackIconAsset, size: size * 0.52, color: Colors.white),
    );
  }
}
