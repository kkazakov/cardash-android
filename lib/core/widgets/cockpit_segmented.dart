import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'pressable.dart';

class CockpitSegmentOption {
  const CockpitSegmentOption({
    required this.value,
    required this.label,
    this.sublabel,
  });

  final String value;
  final String label;
  final String? sublabel;
}

/// Segmented control for source and mode choices.
class CockpitSegmented extends StatelessWidget {
  const CockpitSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.expand = true,
    this.enabled = true,
    this.optionHeight,
    this.labelSize,
    this.sublabelSize,
  });

  final List<CockpitSegmentOption> options;
  final String selected;
  final ValueChanged<String>? onSelected;
  final bool expand;
  final bool enabled;
  final double? optionHeight;
  final double? labelSize;
  final double? sublabelSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final active = enabled && onSelected != null;
    final h = optionHeight ?? l.dp(52);
    final labelFont = labelSize ?? l.sp(21);
    final subFont = sublabelSize ?? l.sp(15);
    final items = <Widget>[];
    for (var i = 0; i < options.length; i++) {
      final option = options[i];
      final isSelected = option.value == selected;
      final item = Pressable(
        onTap: active ? () => onSelected!(option.value) : null,
        semanticLabel: option.label,
        pressedScale: 0.97,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          height: h,
          padding: EdgeInsets.symmetric(horizontal: l.dp(12)),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        Colors.white.withValues(alpha: 0.15),
                        colors.accent,
                      ),
                      colors.accent,
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(l.dp(10)),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.accent.withValues(
                        alpha: colors.isDark ? 0.24 : 0.18,
                      ),
                      blurRadius: l.dp(12),
                      spreadRadius: -2,
                      offset: Offset(0, l.dp(2)),
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  option.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: labelFont,
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1.1,
                    color: isSelected
                        ? colors.accentInk
                        : (active ? colors.inkMuted : colors.inkDim),
                  ),
                ),
                if (option.sublabel != null) ...[
                  SizedBox(height: l.dp(2)),
                  Text(
                    option.sublabel!,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: subFont,
                      fontWeight: FontWeight.w500,
                      fontVariations: const [FontVariation('wght', 500)],
                      height: 1.1,
                      color: isSelected
                          ? colors.accentInk.withValues(alpha: 0.78)
                          : colors.inkDim,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      if (expand) {
        items.add(Expanded(child: item));
      } else {
        items.add(item);
        if (i < options.length - 1) items.add(SizedBox(width: l.dp(4)));
      }
    }

    return Opacity(
      opacity: active ? 1 : 0.5,
      child: Container(
        padding: EdgeInsets.all(l.dp(4)),
        decoration: BoxDecoration(
          color: colors.isDark
              ? Color.alphaBlend(
                  Colors.black.withValues(alpha: 0.35),
                  colors.surface,
                )
              : colors.surfaceLayer,
          borderRadius: BorderRadius.circular(l.dp(14)),
          border: Border.all(color: colors.borderStrong, width: l.dp(1.0)),
        ),

        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: items,
        ),
      ),
    );
  }
}
