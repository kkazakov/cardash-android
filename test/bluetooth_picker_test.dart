import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/data/models/bluetooth_device_info.dart';
import 'package:cardash_launcher/data/models/bluetooth_power_state.dart';
import 'package:cardash_launcher/data/repositories/settings_repository.dart';
import 'package:cardash_launcher/features/home/obd_controller.dart';
import 'package:cardash_launcher/features/settings/bluetooth_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_fakes.dart';

const _obd = BluetoothDeviceInfo(
  name: 'ELM327',
  address: 'AA:BB:CC:DD:EE:01',
  deviceClass: 0x1F00,
);
const _phone = BluetoothDeviceInfo(
  name: 'Pixel 8',
  address: 'AA:BB:CC:DD:EE:02',
  deviceClass: 0x0200,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'picker hides phones until Show all paired devices and selects an adapter',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ObdController(
        FakeTelemetryPlatform(
          devices: const [_obd, _phone],
          bluetooth: BluetoothPowerState.on,
        ),
        SettingsRepository(prefs),
      )..initialize();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<ObdController>.value(
          value: controller,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => showBluetoothPicker(context),
                    child: const Text('Open picker'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open picker'));
      await tester.pumpAndSettle();

      expect(find.text('Choose OBD-II adapter'), findsOneWidget);
      expect(find.text('ELM327'), findsOneWidget);
      expect(find.text('Pixel 8'), findsNothing);
      expect(find.text('Show all paired devices'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Show all paired devices'));
      await tester.pumpAndSettle();
      expect(find.text('Pixel 8'), findsOneWidget);

      await tester.tap(find.text('Pixel 8'));
      await tester.pumpAndSettle();

      expect(controller.selectedAddress, _phone.address);
      expect(find.text('Choose OBD-II adapter'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
