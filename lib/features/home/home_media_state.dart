import '../../core/app_identity.dart';
import '../../data/models/media_playback.dart';

/// Whether the current system media session belongs to another app.
bool isExternalSystemMedia(MediaPlayback media) {
  return media.packageName != appPackageName;
}

/// Whether the Music tile should show its animated equalizer.
///
/// Ignores any stale session owned by CarDash itself, and only animates while
/// another app reports active music.
bool shouldShowMusicEqualizer({
  required bool systemMusicPlaying,
  required MediaPlayback systemMedia,
}) {
  if (!systemMusicPlaying) return false;
  return isExternalSystemMedia(systemMedia);
}
