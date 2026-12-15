import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/layout_scale.dart';
import 'launch_tile.dart';

/// Adaptive launch deck: 2×2 hero, 2×3 pilot, 3×3 mini, 4×3 vertical or
/// 4×4 dense tiles. A partial last row stays centered and bottom-anchored.
class LaunchGrid extends StatelessWidget {
  const LaunchGrid({super.key, required this.specs});

  final List<LaunchSpec> specs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (specs.isEmpty ||
            !constraints.hasBoundedWidth ||
            !constraints.hasBoundedHeight) {
          return const SizedBox.shrink();
        }
        final l = context.layout;
        final count = specs.length;

        late final int columns;
        late final LaunchTileStyle style;
        late final double gap;
        late final double rowGap;

        if (count <= 4) {
          columns = 2;
          style = LaunchTileStyle.hero;
          gap = l.dp(16);
          rowGap = l.dp(16);
        } else if (count <= 6) {
          columns = 2;
          style = LaunchTileStyle.pilot;
          gap = l.dp(16);
          rowGap = l.dp(16);
        } else if (count <= 9) {
          columns = 3;
          style = LaunchTileStyle.mini;
          gap = l.dp(14);
          rowGap = l.dp(14);
        } else if (count <= 12) {
          columns = 4;
          style = LaunchTileStyle.vertical;
          gap = l.dp(12);
          rowGap = l.dp(12);
        } else {
          columns = 4;
          style = LaunchTileStyle.dense;
          gap = l.dp(11);
          rowGap = l.dp(11);
        }

        final rows = math.max((count / columns).ceil(), count <= 4 ? 2 : 0);
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        final tileHeight = (constraints.maxHeight - rowGap * (rows - 1)) / rows;

        final children = <Widget>[];
        for (var row = 0; row < rows; row++) {
          final start = row * columns;
          if (start >= count) break;
          final rowSpecs = specs.sublist(
            start,
            math.min(start + columns, count),
          );
          children.add(
            SizedBox(
              height: tileHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < rowSpecs.length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    SizedBox(
                      width: tileWidth,
                      height: tileHeight,
                      child: LaunchTile(spec: rowSpecs[i], style: style),
                    ),
                  ],
                ],
              ),
            ),
          );
          if (row < rows - 1) {
            final hasMore = (row + 1) * columns < count;
            children.add(SizedBox(height: hasMore ? rowGap : 0));
          }
        }

        return Align(
          alignment: Alignment.bottomCenter,
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        );
      },
    );
  }
}
