import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/layout_scale.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/cockpit_panel.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/media_playback.dart';
import '../../../data/models/system_status.dart';
import 'marquee_text.dart';

/// Media deck: cover + title/artist, transport controls and volume fader.
/// Preserves long-press diagnostics, the fixed-volume banner and the
/// unconfirmed `%?` indicator.
class MediaDeck extends StatefulWidget {
  const MediaDeck({
    super.key,
    required this.volume,
    required this.onSetVolume,
    required this.onToggleMute,
    required this.isMusicPlaying,
    required this.onPlayPause,
    required this.media,
    this.onPrevious,
    this.onNext,
    this.diagnostics,
    this.onToggleDiagnostics,
    this.unconfirmed = false,
  });

  final VolumeInfo volume;
  final ValueChanged<int> onSetVolume;
  final VoidCallback onToggleMute;
  final bool isMusicPlaying;
  final VoidCallback onPlayPause;
  final MediaPlayback media;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String? diagnostics;
  final VoidCallback? onToggleDiagnostics;
  final bool unconfirmed;

  @override
  State<MediaDeck> createState() => _MediaDeckState();
}

class _MediaDeckState extends State<MediaDeck> {
  double? _dragValue;

  int get _max => widget.volume.max <= 0 ? 15 : widget.volume.max;
  int get _value => widget.volume.index.clamp(0, _max);
  bool get _muted => _value == 0;
  bool get _fixed => !widget.volume.isControllable;
  int get _percent => ((_value / _max) * 100).round();

  String get _title {
    final title = widget.media.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    return 'Nothing playing';
  }

