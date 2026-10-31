/// The fixed shortcut slots on the home screen. Jellyfin is a system slot with
/// no app assignment; it opens the CarDash music dashboard instead.
enum SlotType {
  navigation(
    key: 'navigation',
    label: 'Navigation',
    iconAsset: 'assets/icons/navigation.svg',
  ),
  music(key: 'music', label: 'Music', iconAsset: 'assets/icons/music.svg'),
  jellyfin(
    key: 'jellyfin',
    label: 'Jellyfin',
    iconAsset: 'assets/icons/headphones.svg',
  ),
  radio(key: 'radio', label: 'Radio', iconAsset: 'assets/icons/radio.svg');

  const SlotType({
    required this.key,
    required this.label,
    required this.iconAsset,
  });

  final String key;
  final String label;
  final String iconAsset;

  /// Only app slots have a `SlotAssignment` and an app picker. Jellyfin is
  /// always backed by the configured server.
  bool get isAppSlot => this != SlotType.jellyfin;
}
