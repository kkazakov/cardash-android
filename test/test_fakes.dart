import 'package:cardash_launcher/data/models/app_entry.dart';
import 'package:cardash_launcher/data/models/bluetooth_device_info.dart';
import 'package:cardash_launcher/data/models/bluetooth_power_state.dart';
import 'package:cardash_launcher/data/models/gps_speed.dart';
import 'package:cardash_launcher/data/models/location_reading.dart';
import 'package:cardash_launcher/data/models/media_playback.dart';
import 'package:cardash_launcher/data/models/obd_state.dart';
import 'package:cardash_launcher/data/models/system_status.dart';
import 'package:cardash_launcher/data/models/update_info.dart';
import 'package:cardash_launcher/data/services/native_bridge.dart';
import 'package:cardash_launcher/data/services/secure_store.dart';
import 'package:cardash_launcher/data/services/telemetry_bridge.dart';

List<AppEntry> testApps(int count) {
  return List.generate(
    count,
    (index) => AppEntry(
      packageName: 'com.example.app$index',
      activityName: 'com.example.app$index.Main',
      label: 'App $index',
    ),
  );
}

class FakeLauncherPlatform implements LauncherPlatform {
  FakeLauncherPlatform({
    List<AppEntry>? apps,
    this.status = const SystemStatus(batteryLevel: 80, wifi: true),
    this.volume = const VolumeInfo(index: 8, max: 15),
    this.media = const MediaPlayback(),
    this.musicPlaying = false,
    this.defaultHome = true,
    this.mediaAccessResult = true,
  }) : apps = apps ?? const [];

  List<AppEntry> apps;
  SystemStatus status;
  VolumeInfo volume;
  MediaPlayback media;
  bool musicPlaying;
  bool defaultHome;
  bool mediaAccessResult;
  final List<String> mediaKeys = [];
  final List<String> launched = [];

  @override
  Future<List<AppEntry>> listApps() async => apps;

  @override
  Future<void> launchApp({
    required String packageName,
    required String activityName,
  }) async {
    launched.add('$packageName/$activityName');
  }

  @override
  Future<bool> isDefaultHome() async => defaultHome;

  @override
  Future<bool> requestDefaultHome() async => true;

  @override
  Future<SystemStatus> getStatus() async => status;

  @override
  Future<VolumeInfo> getVolume() async => volume;

  @override
  Future<void> setVolume(int index) async {
    volume = volume.copyWith(index: index);
  }

  @override
  Future<bool> isMusicPlaying() async => musicPlaying;

  @override
  Future<bool> sendMediaKey(String action) async {
    mediaKeys.add(action);
    return true;
  }

  @override
  Future<MediaPlayback> getMediaState() async => media;

  @override
  Future<bool> openNotificationAccessSettings() async => mediaAccessResult;

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

  @override
  Future<bool> openUrl(String url) async => true;

  @override
  Future<UpdateInstallResult> downloadAndInstallUpdate(String url) async {
    return const UpdateInstallResult(started: false, permissionRequired: false);
  }
}

class FakeTelemetryPlatform implements TelemetryPlatform {
  FakeTelemetryPlatform({
    this.devices = const [],
    this.bluetooth = BluetoothPowerState.on,
    this.obdState = const ObdState(),
    this.gpsSpeed = const GpsSpeed(),
    this.locationGranted = true,
    this.bluetoothPermission = true,
  });

  List<BluetoothDeviceInfo> devices;
  BluetoothPowerState bluetooth;
  ObdState obdState;
  GpsSpeed gpsSpeed;
  bool locationGranted;
  bool bluetoothPermission;

  @override
  Future<List<BluetoothDeviceInfo>> listBondedDevices() async => devices;

  @override
  Future<BluetoothPowerState> bluetoothState() async => bluetooth;

  @override
  Future<bool> ensureBluetoothPermission() async => bluetoothPermission;

  @override
  Future<bool> openBluetoothSettings() async => true;

  @override
  Future<bool> ensureLocationPermission() async => locationGranted;

  @override
  Future<LocationReading> getLocation() async =>
      const LocationReading(latitude: 0, longitude: 0, place: 'Home');

  @override
  Future<void> connectObd(String address) async {}

  @override
  Future<void> disconnectObd() async {}

  @override
  Future<ObdState> getObdState() async => obdState;

  @override
  Future<bool> startGpsSpeed() async => true;

  @override
  Future<void> stopGpsSpeed() async {}

  @override
  Future<GpsSpeed> getGpsSpeed() async => gpsSpeed;
}

class MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}
