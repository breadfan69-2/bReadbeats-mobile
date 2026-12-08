import 'package:breadbeats_mobile/models/device_profile.dart';
import 'package:breadbeats_mobile/providers/user_settings.dart';
import 'package:breadbeats_mobile/services/device_profile_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DeviceProfileStore', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('migrates legacy host preferences into profiles', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        UserSettings.prefsHostKey: '192.168.1.10',
        UserSettings.prefsPortKey: 55533,
        UserSettings.prefsHostHistoryKey: <String>[
          '192.168.1.11',
          '192.168.1.10',
          '192.168.1.12',
        ],
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final DeviceProfileStore store = DeviceProfileStore(
        sharedPreferences: prefs,
      );

      final DeviceProfileStoreSnapshot snapshot = await store.load();

      expect(snapshot.profiles, hasLength(3));
      expect(snapshot.profiles.first.host, '192.168.1.10');
      expect(snapshot.selectedProfileId, '192.168.1.10:55533');
      expect(prefs.getString(DeviceProfileStore.prefsProfilesKey), isNotNull);
      expect(
        prefs.getString(DeviceProfileStore.prefsSelectedProfileIdKey),
        '192.168.1.10:55533',
      );
    });

    test('upsertProfile inserts most recent profile and selects it', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final DeviceProfileStore store = DeviceProfileStore(
        sharedPreferences: prefs,
      );

      await store.upsertProfile(
        DeviceProfile.create(host: '192.168.1.10', port: 55533),
      );
      final DeviceProfileStoreSnapshot snapshot = await store.upsertProfile(
        DeviceProfile.create(
          host: '192.168.1.11',
          port: 55533,
          label: 'Desk Left',
        ),
      );

      expect(snapshot.profiles, hasLength(2));
      expect(snapshot.profiles.first.host, '192.168.1.11');
      expect(snapshot.profiles.first.label, 'Desk Left');
      expect(snapshot.selectedProfileId, '192.168.1.11:55533');
    });

    test('removeProfile falls back to first remaining profile', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final DeviceProfileStore store = DeviceProfileStore(
        sharedPreferences: prefs,
      );

      await store.upsertProfile(
        DeviceProfile.create(host: '192.168.1.10', port: 55533),
      );
      await store.upsertProfile(
        DeviceProfile.create(host: '192.168.1.11', port: 55533),
      );

      final DeviceProfileStoreSnapshot snapshot = await store.removeProfile(
        '192.168.1.11:55533',
      );

      expect(snapshot.profiles, hasLength(1));
      expect(snapshot.profiles.single.host, '192.168.1.10');
      expect(snapshot.selectedProfileId, '192.168.1.10:55533');
    });
  });
}
