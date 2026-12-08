import 'dart:convert';
import 'dart:async';

import 'package:breadbeats_mobile/audio/capture/audio_capture_platform_service.dart';
import 'package:breadbeats_mobile/generated/protobuf/focstim_rpc.pb.dart'
    as rpc;
import 'package:breadbeats_mobile/models/device_profile.dart';
import 'package:breadbeats_mobile/models/device_models.dart';
import 'package:breadbeats_mobile/providers/connection_provider.dart';
import 'package:breadbeats_mobile/providers/user_settings.dart';
import 'package:breadbeats_mobile/screens/calibration_screen.dart';
import 'package:breadbeats_mobile/screens/home/connection_tile.dart';
import 'package:breadbeats_mobile/screens/home/session_tile.dart';
import 'package:breadbeats_mobile/screens/setup_wizard_screen.dart';
import 'package:breadbeats_mobile/screens/telemetry_screen.dart';
import 'package:breadbeats_mobile/services/device_profile_store.dart';
import 'package:breadbeats_mobile/services/focstim_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFocstimApiService extends FocstimApiService {
  final StreamController<rpc.Notification> _notificationController =
      StreamController<rpc.Notification>.broadcast();
  final StreamController<FocstimConnectionState> _stateController =
      StreamController<FocstimConnectionState>.broadcast();

  @override
  Stream<rpc.Notification> get notifications => _notificationController.stream;

  @override
  Stream<FocstimConnectionState> get stateStream => _stateController.stream;

  @override
  Future<void> dispose() async {
    await _notificationController.close();
    await _stateController.close();
  }
}

class _FakeCaptureService extends AudioCapturePlatformService {
  final StreamController<Map<String, dynamic>> _eventController =
      StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> events() => _eventController.stream;

  @override
  Future<List<CapturableApp>> listCapturableApps() async {
    return const <CapturableApp>[];
  }

  @override
  Future<bool> requestProjectionConsent() async => true;

  @override
  Future<void> startCapture({
    required String packageName,
    required int uid,
    int channels = 2,
  }) async {}

  @override
  Future<void> stopCapture({bool releaseProjection = false}) async {}

  Future<void> disposeFake() async {
    await _eventController.close();
  }
}

Widget _wrapWithProvider(ConnectionProvider provider, Widget child) {
  return ChangeNotifierProvider<ConnectionProvider>.value(
    value: provider,
    child: MaterialApp(home: child),
  );
}

Map<String, Object> _selectedProfilePrefs({
  required String host,
  required int port,
}) {
  final DeviceProfile profile = DeviceProfile.create(host: host, port: port);
  return _profilePrefs(
    profiles: <DeviceProfile>[profile],
    selectedProfileId: profile.id,
  );
}

