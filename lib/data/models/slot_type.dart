/// The fixed shortcut slots on the home screen, each assigned to an app.
enum SlotType {
  navigation(
    key: 'navigation',
    label: 'Navigation',
    iconAsset: 'assets/icons/navigation.svg',
  ),
  music(key: 'music', label: 'Music', iconAsset: 'assets/icons/music.svg'),
  radio(key: 'radio', label: 'Radio', iconAsset: 'assets/icons/radio.svg');

  const SlotType({
    required this.key,
    required this.label,
    required this.iconAsset,
  });

  final String key;
  final String label;
  final String iconAsset;
}
