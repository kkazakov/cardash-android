import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/subpage_shell.dart';
import '../home/system_controller.dart';

class MediaSettingsScreen extends StatelessWidget {
  const MediaSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final system = context.watch<SystemController>();
    final granted = system.hasMediaAccess;
    final media = system.media;
    final session = media.hasAccess && media.hasSession
        ? [
            if (media.title != null && media.title!.trim().isNotEmpty)
              media.title!.trim(),
            if (media.artist != null && media.artist!.trim().isNotEmpty)
              media.artist!.trim(),
            if (media.packageName != null && media.packageName!.isNotEmpty)
              media.packageName!,
          ].join(' · ')
        : (granted ? 'No active media session' : 'Access not granted');

    return SubpageShell(
      title: 'Media',
      subtitle: 'Now playing access',
      body: Align(
        alignment: Alignment.topCenter,
        child: CockpitPanel(
          padding: EdgeInsets.all(l.dp(28)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: l.dp(92),
                    height: l.dp(92),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(l.dp(26)),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      'assets/icons/music.svg',
                      size: l.dp(48),
                      color: colors.accent,
                    ),
                  ),
                  SizedBox(width: l.dp(20)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Now playing access',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(36),
                            fontWeight: FontWeight.w800,
                            fontVariations: const [FontVariation('wght', 800)],
                            color: colors.ink,
                          ),
                        ),
                        SizedBox(height: l.dp(4)),
                        Text(
                          'Title and progress only; never notification content.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(22),
                            fontWeight: FontWeight.w600,
                            fontVariations: const [FontVariation('wght', 600)],
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: l.dp(16)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: l.dp(18),
                      vertical: l.dp(10),
                    ),
                    decoration: BoxDecoration(
                      color: granted ? colors.accentSoft : colors.surfaceLayer,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: granted ? colors.accent : colors.borderStrong,
                        width: l.dp(2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          granted
                              ? 'assets/icons/check.svg'
                              : 'assets/icons/info.svg',
                          size: l.dp(24),
                          color: granted ? colors.accent : colors.inkMuted,
                        ),
                        SizedBox(width: l.dp(8)),
                        Text(
                          granted ? 'Allowed' : 'Not granted',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(22),
                            fontWeight: FontWeight.w800,
                            fontVariations: const [FontVariation('wght', 800)],
                            color: granted ? colors.accent : colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: l.dp(24)),
              Divider(color: colors.border, thickness: l.dp(2)),
              SizedBox(height: l.dp(20)),
              Text(
                'Active session',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(22),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: colors.inkMuted,
                ),
              ),
              SizedBox(height: l.dp(6)),
              Text(
                session,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(28),
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  color: colors.ink,
                ),
              ),
              SizedBox(height: l.dp(24)),
              Row(
                children: [
                  CockpitButton(
                    label: granted ? 'Open access settings' : 'Grant access',
                    iconAsset: 'assets/icons/music.svg',
                    height: l.dp(84),
                    fontSize: l.sp(26),
                    onTap: () async {
                      final opened = await system.openMediaAccessSettings();
                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Could not open notification access settings.',
                              ),
                            ),
                          );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
