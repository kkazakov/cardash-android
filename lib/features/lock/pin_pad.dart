import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/pressable.dart';

/// Four status dots for PIN entry.
class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    this.error = false,
  });

  final int length;
  final int filled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final dot = l.dp(24);
    final gap = l.dp(16);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < length; index++) ...[
          if (index > 0) SizedBox(width: gap),
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            width: dot,
            height: dot,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: index < filled
                  ? (error ? colors.danger : colors.accent)
                  : colors.surfaceLayer,
              border: Border.all(
                color: index < filled
                    ? (error ? colors.danger : colors.accent)
                    : colors.borderStrong,
                width: l.dp(2),
              ),
              boxShadow: index < filled
                  ? [
                      BoxShadow(
                        color: (error ? colors.danger : colors.accent)
                            .withValues(alpha: colors.isDark ? 0.28 : 0.18),
                        blurRadius: l.dp(10),
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}

/// 3×4 numeric keypad shared by Lock and PIN setup.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    final gap = l.dp(10);
    final rows = <List<String>>[
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    Widget rowWidget(List<Widget> children) {
      return Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(child: children[i]),
          ],
        ],
      );
    }

    final columns = Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: rowWidget([
                for (final digit in rows[r])
                  _DigitButton(
                    label: digit,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onDigit(digit);
                    },
                  ),
              ]),
            ),
          ),
        ],
        Expanded(
          child: rowWidget([
            const SizedBox.expand(),
            _DigitButton(
              label: '0',
              onTap: () {
                HapticFeedback.selectionClick();
                onDigit('0');
              },
            ),
            _BackspaceButton(
              onTap: () {
                HapticFeedback.selectionClick();
                onBackspace();
              },
            ),
          ]),
        ),
      ],
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 140),
      opacity: enabled ? 1 : 0.42,
      child: IgnorePointer(
        ignoring: !enabled,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.hasBoundedHeight) return columns;
            return SizedBox(height: l.dp(108) * 4 + gap * 3, child: columns);
          },
        ),
      ),
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Digit $label',
      pressedScale: 0.95,
      child: Container(
        alignment: Alignment.center,
        decoration: colors.raisedSurface(
          radius: l.dp(16),
          borderWidth: l.dp(1.0),
          shadowed: true,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.all(l.dp(6)),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(44),
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
                height: 1,
                color: colors.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackspaceButton extends StatelessWidget {
  const _BackspaceButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Delete digit',
      pressedScale: 0.95,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                colors.accent.withValues(alpha: colors.isDark ? 0.22 : 0.14),
                colors.accentSoft,
              ),
              colors.accentSoft,
            ],
          ),
          borderRadius: BorderRadius.circular(l.dp(16)),
          border: Border.all(
            color: colors.accent.withValues(alpha: colors.isDark ? 0.32 : 0.24),
            width: l.dp(1.0),
          ),
        ),
        child: Icon(
          Icons.backspace_outlined,
          size: l.dp(38),
          color: colors.accent,
        ),
      ),
    );
  }
}
