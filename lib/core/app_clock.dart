/// Wall-clock anchor for app-start UI, independent of widget rebuilds.
class AppClock {
  AppClock._();

  static final DateTime startedAt = DateTime.now();
}
