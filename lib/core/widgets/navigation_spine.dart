import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// Fixed left navigation rail on every subpage with a single Back tile.
class NavigationSpine extends StatelessWidget {
  const NavigationSpine({
    super.key,
    required this.onBack,
    this.backLabel = 'Back',
  });

  final VoidCallback onBack;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return SizedBox(
      width: l.spineWidth,
      child: Container(
        decoration: colors.flatSurface(
          radius: l.dp(20),
          borderWidth: l.dp(1.25),
        ),
        padding: EdgeInsets.all(l.dp(6)),
        child: Column(
          children: [
            SizedBox(
              height: l.dp(96),
              width: double.infinity,
              child: Pressable(
                onTap: onBack,
                semanticLabel: backLabel,
                pressedScale: 0.96,
                child: Container(
                  decoration: colors.raisedSurface(
                    radius: l.dp(14),
                    borderWidth: l.dp(1.25),
                    shadowed: false,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: l.dp(6),
                        vertical: l.dp(8),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            'assets/icons/arrow-left.svg',
                            size: l.dp(32),
                            color: colors.accent,
                          ),
                          SizedBox(height: l.dp(6)),
                          Text(
                            backLabel,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(18),
                              fontWeight: FontWeight.w700,
                              fontVariations: const [
                                FontVariation('wght', 700),
                              ],
                              height: 1.1,
                              color: colors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
