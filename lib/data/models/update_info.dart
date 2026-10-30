import 'package:flutter/foundation.dart';

/// The latest published Gogs release relevant to the update check.
@immutable
class UpdateInfo {
  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.available,
    required this.releasePageUrl,
    required this.downloadUrl,
  });

  final String currentVersion;
  final String latestVersion;
  final bool available;
  final String releasePageUrl;
  final String downloadUrl;
}
