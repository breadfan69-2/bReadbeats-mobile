import 'dart:async';

import 'package:breadbeats_mobile/audio/capture/audio_capture_platform_service.dart';
import 'package:breadbeats_mobile/generated/protobuf/constants.pbenum.dart'
    as enums;
import 'package:breadbeats_mobile/generated/protobuf/focstim_rpc.pb.dart'
    as rpc;
import 'package:breadbeats_mobile/generated/protobuf/messages.pb.dart' as msg;
import 'package:breadbeats_mobile/generated/protobuf/notifications.pb.dart'
    as notif;
import 'package:breadbeats_mobile/models/device_models.dart';
import 'package:breadbeats_mobile/providers/connection_provider.dart';
import 'package:breadbeats_mobile/providers/user_settings.dart';
import 'package:breadbeats_mobile/services/focstim_api_service.dart';
import 'package:breadbeats_mobile/session/device_runtime.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFocstimApiService extends FocstimApiService {
  _FakeFocstimApiService({
    this.firmwareMajor = 1,
    this.firmwareMinor = 1,
    this.firmwareRevision = 0,
    this.esp32FirmwareVersion,
  });

  final int firmwareMajor;
  final int firmwareMinor;
  final int firmwareRevision;
  final msg.FirmwareVersion? esp32FirmwareVersion;
  final StreamController<rpc.Notification> _notificationController =
      StreamController<rpc.Notification>.broadcast();
  final StreamController<FocstimConnectionState> _stateController =
      StreamController<FocstimConnectionState>.broadcast();

  FocstimConnectionState _state = FocstimConnectionState.disconnected;
  bool _connected = false;
  int _lastResponseMs = 0;

  int connectCalls = 0;
  int disconnectCalls = 0;
  bool failConnect = false;
  int startSignalCalls = 0;
  int stopSignalCalls = 0;
  int moveAxisCalls = 0;
  final List<enums.AxisType> sentAxes = <enums.AxisType>[];
  final Map<enums.AxisType, double> sentAxisValues = <enums.AxisType, double>{};

  @override
  Stream<rpc.Notification> get notifications => _notificationController.stream;

  @override
  Stream<FocstimConnectionState> get stateStream => _stateController.stream;

  @override
  FocstimConnectionState get state => _state;

  @override
  bool get isConnected => _connected;

  @override
  int get lastResponseMs => _lastResponseMs;

  void _emitState(FocstimConnectionState next) {
    _state = next;
    _stateController.add(next);
  }

  void emitState(FocstimConnectionState next) {
    _emitState(next);
  }

  void emitNotification(rpc.Notification notification) {
    _notificationController.add(notification);
  }

  @override
  Future<void> connectTcp(
    String host,
    int port, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    connectCalls += 1;
    if (failConnect) {
      _connected = false;
      _emitState(FocstimConnectionState.error);
      throw Exception('connect failed');
    }
    _connected = true;
    _lastResponseMs = DateTime.now().millisecondsSinceEpoch;
    _emitState(FocstimConnectionState.connected);
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls += 1;
    _connected = false;
    _emitState(FocstimConnectionState.disconnected);
  }

  @override
  Future<msg.ResponseFirmwareVersion> getFirmwareVersion() async {
    return msg.ResponseFirmwareVersion(
      board: enums.BoardIdentifier.BOARD_UNKNOWN,
      stm32FirmwareVersion2: msg.FirmwareVersion(
        major: firmwareMajor,
        minor: firmwareMinor,
        revision: firmwareRevision,
        branch: 'main',
        comment: 'test',
      ),
      esp32FirmwareVersion: esp32FirmwareVersion,
    );
  }

  @override
  Future<msg.ResponseCapabilitiesGet> getCapabilities() async {
    return msg.ResponseCapabilitiesGet(
      threephase: true,
      fourphase: true,
      battery: true,
      deviceVolume: true,
      maximumWaveformAmplitudeAmps: 0.03,
      lsm6dsox: true,
    );
  }

  @override
  Future<void> startSignal(enums.OutputMode mode) async {
    startSignalCalls += 1;
  }

  @override
  Future<void> stopSignal() async {
    stopSignalCalls += 1;
  }

  @override
  Future<void> moveAxis(
    enums.AxisType axis,
    double value,
    int intervalMs, {
    int? timeoutMs,
  }) async {
    moveAxisCalls += 1;
    sentAxes.add(axis);
    sentAxisValues[axis] = value;
    _lastResponseMs = DateTime.now().millisecondsSinceEpoch;
  }

  @override
  Future<void> zeroAllAxes() async {}

  @override
  Future<void> lockDeviceVolume(bool lock) async {}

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
    return const <CapturableApp>[
      CapturableApp(
        packageName: 'com.test.music',
        appName: 'Test Music',
        uid: 42,
      ),
    ];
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