Map<String, Object> _profilePrefs({
  required List<DeviceProfile> profiles,
  required String selectedProfileId,
}) {
  return <String, Object>{
    DeviceProfileStore.prefsProfilesKey: jsonEncode(<Map<String, dynamic>>[
      ...profiles.map((DeviceProfile profile) => profile.toJson()),
    ]),
    DeviceProfileStore.prefsSelectedProfileIdKey: selectedProfileId,
    UserSettings.prefsHostKey: profiles.first.host,
    UserSettings.prefsPortKey: profiles.first.port,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Selected device screens', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    testWidgets('TelemetryScreen renders selected runtime telemetry', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(
        _selectedProfilePrefs(host: '192.168.1.10', port: 55533),
      );

      final _FakeFocstimApiService api = _FakeFocstimApiService();
      final _FakeCaptureService capture = _FakeCaptureService();
      final ConnectionProvider provider = ConnectionProvider(
        api: api,
        captureService: capture,
      );

      await tester.pump(const Duration(milliseconds: 350));

      final runtime = provider.selectedRuntime!;
      runtime.telemetryState.notificationCount = 7;
      runtime.telemetryState.rateHz = 12.5;
      runtime.telemetryState.lastCategory = 'runtime-category';
      runtime.telemetryState.batteryVoltage = 12.34;
      runtime.telemetryState.batterySoc = 67.8;
      runtime.telemetryState.wallPowerPresent = true;
      runtime.telemetryState.deviceVolume = 0.45;
      runtime.telemetryState.deviceVolumeLocked = true;
      provider.notifyListeners();

      await tester.pumpWidget(
        _wrapWithProvider(provider, const TelemetryScreen()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Telemetry'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('12.5 Hz'), findsOneWidget);
      expect(find.text('runtime-category'), findsOneWidget);

      provider.dispose();
      await capture.disposeFake();
    });

    testWidgets(
      'CalibrationScreen renders selected runtime calibration values',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(
          _selectedProfilePrefs(host: '192.168.1.10', port: 55533),
        );

        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final ConnectionProvider provider = ConnectionProvider(
          api: api,
          captureService: capture,
        );

        await tester.pump(const Duration(milliseconds: 350));

        provider.outputMode = OutputModeSelection.threePhase;
        final runtime = provider.selectedRuntime!;
        runtime.updateCalibrationValues(
          cal3Neutral: 2.25,
          cal3Right: -1.75,
          cal3Center: -0.50,
          cal4A: 0.0,
          cal4B: 0.0,
          cal4C: 0.0,
          cal4D: 0.0,
        );
        runtime.telemetryState.outputResistanceConstant = 150.0;
        provider.notifyListeners();

        await tester.pumpWidget(
          _wrapWithProvider(provider, const CalibrationScreen()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('3-Phase Calibration'), findsOneWidget);
        expect(find.text('Electrode A (dB)'), findsOneWidget);
        expect(find.text('Electrode B (dB)'), findsOneWidget);
        expect(find.text('Electrode C (dB)'), findsOneWidget);
        expect(find.text('2.25'), findsOneWidget);
        expect(find.text('-1.75'), findsOneWidget);
        expect(find.text('-0.50'), findsOneWidget);
        expect(find.text('Output stage constant: 150 Ω'), findsOneWidget);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    testWidgets(
      'SetupWizardScreen calibration step renders selected runtime calibration values',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(
          _selectedProfilePrefs(host: '192.168.1.10', port: 55533),
        );

        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final ConnectionProvider provider = ConnectionProvider(
          api: api,
          captureService: capture,
        );

        await tester.pump(const Duration(milliseconds: 350));

        provider.outputMode = OutputModeSelection.threePhase;
        final runtime = provider.selectedRuntime!;
        runtime.updateCalibrationValues(
          cal3Neutral: 2.25,
          cal3Right: -1.75,
          cal3Center: -0.50,
          cal4A: 0.0,
          cal4B: 0.0,
          cal4C: 0.0,
          cal4D: 0.0,
        );
        runtime.telemetryState.outputResistanceConstant = 150.0;
        provider.notifyListeners();

        await tester.pumpWidget(
          _wrapWithProvider(provider, const SetupWizardScreen()),
        );
        await tester.pump();

        await tester.tap(find.text('Next'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Next'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Calibration'), findsOneWidget);
        expect(find.text('Electrode A (dB)'), findsOneWidget);
        expect(find.text('2.25'), findsOneWidget);
        expect(find.text('Output stage constant: 150 Ω'), findsOneWidget);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    testWidgets(
      'SessionTile shows running state when a non-selected runtime is active',
      (WidgetTester tester) async {
        final DeviceProfile selectedProfile = DeviceProfile.create(
          host: '192.168.1.10',
          port: 55533,
        );
        final DeviceProfile otherProfile = DeviceProfile.create(
          host: '192.168.1.11',
          port: 55533,
        );
        SharedPreferences.setMockInitialValues(
          _profilePrefs(
            profiles: <DeviceProfile>[selectedProfile, otherProfile],
            selectedProfileId: selectedProfile.id,
          ),
        );

        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final ConnectionProvider provider = ConnectionProvider(
          api: api,
          captureService: capture,
        );

        await tester.pump(const Duration(milliseconds: 350));

        provider.selectedRuntime!.markSessionRunning(false);
        provider.runtimeForProfile(otherProfile.id)!.markSessionRunning(true);
        provider.notifyListeners();

        await tester.pumpWidget(
          _wrapWithProvider(
            provider,
            SessionTile(onToggleSession: () async {}, onOpenDetail: () {}),
          ),
        );
        await tester.pump();

        expect(find.byIcon(Icons.stop_circle), findsOneWidget);
        expect(find.textContaining('PLAYING'), findsOneWidget);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    testWidgets(
      'ConnectionTile shows aggregate status when another runtime is connected',
      (WidgetTester tester) async {
        final DeviceProfile selectedProfile = DeviceProfile.create(
          host: '192.168.1.10',
          port: 55533,
        );
        final DeviceProfile otherProfile = DeviceProfile.create(
          host: '192.168.1.11',
          port: 55533,
        );
        SharedPreferences.setMockInitialValues(
          _profilePrefs(
            profiles: <DeviceProfile>[selectedProfile, otherProfile],
            selectedProfileId: selectedProfile.id,
          ),
        );

        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final ConnectionProvider provider = ConnectionProvider(
          api: api,
          captureService: capture,
        );

        await tester.pump(const Duration(milliseconds: 350));

        provider.selectedRuntime!.markConnectionState(
          FocstimConnectionState.disconnected,
        );
        provider
            .runtimeForProfile(otherProfile.id)!
            .markConnectionState(FocstimConnectionState.connected);
        provider.notifyListeners();

        await tester.pumpWidget(
          _wrapWithProvider(provider, ConnectionTile(onOpenDetail: () {})),
        );
        await tester.pump();

        expect(find.text('DEVICE'), findsOneWidget);
        expect(find.text('1 connected elsewhere'), findsOneWidget);

        provider.dispose();
        await capture.disposeFake();
      },
    );
  });
}
