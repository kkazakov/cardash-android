/// Curated monochrome line icons shown in the Change icon grid. They inherit
/// the current theme ink color, so they read dark on light and light on dark.
class StyleIconChoice {
  const StyleIconChoice(this.asset, this.label);

  final String asset;
  final String label;
}

const styleIconChoices = <StyleIconChoice>[
  StyleIconChoice('assets/icons/navigation.svg', 'Navigation'),
  StyleIconChoice('assets/icons/music.svg', 'Music'),
  StyleIconChoice('assets/icons/radio.svg', 'Radio'),
  StyleIconChoice('assets/icons/settings.svg', 'Settings'),
  StyleIconChoice('assets/icons/layout-grid.svg', 'Apps'),
  StyleIconChoice('assets/icons/search.svg', 'Search'),
  StyleIconChoice('assets/icons/camera.svg', 'Camera'),
  StyleIconChoice('assets/icons/image.svg', 'Image'),
  StyleIconChoice('assets/icons/video.svg', 'Video'),
  StyleIconChoice('assets/icons/play.svg', 'Play'),
  StyleIconChoice('assets/icons/headphones.svg', 'Headphones'),
  StyleIconChoice('assets/icons/phone.svg', 'Phone'),
  StyleIconChoice('assets/icons/message-circle.svg', 'Messages'),
  StyleIconChoice('assets/icons/mail.svg', 'Mail'),
  StyleIconChoice('assets/icons/calendar.svg', 'Calendar'),
  StyleIconChoice('assets/icons/clock.svg', 'Clock'),
  StyleIconChoice('assets/icons/folder.svg', 'Folder'),
  StyleIconChoice('assets/icons/map.svg', 'Map'),
  StyleIconChoice('assets/icons/car.svg', 'Car'),
  StyleIconChoice('assets/icons/home.svg', 'Home'),
  StyleIconChoice('assets/icons/star.svg', 'Star'),
  StyleIconChoice('assets/icons/heart.svg', 'Heart'),
  StyleIconChoice('assets/icons/bookmark.svg', 'Bookmark'),
  StyleIconChoice('assets/icons/globe.svg', 'Globe'),
  StyleIconChoice('assets/icons/cloud.svg', 'Cloud'),
  StyleIconChoice('assets/icons/gamepad-2.svg', 'Games'),
  StyleIconChoice('assets/icons/tv.svg', 'TV'),
  StyleIconChoice('assets/icons/coffee.svg', 'Coffee'),
  StyleIconChoice('assets/icons/shopping-bag.svg', 'Shopping'),
];
