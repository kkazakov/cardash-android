import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Compact three-bar accent equalizer shown on an active tile. It is a
/// decorative indicator, not a real audio analyser.
class MusicEqualizer extends StatefulWidget {
  const MusicEqualizer({super.key, this.compact = false});

  final bool compact;

  @override
  State<MusicEqualizer> createState() => _MusicEqualizerState();
}

class _MusicEqualizerState extends State<MusicEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = widget.compact ? 18.0 : 24.0;
    final width = widget.compact ? 22.0 : 28.0;
    final minBar = height * 0.38;
    final maxBar = height * 0.94;
    final barWidth = widget.compact ? 4.0 : 5.0;
    const phases = <double>[0.0, 2.1, 4.2];

    return Semantics(
      label: 'Music playing',
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final phase = _controller.value * 2 * math.pi;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final offset in phases)
                  SizedBox(
                    width: barWidth,
                    height:
                        minBar +
                        (maxBar - minBar) *
                            ((math.sin(phase + offset) + 1) / 2),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: BorderRadius.circular(barWidth),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