  String get _artist {
    final artist = widget.media.artist?.trim();
    if (artist != null && artist.isNotEmpty) return artist;
    if (widget.media.hasTitle) return '';
    return 'Open Music to start';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.hasBoundedWidth ? constraints.maxWidth : 500.0;
        final maxH = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : 376.0;
        final s = math
            .min(1.0, math.min((maxW - 40) / 456, (maxH - 32) / 340))
            .clamp(0.56, 1.0);
        final displayValue = (_dragValue ?? _value.toDouble())
            .clamp(0, _max.toDouble())
            .toDouble();
        final title = _title;
        final artist = _artist;
        final hasTitle = widget.media.hasTitle;
        final kicker = hasTitle
            ? (widget.isMusicPlaying ? 'Now playing' : 'Paused')
            : 'Now playing';

        final stepWidth = math.max(46.0, 66 * s);
        final stepHeight = math.max(46.0, 64 * s);

        return CockpitPanel(
          radius: 22,
          padding: EdgeInsets.symmetric(horizontal: 20 * s, vertical: 16 * s),
          child: Center(
            child: SizedBox(
              height: 340 * s,
              width: double.infinity,
              child: Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Row 1: cover + title / artist
                      SizedBox(
                        height: 150 * s,
                        child: Row(
                          children: [
                            _CoverArt(
                              size: 132 * s,
                              scale: s,
                              hasTitle: hasTitle,
                            ),
                            SizedBox(width: 16 * s),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (hasTitle) ...[
                                        Container(
                                          width: 7 * s,
                                          height: 7 * s,
                                          decoration: BoxDecoration(
                                            color: widget.isMusicPlaying
                                                ? colors.accent
                                                : colors.inkDim,
                                            shape: BoxShape.circle,
                                            boxShadow: widget.isMusicPlaying
                                                ? [
                                                    BoxShadow(
                                                      color: colors.accent
                                                          .withValues(
                                                            alpha: 0.55,
                                                          ),
                                                      blurRadius: 6 * s,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                        ),
                                        SizedBox(width: 7 * s),
                                      ],
                                      Flexible(
                                        child: Text(
                                          kicker,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'Manrope',
                                            fontSize: LayoutScale.scaledFont(
                                              17,
                                              s,
                                            ),
                                            fontWeight: FontWeight.w700,
                                            fontVariations: const [
                                              FontVariation('wght', 700),
                                            ],
                                            height: 1.1,
                                            color: hasTitle
                                                ? colors.accent
                                                : colors.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4 * s),
                                  SizedBox(
                                    height: 38 * s,
                                    child: MarqueeText(
                                      text: title,
                                      animate:
                                          widget.isMusicPlaying && hasTitle,
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: LayoutScale.scaledFont(
                                          31,
                                          s,
                                          22,
                                        ),
                                        fontWeight: FontWeight.w700,
                                        fontVariations: const [
                                          FontVariation('wght', 700),
                                        ],
                                        height: 1.1,
                                        letterSpacing: -0.7 * s,
                                        color: colors.ink,
                                      ),
                                    ),
                                  ),
                                  if (artist.isNotEmpty) ...[
                                    SizedBox(height: 4 * s),
                                    Text(
                                      artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: LayoutScale.scaledFont(21, s),
                                        fontWeight: FontWeight.w500,
                                        fontVariations: const [
                                          FontVariation('wght', 500),
                                        ],
                                        height: 1.15,
                                        color: colors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Row 2: transport
                      SizedBox(
                        height: 96 * s,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _CircleControlButton(
                              asset: 'assets/icons/skip-back.svg',
                              semanticLabel: 'Previous track',
                              size: 70 * s,
                              iconSize: 30 * s,
                              onTap: widget.onPrevious,
                              scale: s,
                            ),
                            SizedBox(width: 22 * s),
                            Pressable(
                              onTap: widget.onPlayPause,
                              semanticLabel: widget.isMusicPlaying
                                  ? 'Pause music'
                                  : 'Play music',
                              pressedScale: 0.94,
                              child: Container(
                                width: 92 * s,
                                height: 92 * s,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color.alphaBlend(
                                        Colors.white.withValues(
                                          alpha: colors.isDark ? 0.20 : 0.16,
                                        ),
                                        colors.accent,
                                      ),
                                      colors.accent,
                                      Color.alphaBlend(
                                        Colors.black.withValues(alpha: 0.10),
                                        colors.accent,
                                      ),
                                    ],
                                    stops: const [0, 0.55, 1],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(
                                      alpha: colors.isDark ? 0.24 : 0.18,
                                    ),
                                    width: math.max(1, 1.2 * s),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colors.accent.withValues(
                                        alpha: colors.isDark ? 0.36 : 0.26,
                                      ),
                                      blurRadius: 24 * s,
                                      spreadRadius: -4,
                                      offset: Offset(0, 6 * s),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  widget.isMusicPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 44 * s,
                                  color: colors.accentInk,
                                ),
                              ),
                            ),
                            SizedBox(width: 22 * s),
                            _CircleControlButton(
                              asset: 'assets/icons/skip-forward.svg',
                              semanticLabel: 'Next track',
                              size: 70 * s,
                              iconSize: 30 * s,
                              onTap: widget.onNext,
                              scale: s,
                            ),
                          ],
                        ),
                      ),
                      // Row 3: volume fader
                      SizedBox(
                        height: 86 * s,
                        child: _fixed
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: math.max(26, 32 * s),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Volume',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'Manrope',
                                              fontSize: LayoutScale.scaledFont(
                                                18,
                                                s,
                                              ),
                                              fontWeight: FontWeight.w600,
                                              fontVariations: const [
                                                FontVariation('wght', 600),
                                              ],
                                              height: 1.1,
                                              color: colors.inkMuted,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8 * s),
                                        Text(
                                          '$_percent%${widget.unconfirmed ? '?' : ''}',
                                          style: TextStyle(
                                            fontFamily: 'Manrope',
                                            fontSize: LayoutScale.scaledFont(
                                              30,
                                              s,
                                              20,
                                            ),
                                            fontWeight: FontWeight.w700,
                                            fontVariations: const [
                                              FontVariation('wght', 700),
                                            ],
                                            height: 1,
                                            color: colors.ink,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 4 * s),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: colors.flatSurface(
                                        radius: 12 * s,
                                        borderWidth: math.max(1, 1.25 * s),
                                        fill: colors.surfaceStrong,
                                        stroke: colors.borderStrong,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10 * s,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Volume is controlled by the car',
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontFamily: 'Manrope',
                                            fontSize: LayoutScale.scaledFont(
                                              16,
                                              s,
                                            ),
                                            fontWeight: FontWeight.w500,
                                            fontVariations: const [
                                              FontVariation('wght', 500),
                                            ],
                                            color: colors.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  _StepControlButton(
                                    icon: Icons.remove_rounded,
                                    semanticLabel: 'Volume down',
                                    width: stepWidth,
                                    height: stepHeight,
                                    scale: s,
                                    onTap: () => widget.onSetVolume(_value - 1),
                                  ),
                                  SizedBox(width: 10 * s),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          excludeFromSemantics: true,
                                          onLongPress:
                                              widget.onToggleDiagnostics,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        'Volume',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontFamily: 'Manrope',
                                                          fontSize:
                                                              LayoutScale.scaledFont(
                                                                18,
                                                                s,
                                                              ),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontVariations:
                                                              const [
                                                                FontVariation(
                                                                  'wght',
                                                                  600,
                                                                ),
                                                              ],
                                                          height: 1.1,
                                                          color:
                                                              colors.inkMuted,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 6 * s),
                                                    Pressable(
                                                      onTap:
                                                          widget.onToggleMute,
                                                      semanticLabel: _muted
                                                          ? 'Unmute'
                                                          : 'Mute',
                                                      child: AppIcon(
                                                        _muted
                                                            ? 'assets/icons/volume-x.svg'
                                                            : 'assets/icons/volume-2.svg',
                                                        size: math.max(
                                                          22,
                                                          24 * s,
                                                        ),
                                                        color: _muted
                                                            ? colors.accent
                                                            : colors.inkMuted,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(width: 6 * s),
                                              Text(
                                                '$_percent%${widget.unconfirmed ? '?' : ''}',
                                                style: TextStyle(
                                                  fontFamily: 'Manrope',
                                                  fontSize:
                                                      LayoutScale.scaledFont(
                                                        30,
                                                        s,
                                                        20,
                                                      ),
                                                  fontWeight: FontWeight.w700,
                                                  fontVariations: const [
                                                    FontVariation('wght', 700),
                                                  ],
                                                  height: 1,
                                                  color: colors.ink,
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 2 * s),
                                        Expanded(
                                          child: GestureDetector(
                                            behavior:
                                                HitTestBehavior.translucent,
                                            excludeFromSemantics: true,
                                            onLongPress:
                                                widget.onToggleDiagnostics,
                                            child: SliderTheme(
                                              data: SliderTheme.of(context)
                                                  .copyWith(
                                                    trackHeight: math.max(
                                                      7,
                                                      10 * s,
                                                    ),
                                                    thumbShape:
                                                        RoundSliderThumbShape(
                                                          enabledThumbRadius:
                                                              math.max(
                                                                9,
                                                                12 * s,
                                                              ),
                                                          elevation: 2,
                                                        ),
                                                    overlayShape:
                                                        RoundSliderOverlayShape(
                                                          overlayRadius: math
                                                              .max(18, 20 * s),
                                                        ),
                                                    thumbColor: colors.isDark
                                                        ? colors.ink
                                                        : colors.accent,
                                                    activeTrackColor:
                                                        colors.accent,
                                                    inactiveTrackColor:
                                                        colors.isDark
                                                        ? colors.surfaceLayer
                                                        : colors.border,
                                                  ),

                                              child: Slider(
                                                value: displayValue,
                                                min: 0,
                                                max: _max.toDouble(),
                                                divisions: _max <= 30
                                                    ? _max
                                                    : null,
                                                onChanged: (next) {
                                                  setState(
                                                    () => _dragValue = next,
                                                  );
                                                  widget.onSetVolume(
                                                    next.round(),
                                                  );
                                                },
                                                onChangeEnd: (_) => setState(
                                                  () => _dragValue = null,
                                                ),
                                                semanticFormatterCallback: (v) =>
                                                    '${(v / _max * 100).round()} percent',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 10 * s),
                                  _StepControlButton(
                                    icon: Icons.add_rounded,
                                    semanticLabel: 'Volume up',
                                    width: stepWidth,
                                    height: stepHeight,
                                    scale: s,
                                    onTap: () => widget.onSetVolume(_value + 1),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                  if (widget.diagnostics != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.all(8 * s),
                        decoration: BoxDecoration(
                          color: colors.surfaceStrong,
                          borderRadius: BorderRadius.circular(
                            math.max(8, 10 * s),
                          ),
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          widget.diagnostics!,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: LayoutScale.scaledFont(12, s, 12),
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation('wght', 500)],
                            color: colors.inkMuted,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({
    required this.size,
    required this.scale,
    required this.hasTitle,
  });

  final double size;
  final double scale;
  final bool hasTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 1.15,
          colors: [
            Color.alphaBlend(
              colors.accent.withValues(
                alpha: hasTitle ? (colors.isDark ? 0.30 : 0.22) : 0.08,
              ),
              colors.surfaceLayer,
            ),
            colors.surfaceLayer,
            colors.surfaceStrong,
          ],
          stops: const [0, 0.58, 1],
        ),
        borderRadius: BorderRadius.circular(22 * scale),
        border: Border.all(
          color: hasTitle
              ? colors.accent.withValues(alpha: colors.isDark ? 0.32 : 0.24)
              : colors.borderStrong,
          width: math.max(1, 1.0 * scale),
        ),
        boxShadow: hasTitle
            ? [
                BoxShadow(
                  color: colors.accent.withValues(
                    alpha: colors.isDark ? 0.16 : 0.10,
                  ),
                  blurRadius: 18 * scale,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CoverRingsPainter(
                color: hasTitle ? colors.accent : colors.inkDim,
                strokeWidth: math.max(1, 1.2 * scale),
              ),
            ),
          ),
          AppIcon(
            'assets/icons/music.svg',
            size: size * 0.42,
            color: hasTitle ? colors.accent : colors.inkDim,
          ),
        ],
      ),
    );
  }
}

class _CoverRingsPainter extends CustomPainter {
  _CoverRingsPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final base = size.shortestSide / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color.withValues(alpha: 0.12);
    for (final factor in const [0.68, 0.80, 0.92]) {
      canvas.drawCircle(center, base * factor, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CoverRingsPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

class _CircleControlButton extends StatelessWidget {
  const _CircleControlButton({
    required this.asset,
    required this.semanticLabel,
    required this.size,
    required this.iconSize,
    required this.onTap,
    required this.scale,
  });

  final String asset;
  final String semanticLabel;
  final double size;
  final double iconSize;
  final VoidCallback? onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Pressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        pressedScale: 0.93,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: colors.isDark ? 0.08 : 0.85),
                  colors.surfaceStrong,
                ),
                colors.surfaceStrong,
                Color.alphaBlend(
                  Colors.black.withValues(alpha: colors.isDark ? 0.18 : 0.04),
                  colors.surfaceStrong,
                ),
              ],
              stops: const [0, 0.45, 1],
            ),
            border: Border.all(
              color: colors.borderStrong,
              width: math.max(1, 1.0 * scale),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(
                  alpha: colors.isDark ? 0.32 : 0.06,
                ),
                blurRadius: 10 * scale,
                offset: Offset(0, 3 * scale),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AppIcon(asset, size: iconSize, color: colors.ink),
        ),
      ),
    );
  }
}

class _StepControlButton extends StatelessWidget {
  const _StepControlButton({
    required this.icon,
    required this.semanticLabel,
    required this.width,
    required this.height,
    required this.scale,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final double width;
  final double height;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      pressedScale: 0.94,
      child: Container(
        width: width,
        height: height,
        decoration: colors.raisedSurface(
          radius: 999,
          borderWidth: math.max(1, 1.0 * scale),
          shadowed: false,
        ),

        alignment: Alignment.center,
        child: Icon(icon, size: math.max(24, 28 * scale), color: colors.ink),
      ),
    );
  }
}
