import 'package:flutter/widgets.dart';

/// Responsive dimensions for the three supported tablet tiers.
@immutable
class LayoutScale {
  const LayoutScale({
    required this.scale,
    required this.outerHorizontal,
    required this.outerVertical,
    required this.gap,
    required this.spineWidth,
    required this.headerHeight,
    required this.ribbonHeight,
    required this.homeLeftWidth,
    this.isCompact = false,
  });

  final double scale;
  final double outerHorizontal;
  final double outerVertical;
  final double gap;
  final double spineWidth;
  final double headerHeight;
  final double ribbonHeight;
  final double homeLeftWidth;
  final bool isCompact;

  /// Standard 10-inch 1280×800 tier.
  static const standard = LayoutScale(
    scale: 1.0,
    outerHorizontal: 18,
    outerVertical: 16,
    gap: 12,
    spineWidth: 96,
    headerHeight: 84,
    ribbonHeight: 74,
    homeLeftWidth: 492,
  );

  /// Wide 16:9 1280×720 tier.
  static const wide = LayoutScale(
    scale: 0.92,
    outerHorizontal: 16,
    outerVertical: 12,
    gap: 11,
    spineWidth: 88,
    headerHeight: 74,
    ribbonHeight: 64,
    homeLeftWidth: 464,
  );

  /// Compact 1024×600 tier, including lower-resolution 10-inch head units.
  static const compact = LayoutScale(
    scale: 0.82,
    outerHorizontal: 12,
    outerVertical: 10,
    gap: 10,
    spineWidth: 78,
    headerHeight: 66,
    ribbonHeight: 60,
    homeLeftWidth: 404,
    isCompact: true,
  );

  factory LayoutScale.fromSize(Size size) {
    if (size.width >= 1120 && size.height >= 740) return standard;
    if (size.width >= 1120 && size.height < 740) return wide;
    return compact;
  }

  static LayoutScale of(BuildContext context) {
    return LayoutScale.fromSize(MediaQuery.sizeOf(context));
  }

  /// Scales a logical dp dimension from the 1280×800 base design.
  double dp(double value) => value * scale;

  /// Scales a font size from the 1280×800 base design while keeping captions
  /// readable at dashboard distance on the compact tier. Negative tracking
  /// values are returned unscaled in sign, as expected by [TextStyle].
  double sp(double value) {
    final scaled = value * scale;
    if (value > 0 && scaled < 16) return 16;
    return scaled;
  }
}

extension LayoutScaleContext on BuildContext {
  LayoutScale get layout => LayoutScale.of(this);
}