class _TestConnectionProvider extends ConnectionProvider {
  _TestConnectionProvider({
    required super.api,
    required super.captureService,
    super.apiFactory,
  });

  @override
  Future<void> startAudioCapture({bool emitHaptic = true}) async {
    projectionGranted = true;
    captureRunning = true;
    captureStatus = 'running';
  }

  @override
  Future<void> stopAudioCapture({
    bool releaseProjection = false,
    bool emitHaptic = true,
  }) async {
    captureRunning = false;
    captureStatus = 'stopped';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('ConnectionProvider smoke', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test(
      'startSession and stopSession transition cleanly with fakes',
      () async {
        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: api,
          captureService: capture,
        );

        provider.selectCaptureApp(
          const CapturableApp(
            packageName: 'com.test.music',
            appName: 'Test Music',
            uid: 42,
          ),
        );

        await provider.startSession();
        expect(provider.sessionRunning, isTrue);
        expect(api.connectCalls, 1);
        expect(api.startSignalCalls, 1);

        await provider.stopSession();
        expect(provider.sessionRunning, isFalse);
        expect(api.stopSignalCalls, 1);
        expect(api.disconnectCalls, greaterThanOrEqualTo(1));
        // Stop keeps the socket open; the device stays connected.
        expect(provider.connectionState, FocstimConnectionState.connected);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test('settings persist and reload across provider instances', () async {
      final _FakeFocstimApiService api1 = _FakeFocstimApiService();
      final _FakeCaptureService capture1 = _FakeCaptureService();
      final _TestConnectionProvider provider1 = _TestConnectionProvider(
        api: api1,
        captureService: capture1,
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      provider1.setSensitivity(0.73);
      provider1.setIntensityCap(31.0);
      provider1.setCarrierRange(650.0, 1300.0);
      provider1.setCarrierHz(1000.0);
      provider1.setManualPulseMode(true);
      provider1.setManualPulseHz(33.0);
      provider1.setOnsetSensitivityWindow(0.2, 0.9);
      provider1.setOnsetSmoothing(42.0);
      provider1.setImuStreamingEnabled(true);

      await Future<void>.delayed(const Duration(milliseconds: 700));
      provider1.dispose();
      await capture1.disposeFake();

      final _FakeFocstimApiService api2 = _FakeFocstimApiService();
      final _FakeCaptureService capture2 = _FakeCaptureService();
      final _TestConnectionProvider provider2 = _TestConnectionProvider(
        api: api2,
        captureService: capture2,
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(provider2.sensitivity, closeTo(0.73, 1e-9));
      expect(provider2.intensityCap, closeTo(31.0, 1e-9));
      expect(provider2.carrierMinHz, closeTo(650.0, 1e-9));
      expect(provider2.carrierMaxHz, closeTo(1300.0, 1e-9));
      expect(provider2.carrierHz, closeTo(1000.0, 1e-9));
      expect(provider2.manualPulseMode, isTrue);
      expect(provider2.manualPulseHz, closeTo(33.0, 1e-9));
      expect(provider2.onsetSensitivityMin, closeTo(0.2, 1e-9));
      expect(provider2.onsetSensitivityMax, closeTo(0.9, 1e-9));
      expect(provider2.onsetSmoothing, closeTo(42.0, 1e-9));
      expect(provider2.imuStreamingEnabled, isTrue);

      provider2.dispose();
      await capture2.disposeFake();
    });

    test(
      'capture app selection persists across provider teardown and reload',
      () async {
        final _FakeFocstimApiService api1 = _FakeFocstimApiService();
        final _FakeCaptureService capture1 = _FakeCaptureService();
        final _TestConnectionProvider provider1 = _TestConnectionProvider(
          api: api1,
          captureService: capture1,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        provider1.selectCaptureApp(
          const CapturableApp(
            packageName: 'com.test.music',
            appName: 'Test Music',
            uid: 42,
          ),
        );

        await Future<void>.delayed(const Duration(milliseconds: 120));
        provider1.dispose();
        await capture1.disposeFake();

        final _FakeFocstimApiService api2 = _FakeFocstimApiService();
        final _FakeCaptureService capture2 = _FakeCaptureService();
        final _TestConnectionProvider provider2 = _TestConnectionProvider(
          api: api2,
          captureService: capture2,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        expect(provider2.selectedCaptureApp, isNotNull);
        expect(provider2.selectedCaptureApp!.packageName, 'com.test.music');
        expect(provider2.selectedCaptureApp!.appName, 'Test Music');
        expect(provider2.selectedCaptureApp!.uid, 42);

        provider2.dispose();
        await capture2.disposeFake();
      },
    );

    test('legacy saved capture package restores without saved uid', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        UserSettings.prefsCapturePackageKey: 'com.test.music',
        UserSettings.prefsCaptureAppNameKey: 'Legacy Music',
      });

      final _FakeFocstimApiService api = _FakeFocstimApiService();
      final _FakeCaptureService capture = _FakeCaptureService();
      final _TestConnectionProvider provider = _TestConnectionProvider(
        api: api,
        captureService: capture,
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(provider.selectedCaptureApp, isNotNull);
      expect(provider.selectedCaptureApp!.packageName, 'com.test.music');
      expect(provider.selectedCaptureApp!.appName, 'Legacy Music');
      expect(provider.selectedCaptureApp!.uid, -1);

      await provider.refreshCaptureApps();
      expect(provider.selectedCaptureApp, isNotNull);
      expect(provider.selectedCaptureApp!.packageName, 'com.test.music');
      expect(provider.selectedCaptureApp!.appName, 'Test Music');
      expect(provider.selectedCaptureApp!.uid, 42);

      provider.dispose();
      await capture.disposeFake();
    });

    test(
      'device-scoped calibration restores while pattern settings stay global',
      () async {
        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: api,
          captureService: capture,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        provider.setCal4A(1.25);
        provider.setCal4B(-0.75);
        provider.setCarrierHz(1020.0);
        await Future<void>.delayed(const Duration(milliseconds: 700));

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        provider.setCal4A(-2.5);
        provider.setCal4B(0.5);
        provider.setCarrierHz(880.0);
        await Future<void>.delayed(const Duration(milliseconds: 700));

        await provider.selectSavedDeviceProfile('192.168.1.10:55533');
        expect(provider.cal4A, closeTo(1.25, 1e-9));
        expect(provider.cal4B, closeTo(-0.75, 1e-9));
        expect(provider.carrierHz, closeTo(880.0, 1e-9));

        await provider.selectSavedDeviceProfile('192.168.1.11:55533');
        expect(provider.cal4A, closeTo(-2.5, 1e-9));
        expect(provider.cal4B, closeTo(0.5, 1e-9));
        expect(provider.carrierHz, closeTo(880.0, 1e-9));

        provider.dispose();
        await capture.disposeFake();

        final _FakeFocstimApiService api2 = _FakeFocstimApiService();
        final _FakeCaptureService capture2 = _FakeCaptureService();
        final _TestConnectionProvider provider2 = _TestConnectionProvider(
          api: api2,
          captureService: capture2,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        expect(provider2.selectedDeviceProfileId, '192.168.1.11:55533');
        expect(provider2.cal4A, closeTo(-2.5, 1e-9));
        expect(provider2.cal4B, closeTo(0.5, 1e-9));
        expect(provider2.carrierHz, closeTo(880.0, 1e-9));

        await provider2.selectSavedDeviceProfile('192.168.1.10:55533');
        expect(provider2.cal4A, closeTo(1.25, 1e-9));
        expect(provider2.cal4B, closeTo(-0.75, 1e-9));
        expect(provider2.carrierHz, closeTo(880.0, 1e-9));

        provider2.dispose();
        await capture2.disposeFake();
      },
    );

    test('saved profiles resolve to stable per-profile runtimes', () async {
      final _FakeFocstimApiService api = _FakeFocstimApiService();
      final _FakeCaptureService capture = _FakeCaptureService();
      final _TestConnectionProvider provider = _TestConnectionProvider(
        api: api,
        captureService: capture,
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
      final Object? firstRuntime = provider.runtimeForProfile(
        '192.168.1.10:55533',
      );

      await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
      final Object? secondRuntime = provider.runtimeForProfile(
        '192.168.1.11:55533',
      );

      expect(firstRuntime, isNotNull);
      expect(secondRuntime, isNotNull);
      expect(identical(firstRuntime, secondRuntime), isFalse);
      expect(provider.selectedRuntime, same(secondRuntime));

      await provider.selectSavedDeviceProfile('192.168.1.10:55533');
      expect(provider.selectedRuntime, same(firstRuntime));
      expect(
        provider.runtimeForProfile('192.168.1.10:55533'),
        same(firstRuntime),
      );
      expect(
        provider.runtimeForProfile('192.168.1.11:55533'),
        same(secondRuntime),
      );

      provider.dispose();
      await capture.disposeFake();
    });

    test(
      'non-selected runtime notifications stay routed to that runtime',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);

        final Object? firstRuntime = provider.runtimeForProfile(
          '192.168.1.10:55533',
        );
        final Object? secondRuntime = provider.runtimeForProfile(
          '192.168.1.11:55533',
        );

        expect(profileApis, hasLength(2));
        expect(provider.selectedRuntime, same(secondRuntime));

        profileApis.first.emitNotification(
          rpc.Notification()
            ..notificationBattery = (notif.NotificationBattery()
              ..batteryVoltage = 12.34
              ..batterySoc = 0.67),
        );
        await Future<void>.delayed(Duration.zero);

        expect(firstRuntime, isNotNull);
        expect(secondRuntime, isNotNull);
        expect(
          provider
              .runtimeForProfile('192.168.1.10:55533')!
              .telemetryState
              .batteryVoltage,
          closeTo(12.34, 1e-9),
        );
        expect(
          provider
              .runtimeForProfile('192.168.1.11:55533')!
              .telemetryState
              .batteryVoltage,
          isNot(closeTo(12.34, 1e-9)),
        );
        expect(provider.selectedRuntime, same(secondRuntime));

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'startSession fans heartbeat traffic out to connected runtimes',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final runtimeA = provider.runtimeForProfile('192.168.1.10:55533');

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();
        final runtimeB = provider.runtimeForProfile('192.168.1.11:55533');

        expect(profileApis, hasLength(2));
        expect(runtimeA, isNotNull);
        expect(runtimeB, isNotNull);
        expect(runtimeA!.connectionState, FocstimConnectionState.connected);
        expect(runtimeB!.connectionState, FocstimConnectionState.connected);

        await provider.startSession();

        expect(profileApis[0].startSignalCalls, 1);
        expect(profileApis[1].startSignalCalls, 1);

        final int axisCallsAAtStart = profileApis[0].moveAxisCalls;
        final int axisCallsBAtStart = profileApis[1].moveAxisCalls;

        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(profileApis[0].moveAxisCalls, greaterThan(axisCallsAAtStart));
        expect(profileApis[1].moveAxisCalls, greaterThan(axisCallsBAtStart));

        await provider.stopSession();

        expect(profileApis[0].stopSignalCalls, 1);
        expect(profileApis[1].stopSignalCalls, 1);
        expect(runtimeA.sessionRunning, isFalse);
        expect(runtimeB.sessionRunning, isFalse);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'shared session keeps the other runtime running when one disconnects',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final runtimeA = provider.runtimeForProfile('192.168.1.10:55533');

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();
        final runtimeB = provider.runtimeForProfile('192.168.1.11:55533');

        expect(profileApis, hasLength(2));
        expect(runtimeA, isNotNull);
        expect(runtimeB, isNotNull);

        await provider.startSession();
        await Future<void>.delayed(const Duration(milliseconds: 120));

        final int axisCallsABeforeDrop = profileApis[0].moveAxisCalls;
        final int axisCallsBBeforeDrop = profileApis[1].moveAxisCalls;

        profileApis[0].emitState(FocstimConnectionState.disconnected);
        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(runtimeA!.sessionRunning, isFalse);
        expect(runtimeA.connectionState, FocstimConnectionState.disconnected);
        expect(runtimeB!.sessionRunning, isTrue);
        expect(runtimeB.connectionState, FocstimConnectionState.connected);
        expect(runtimeB.heartbeatRunning, isTrue);
        expect(provider.captureRunning, isTrue);
        expect(provider.anySessionRunning, isTrue);
        expect(profileApis[0].moveAxisCalls, axisCallsABeforeDrop);

        await Future<void>.delayed(const Duration(milliseconds: 1100));

        expect(profileApis[1].moveAxisCalls, greaterThan(axisCallsBBeforeDrop));

        await provider.stopSession();

        expect(runtimeB.sessionRunning, isFalse);
        expect(profileApis[1].stopSignalCalls, 1);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'shared session hands off heartbeat when the selected runtime disconnects',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final runtimeA = provider.runtimeForProfile('192.168.1.10:55533');

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();
        final runtimeB = provider.runtimeForProfile('192.168.1.11:55533');

        expect(profileApis, hasLength(2));
        expect(runtimeA, isNotNull);
        expect(runtimeB, isNotNull);
        expect(provider.selectedRuntime, same(runtimeB));

        await provider.startSession();
        await Future<void>.delayed(const Duration(milliseconds: 120));

        final int axisCallsABeforeDrop = profileApis[0].moveAxisCalls;
        final int axisCallsBBeforeDrop = profileApis[1].moveAxisCalls;

        profileApis[1].emitState(FocstimConnectionState.disconnected);
        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(runtimeB!.sessionRunning, isFalse);
        expect(runtimeB.connectionState, FocstimConnectionState.disconnected);
        expect(runtimeA!.sessionRunning, isTrue);
        expect(runtimeA.connectionState, FocstimConnectionState.connected);
        expect(runtimeA.heartbeatRunning, isTrue);
        expect(provider.captureRunning, isTrue);
        expect(provider.anySessionRunning, isTrue);
        expect(profileApis[1].moveAxisCalls, axisCallsBBeforeDrop);

        await Future<void>.delayed(const Duration(milliseconds: 1100));

        expect(profileApis[0].moveAxisCalls, greaterThan(axisCallsABeforeDrop));

        await provider.stopSession();

        expect(runtimeA.sessionRunning, isFalse);
        expect(profileApis[0].stopSignalCalls, 1);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'beat intelligence settings stay global across profile switches',
      () async {
        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: api,
          captureService: capture,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        provider.setLearningEnabled(false);
        provider.setEnergyResponseStrength(1.65);
        provider.setAdaptiveLeadCorrectionGain(0.8);
        provider.setHardFillGateEnabled(true);
        await Future<void>.delayed(const Duration(milliseconds: 700));

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        expect(provider.learningEnabled, isFalse);
        expect(provider.energyResponseStrength, closeTo(1.65, 1e-9));
        expect(provider.adaptiveLeadCorrectionGain, closeTo(0.8, 1e-9));
        expect(provider.hardFillGateEnabled, isTrue);

        provider.setLearningEnabled(true);
        provider.setEnergyResponseStrength(0.9);
        provider.setAdaptiveLeadCorrectionGain(0.45);
        provider.setHardFillGateEnabled(false);
        await Future<void>.delayed(const Duration(milliseconds: 700));

        await provider.selectSavedDeviceProfile('192.168.1.10:55533');
        expect(provider.learningEnabled, isTrue);
        expect(provider.energyResponseStrength, closeTo(0.9, 1e-9));
        expect(provider.adaptiveLeadCorrectionGain, closeTo(0.45, 1e-9));
        expect(provider.hardFillGateEnabled, isFalse);

        provider.dispose();
        await capture.disposeFake();

        final _FakeFocstimApiService api2 = _FakeFocstimApiService();
        final _FakeCaptureService capture2 = _FakeCaptureService();
        final _TestConnectionProvider provider2 = _TestConnectionProvider(
          api: api2,
          captureService: capture2,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        expect(provider2.learningEnabled, isTrue);
        expect(provider2.energyResponseStrength, closeTo(0.9, 1e-9));
        expect(provider2.adaptiveLeadCorrectionGain, closeTo(0.45, 1e-9));
        expect(provider2.hardFillGateEnabled, isFalse);

        await provider2.selectSavedDeviceProfile('192.168.1.11:55533');
        expect(provider2.learningEnabled, isTrue);
        expect(provider2.energyResponseStrength, closeTo(0.9, 1e-9));
        expect(provider2.adaptiveLeadCorrectionGain, closeTo(0.45, 1e-9));
        expect(provider2.hardFillGateEnabled, isFalse);

        provider2.dispose();
        await capture2.disposeFake();
      },
    );

    test('mixed firmware runtimes use independent calibration APIs', () async {
      final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
      final List<_FakeFocstimApiService> profileApis =
          <_FakeFocstimApiService>[];
      final _FakeCaptureService capture = _FakeCaptureService();
      final _TestConnectionProvider provider = _TestConnectionProvider(
        api: initialApi,
        captureService: capture,
        apiFactory: () {
          final int index = profileApis.length;
          final _FakeFocstimApiService api = _FakeFocstimApiService(
            firmwareMajor: index == 0 ? 1 : 2,
            firmwareMinor: index == 0 ? 3 : 0,
            firmwareRevision: index == 0 ? 2 : 3,
            esp32FirmwareVersion: index == 0
                ? msg.FirmwareVersion(
                    major: 1,
                    minor: 0,
                    revision: 0,
                    branch: 'esp-main',
                  )
                : null,
          );
          profileApis.add(api);
          return api;
        },
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));
      await provider.setOutputMode(OutputModeSelection.threePhase);
      await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
      await provider.testConnect();
      await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
      await provider.testConnect();

      final DeviceRuntime runtimeA = provider.runtimeForProfile(
        '192.168.1.10:55533',
      )!;
      final DeviceRuntime runtimeB = provider.runtimeForProfile(
        '192.168.1.11:55533',
      )!;
      expect(runtimeA.protocolMode, FocstimProtocolMode.legacyV1);
      expect(runtimeB.protocolMode, FocstimProtocolMode.currentV2);
      expect(runtimeB.firmware?.esp32Firmware, isNull);

      await provider.startSession();
      expect(profileApis, hasLength(2));
      expect(
        profileApis[0].sentAxes,
        containsAll(<enums.AxisType>[
          enums.AxisType.AXIS_CALIBRATION_3_UP,
          enums.AxisType.AXIS_CALIBRATION_3_LEFT,
          enums.AxisType.AXIS_CALIBRATION_3_CENTER,
        ]),
      );
      expect(
        profileApis[0].sentAxes,
        isNot(contains(enums.AxisType.AXIS_CALIBRATION_3_A)),
      );
      expect(
        profileApis[1].sentAxes,
        containsAll(<enums.AxisType>[
          enums.AxisType.AXIS_CALIBRATION_3_A,
          enums.AxisType.AXIS_CALIBRATION_3_B,
          enums.AxisType.AXIS_CALIBRATION_3_C,
          enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER,
        ]),
      );
      expect(
        profileApis[1].sentAxes,
        isNot(contains(enums.AxisType.AXIS_CALIBRATION_3_UP)),
      );

      profileApis[1].sentAxes.clear();
      provider.setCal3Neutral(-1.0);
      expect(
        profileApis[1].sentAxes,
        containsAll(<enums.AxisType>[
          enums.AxisType.AXIS_CALIBRATION_3_A,
          enums.AxisType.AXIS_CALIBRATION_3_B,
          enums.AxisType.AXIS_CALIBRATION_3_C,
          enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER,
        ]),
      );
      expect(
        profileApis[1].sentAxes,
        isNot(contains(enums.AxisType.AXIS_CALIBRATION_3_UP)),
      );

      await provider.stopSession();
      provider.dispose();
      await capture.disposeFake();
    });

    test(
      'device profiles load from legacy prefs and update on connect',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          UserSettings.prefsHostKey: '192.168.1.50',
          UserSettings.prefsPortKey: 55533,
          UserSettings.prefsHostHistoryKey: <String>[
            '192.168.1.51',
            '192.168.1.52',
          ],
        });

        final _FakeFocstimApiService api = _FakeFocstimApiService();
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: api,
          captureService: capture,
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        expect(provider.savedDeviceProfiles, hasLength(3));
        expect(provider.selectedDeviceProfileId, '192.168.1.50:55533');
        expect(provider.host, '192.168.1.50');

        provider.setHost('192.168.1.99');
        await provider.testConnect();

        expect(provider.savedDeviceProfiles.first.host, '192.168.1.99');
        expect(provider.selectedDeviceProfileId, '192.168.1.99:55533');

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'stop keeps sockets open and next start reconnects an idle dropped device',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeA = provider.runtimeForProfile(
          '192.168.1.10:55533',
        )!;

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeB = provider.runtimeForProfile(
          '192.168.1.11:55533',
        )!;

        expect(profileApis, hasLength(2));
        expect(runtimeA.connectionState, FocstimConnectionState.connected);
        expect(runtimeB.connectionState, FocstimConnectionState.connected);

        await provider.startSession();
        expect(profileApis[0].startSignalCalls, 1);
        expect(profileApis[1].startSignalCalls, 1);
        expect(provider.isProfileInPlayGroup('192.168.1.10:55533'), isTrue);
        expect(provider.isProfileInPlayGroup('192.168.1.11:55533'), isTrue);

        await provider.stopSession();

        expect(profileApis[0].stopSignalCalls, 1);
        expect(profileApis[1].stopSignalCalls, 1);
        expect(runtimeA.sessionRunning, isFalse);
        expect(runtimeB.sessionRunning, isFalse);
        // Stop keeps sockets open and leaves the play group unchanged.
        expect(runtimeA.connectionState, FocstimConnectionState.connected);
        expect(runtimeB.connectionState, FocstimConnectionState.connected);
        expect(provider.isProfileInPlayGroup('192.168.1.10:55533'), isTrue);
        expect(provider.isProfileInPlayGroup('192.168.1.11:55533'), isTrue);

        final int connectsABeforeSecondStart = profileApis[0].connectCalls;
        final int connectsBBeforeSecondStart = profileApis[1].connectCalls;

        // First-connected device drops its (now idle) socket while stopped.
        profileApis[0].emitState(FocstimConnectionState.disconnected);
        await Future<void>.delayed(Duration.zero);
        expect(runtimeA.connectionState, FocstimConnectionState.disconnected);
        expect(provider.isProfileInPlayGroup('192.168.1.10:55533'), isTrue);

        await provider.startSession();
        await Future<void>.delayed(const Duration(milliseconds: 120));

        // Both devices reconnect, not only the selected one.
        expect(profileApis[0].connectCalls, connectsABeforeSecondStart + 1);
        expect(profileApis[1].connectCalls, connectsBBeforeSecondStart + 1);
        expect(profileApis[0].startSignalCalls, 2);
        expect(profileApis[1].startSignalCalls, 2);
        expect(runtimeA.connectionState, FocstimConnectionState.connected);
        expect(runtimeB.connectionState, FocstimConnectionState.connected);
        expect(runtimeA.sessionRunning, isTrue);
        expect(runtimeB.sessionRunning, isTrue);

        final int axisCallsA = profileApis[0].moveAxisCalls;
        final int axisCallsB = profileApis[1].moveAxisCalls;
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        expect(profileApis[0].moveAxisCalls, greaterThan(axisCallsA));
        expect(profileApis[1].moveAxisCalls, greaterThan(axisCallsB));

        await provider.stopSession();
        expect(profileApis[0].stopSignalCalls, 2);
        expect(profileApis[1].stopSignalCalls, 2);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'secondary device failing to reconnect keeps the session on the others',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeA = provider.runtimeForProfile(
          '192.168.1.10:55533',
        )!;

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeB = provider.runtimeForProfile(
          '192.168.1.11:55533',
        )!;

        expect(profileApis, hasLength(2));
        await provider.startSession();
        await provider.stopSession();

        // The first device can no longer be reached on the next Play.
        profileApis[0].failConnect = true;

        await provider.startSession();
        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(runtimeB.sessionRunning, isTrue);
        expect(runtimeB.connectionState, FocstimConnectionState.connected);
        expect(runtimeA.sessionRunning, isFalse);
        expect(
          runtimeA.connectionState,
          isNot(FocstimConnectionState.connected),
        );
        expect(provider.anySessionRunning, isTrue);
        expect(provider.lastError, contains('192.168.1.10'));
        expect(provider.isProfileInPlayGroup('192.168.1.10:55533'), isTrue);

        final int axisCallsB = profileApis[1].moveAxisCalls;
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        expect(profileApis[1].moveAxisCalls, greaterThan(axisCallsB));

        await provider.stopSession();

        // The next Play retries the device that failed to reconnect.
        profileApis[0].failConnect = false;
        await provider.startSession();
        expect(runtimeA.sessionRunning, isTrue);
        expect(runtimeB.sessionRunning, isTrue);
        await provider.stopSession();

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'disconnectProfile removes the device from the play group and next Play skips it',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeA = provider.runtimeForProfile(
          '192.168.1.10:55533',
        )!;

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeB = provider.runtimeForProfile(
          '192.168.1.11:55533',
        )!;

        await provider.startSession();
        await provider.stopSession();

        await provider.disconnectProfile('192.168.1.10:55533');

        expect(provider.isProfileInPlayGroup('192.168.1.10:55533'), isFalse);
        expect(provider.isProfileInPlayGroup('192.168.1.11:55533'), isTrue);
        expect(runtimeA.connectionState, FocstimConnectionState.disconnected);
        expect(runtimeB.connectionState, FocstimConnectionState.connected);

        await provider.startSession();

        expect(profileApis[0].startSignalCalls, 1);
        expect(profileApis[1].startSignalCalls, 2);
        expect(runtimeA.sessionRunning, isFalse);
        expect(runtimeB.sessionRunning, isTrue);

        await provider.stopSession();
        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'testConnect on a second endpoint does not hijack a live connection',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeA = provider.runtimeForProfile(
          '192.168.1.10:55533',
        )!;
        expect(runtimeA.connectionState, FocstimConnectionState.connected);
        expect(profileApis, hasLength(1));

        // Type a new endpoint while the first device is still connected.
        provider.setHost('192.168.1.12');
        await provider.testConnect();

        expect(profileApis, hasLength(2));
        expect(provider.selectedDeviceProfileId, '192.168.1.12:55533');
        final DeviceRuntime runtimeC = provider.runtimeForProfile(
          '192.168.1.12:55533',
        )!;
        expect(identical(runtimeC, runtimeA), isFalse);
        expect(provider.selectedRuntime, same(runtimeC));
        expect(runtimeC.connectionState, FocstimConnectionState.connected);
        // The first runtime stays mapped and connected.
        expect(
          provider.runtimeForProfile('192.168.1.10:55533'),
          same(runtimeA),
        );
        expect(runtimeA.connectionState, FocstimConnectionState.connected);
        expect(identical(runtimeA.transport, profileApis[0]), isTrue);

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test(
      'selectSavedDeviceProfile is ignored while a session is running',
      () async {
        final _FakeFocstimApiService initialApi = _FakeFocstimApiService();
        final List<_FakeFocstimApiService> profileApis =
            <_FakeFocstimApiService>[];
        final _FakeCaptureService capture = _FakeCaptureService();
        final _TestConnectionProvider provider = _TestConnectionProvider(
          api: initialApi,
          captureService: capture,
          apiFactory: () {
            final _FakeFocstimApiService api = _FakeFocstimApiService();
            profileApis.add(api);
            return api;
          },
        );

        await Future<void>.delayed(const Duration(milliseconds: 350));

        await provider.saveDeviceProfile(host: '192.168.1.10', port: 55533);
        await provider.testConnect();
        final DeviceRuntime runtimeA = provider.runtimeForProfile(
          '192.168.1.10:55533',
        )!;

        await provider.saveDeviceProfile(host: '192.168.1.11', port: 55533);
        await provider.testConnect();

        await provider.startSession();
        expect(provider.selectedDeviceProfileId, '192.168.1.11:55533');
        expect(provider.canChangeSelectedDeviceProfile, isFalse);

        await provider.selectSavedDeviceProfile('192.168.1.10:55533');
        expect(provider.selectedDeviceProfileId, '192.168.1.11:55533');

        await provider.stopSession();
        expect(provider.canChangeSelectedDeviceProfile, isTrue);

        await provider.selectSavedDeviceProfile('192.168.1.10:55533');
        expect(provider.selectedDeviceProfileId, '192.168.1.10:55533');
        expect(provider.selectedRuntime, same(runtimeA));

        provider.dispose();
        await capture.disposeFake();
      },
    );

    test('play group persists across provider instances', () async {
      final _FakeFocstimApiService api1 = _FakeFocstimApiService();
      final _FakeCaptureService capture1 = _FakeCaptureService();
      final _TestConnectionProvider provider1 = _TestConnectionProvider(
        api: api1,
        captureService: capture1,
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      await provider1.saveDeviceProfile(host: '192.168.1.10', port: 55533);
      await provider1.saveDeviceProfile(host: '192.168.1.11', port: 55533);
      await provider1.setProfileInPlayGroup('192.168.1.10:55533', true);
      await provider1.setProfileInPlayGroup('192.168.1.11:55533', true);
      expect(
        provider1.playGroupProfileIds,
        containsAll(<String>['192.168.1.10:55533', '192.168.1.11:55533']),
      );

      provider1.dispose();
      await capture1.disposeFake();

      final _FakeFocstimApiService api2 = _FakeFocstimApiService();
      final _FakeCaptureService capture2 = _FakeCaptureService();
      final _TestConnectionProvider provider2 = _TestConnectionProvider(
        api: api2,
        captureService: capture2,
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(provider2.isProfileInPlayGroup('192.168.1.10:55533'), isTrue);
      expect(provider2.isProfileInPlayGroup('192.168.1.11:55533'), isTrue);

      provider2.dispose();
      await capture2.disposeFake();
    });
  });
}
