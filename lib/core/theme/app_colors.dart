import 'package:flutter/material.dart';

import 'accent_choice.dart';

/// CarDash Obsidian (dark) & Ceramic (light) design tokens.
///
/// Neutral graphite and porcelain architectural surfaces keep the chrome crisp
/// and glare-free while precision accent signals and tonal shortcut plates
/// carry visual hierarchy.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.canvasDeep,
    required this.surface,
    required this.surfaceStrong,
    required this.surfaceLayer,
    required this.border,
    required this.borderStrong,
    required this.borderBright,
    required this.ink,
    required this.inkMuted,
    required this.inkDim,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.shadow,
  });

  final Color canvas;
  final Color canvasDeep;
  final Color surface;
  final Color surfaceStrong;
  final Color surfaceLayer;
  final Color border;
  final Color borderStrong;
  final Color borderBright;
  final Color ink;
  final Color inkMuted;
  final Color inkDim;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color shadow;

  static const dark = AppColors(
    canvas: Color(0xFF07080B),
    canvasDeep: Color(0xFF030406),
    surface: Color(0xFF101318),
    surfaceStrong: Color(0xFF171B22),
    surfaceLayer: Color(0xFF212630),
    border: Color(0xFF1E232D),
    borderStrong: Color(0xFF2E3543),
    borderBright: Color(0xFF4F5A6E),
    ink: Color(0xFFF6F8FB),
    inkMuted: Color(0xFFA0A9B8),
    inkDim: Color(0xFF6B7484),
    accent: Color(0xFF38E5B8),
    accentInk: Color(0xFF041C16),
    accentSoft: Color(0xFF0F2D27),
    danger: Color(0xFFFF6B6B),
    dangerSoft: Color(0x26FF6B6B),
    warning: Color(0xFFFBBF24),
    shadow: Color(0xFF000000),
  );

  static const light = AppColors(
    canvas: Color(0xFFE6EBF3),
    canvasDeep: Color(0xFFD9E1EC),
    surface: Color(0xFFF4F7FB),
    surfaceStrong: Color(0xFFFFFFFF),
    surfaceLayer: Color(0xFFE4EBF3),
    border: Color(0xFFD1DAE7),
    borderStrong: Color(0xFFB7C4D6),
    borderBright: Color(0xFF74849B),
    ink: Color(0xFF0D1117),
    inkMuted: Color(0xFF465264),
    inkDim: Color(0xFF6E7B8F),
    accent: Color(0xFF0B7A5C),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFD6F1E8),
    danger: Color(0xFFC62828),
    dangerSoft: Color(0x1AC62828),
    warning: Color(0xFFB45E00),
    shadow: Color(0xFF0B1320),
  );

  bool get isDark => canvas.computeLuminance() < 0.35;

  /// Top-edge specular sheen used on elevated architectural panels.
  Color get topHighlight => isDark
      ? Colors.white.withValues(alpha: 0.11)
      : Colors.white.withValues(alpha: 0.92);

  static AppColors lightFor(AccentChoice accent) {
    return light.copyWith(
      accent: accent.lightAccent,
      accentInk: accent.lightInk,
      accentSoft: accent.lightSoft,
    );
  }

  static AppColors darkFor(AccentChoice accent) {
    final tint = accent.darkAccent;
    return dark.copyWith(
      // A faint accent lift in the backdrop keeps each accent present without
      // tinting neutral graphite panels or secondary typography.
      canvas: Color.alphaBlend(tint.withValues(alpha: 0.022), dark.canvas),
      canvasDeep: Color.alphaBlend(
        tint.withValues(alpha: 0.015),
        dark.canvasDeep,
      ),
      surface: Color.alphaBlend(tint.withValues(alpha: 0.012), dark.surface),
      surfaceStrong: Color.alphaBlend(
        tint.withValues(alpha: 0.010),
        dark.surfaceStrong,
      ),
      accent: accent.darkAccent,
      accentInk: accent.darkInk,
      accentSoft: accent.darkSoft,
    );
  }

  /// Passive instrument plinth: satin vertical depth and a 1 dp machined edge.
  BoxDecoration flatSurface({
    required double radius,
    double borderWidth = 1.0,
    Color? fill,
    Color? stroke,
  }) {
    final base = fill ?? surface;
    final top = isDark
        ? Color.alphaBlend(Colors.white.withValues(alpha: 0.026), base)
        : Color.alphaBlend(Colors.white.withValues(alpha: 0.72), base);
    final bottom = isDark
        ? Color.alphaBlend(Colors.black.withValues(alpha: 0.14), base)
        : Color.alphaBlend(canvasDeep.withValues(alpha: 0.18), base);
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [top, base, bottom],
        stops: const [0, 0.35, 1],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: stroke ?? border, width: borderWidth),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: shadow.withValues(alpha: 0.032),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
    );
  }

  /// Interactive touch surface: crisp top-lit anodized gradient, sharp 1 dp
  /// edge and a grounded contact + ambient shadow. [glow] adds a focused halo
  /// when selected or active.
  BoxDecoration raisedSurface({
    required double radius,
    double borderWidth = 1.0,
    Color? fill,
    Color? stroke,
    bool shadowed = true,
    Color? glow,
  }) {
    final base = fill ?? surfaceStrong;
    final top = isDark
        ? Color.alphaBlend(Colors.white.withValues(alpha: 0.075), base)
        : Color.alphaBlend(Colors.white.withValues(alpha: 0.85), base);
    final mid = base;
    final bottom = isDark
        ? Color.alphaBlend(Colors.black.withValues(alpha: 0.24), base)
        : Color.alphaBlend(canvasDeep.withValues(alpha: 0.28), base);
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [top, mid, bottom],
        stops: const [0, 0.32, 1],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: stroke ?? borderStrong, width: borderWidth),
      boxShadow: [
        if (shadowed) ...[
          BoxShadow(
            color: shadow.withValues(alpha: isDark ? 0.42 : 0.055),
            blurRadius: isDark ? 20 : 18,
            offset: const Offset(0, 8),
            spreadRadius: isDark ? -4 : -2,
          ),
          BoxShadow(
            color: shadow.withValues(alpha: isDark ? 0.28 : 0.045),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
        if (glow != null)
          BoxShadow(
            color: glow.withValues(alpha: isDark ? 0.26 : 0.16),
            blurRadius: 22,
            spreadRadius: -4,
          ),
      ],
    );
  }

  @override
  AppColors copyWith({
    Color? canvas,
    Color? canvasDeep,
    Color? surface,
    Color? surfaceStrong,
    Color? surfaceLayer,
    Color? border,
    Color? borderStrong,
    Color? borderBright,
    Color? ink,
    Color? inkMuted,
    Color? inkDim,
    Color? accent,
    Color? accentInk,
    Color? accentSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? shadow,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      canvasDeep: canvasDeep ?? this.canvasDeep,
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      surfaceLayer: surfaceLayer ?? this.surfaceLayer,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderBright: borderBright ?? this.borderBright,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkDim: inkDim ?? this.inkDim,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentSoft: accentSoft ?? this.accentSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warning: warning ?? this.warning,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasDeep: Color.lerp(canvasDeep, other.canvasDeep, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceStrong: Color.lerp(surfaceStrong, other.surfaceStrong, t)!,
      surfaceLayer: Color.lerp(surfaceLayer, other.surfaceLayer, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderBright: Color.lerp(borderBright, other.borderBright, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkDim: Color.lerp(inkDim, other.inkDim, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Full-bleed dashboard background used by every screen.
BoxDecoration homeBackground(AppColors colors, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final top = isDark
      ? Color.alphaBlend(Colors.white.withValues(alpha: 0.025), colors.canvas)
      : Color.alphaBlend(Colors.white.withValues(alpha: 0.35), colors.canvas);
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0, 0.45, 1],
      colors: [top, colors.canvas, colors.canvasDeep],
    ),
  );
}
