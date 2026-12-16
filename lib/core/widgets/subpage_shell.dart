import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'subpage_header.dart';

/// Standard subpage frame: header with Back/title/status ribbon, then body
/// using the full available width.
class SubpageShell extends StatelessWidget {
  const SubpageShell({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.center,
    this.backLabel = 'Back',
    this.onBack,
    this.titleSize = 46,
  });

  final String title;
  final String? subtitle;
  final Widget? center;
  final Widget body;
  final String backLabel;
  final VoidCallback? onBack;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: colors.canvas,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(decoration: homeBackground(colors, brightness)),
          ),
          Positioned(
            top: -260,
            right: -180,
            child: IgnorePointer(
              child: Container(
                width: 660,
                height: 660,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      colors.accent.withValues(
                        alpha: brightness == Brightness.dark ? 0.065 : 0.04,
                      ),
                      colors.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: l.outerHorizontal,
                vertical: l.outerVertical,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SubpageHeader(
                    title: title,
                    subtitle: subtitle,
                    center: center,
                    titleSize: titleSize,
                    backLabel: backLabel,
                    onBack: onBack ?? () => Navigator.of(context).maybePop(),
                  ),
                  SizedBox(height: l.gap),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
