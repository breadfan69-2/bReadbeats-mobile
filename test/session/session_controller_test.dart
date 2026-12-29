import 'package:breadbeats_mobile/generated/protobuf/constants.pbenum.dart'
    as enums;
import 'package:breadbeats_mobile/generated/protobuf/focstim_rpc.pb.dart'
    as rpc;
import 'package:breadbeats_mobile/generated/protobuf/messages.pb.dart' as msg;
import 'package:breadbeats_mobile/models/device_models.dart';
import 'package:breadbeats_mobile/services/focstim_api_service.dart';
import 'package:breadbeats_mobile/session/device_transport.dart';
import 'package:breadbeats_mobile/session/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts supported legacy and current STM32 firmware', () async {
    final List<(int, int, int, FocstimProtocolMode)> cases =
        <(int, int, int, FocstimProtocolMode)>[
          (1, 1, 0, FocstimProtocolMode.legacyV1),
          (1, 3, 2, FocstimProtocolMode.legacyV1),
          (2, 0, 0, FocstimProtocolMode.currentV2),
          (2, 0, 3, FocstimProtocolMode.currentV2),
        ];
    for (final (int major, int minor, int revision, FocstimProtocolMode mode)
        in cases) {
      final SessionController controller = SessionController(
        transport: _FakeTransport(_firmware(major, minor, revision: revision)),
      );
      await controller.connectOnly('127.0.0.1', 55533);
      expect(controller.protocolMode, mode);
      expect(controller.firmware?.revision, revision);
      expect(controller.firmware?.esp32Firmware, isNull);
    }
  });

  test(
    'rejects unsupported versions, branches, and missing STM32 data',
    () async {
      final List<msg.ResponseFirmwareVersion> responses =
          <msg.ResponseFirmwareVersion>[
            _firmware(1, 0),
            _firmware(3, 0),
            _firmware(2, 0, branch: 'development'),
            _firmware(2, 0, includeStm32: false),
          ];
      for (final msg.ResponseFirmwareVersion response in responses) {
        final SessionController controller = SessionController(
          transport: _FakeTransport(response),
        );
        await expectLater(
          controller.connectOnly('127.0.0.1', 55533),
          throwsA(isA<FocstimApiException>()),
        );
      }
    },
  );

  test('ESP32 metadata is optional and never selects protocol mode', () async {
    final SessionController controller = SessionController(
      transport: _FakeTransport(
        _firmware(
          1,
          1,
          esp32: msg.FirmwareVersion(
            major: 9,
            minor: 8,
            revision: 7,
            branch: 'esp-main',
          ),
        ),
      ),
    );
    await controller.connectOnly('127.0.0.1', 55533);
    expect(controller.protocolMode, FocstimProtocolMode.legacyV1);
    expect(controller.firmware?.esp32Firmware?.pretty, '9.8.7 (esp-main)');
  });

  test('current protocol is available before session priming', () async {
    final _FakeTransport transport = _FakeTransport(
      _firmware(2, 0, revision: 3),
    );
    final SessionController controller = SessionController(
      transport: transport,
    );
    FocstimProtocolMode? modeDuringPrimer;
    await controller.prepareAndStartSignal(
      host: '127.0.0.1',
      port: 55533,
      outputMode: OutputModeSelection.threePhase,
      beforeStartSignal: () async {
        modeDuringPrimer = controller.protocolMode;
      },
      onConnectionLost: () {},
    );
    expect(modeDuringPrimer, FocstimProtocolMode.currentV2);
    expect(transport.startSignalCalls, 1);
    controller.stopWatchdog();
  });

  test(
    'stopSignalKeepConnection stops the signal without disconnecting',
    () async {
      final _FakeTransport transport = _FakeTransport(
        _firmware(2, 0, revision: 3),
      );
      final SessionController controller = SessionController(
        transport: transport,
      );
      await controller.prepareAndStartSignal(
        host: '127.0.0.1',
        port: 55533,
        outputMode: OutputModeSelection.threePhase,
        beforeStartSignal: () async {},
        onConnectionLost: () {},
      );
      controller.markConnectionState(FocstimConnectionState.connected);
      final int disconnectsAfterStart = transport.disconnectCalls;

      await controller.stopSignalKeepConnection();

      expect(transport.stopSignalCalls, 1);
      expect(transport.disconnectCalls, disconnectsAfterStart);
      expect(controller.sessionRunning, isFalse);
    },
  );

  test('stopSignalSession still tears the transport down', () async {
    final _FakeTransport transport = _FakeTransport(
      _firmware(2, 0, revision: 3),
    );
    final SessionController controller = SessionController(
      transport: transport,
    );
    await controller.prepareAndStartSignal(
      host: '127.0.0.1',
      port: 55533,
      outputMode: OutputModeSelection.threePhase,
      beforeStartSignal: () async {},
      onConnectionLost: () {},
    );
    controller.markConnectionState(FocstimConnectionState.connected);
    final int disconnectsAfterStart = transport.disconnectCalls;

    await controller.stopSignalSession();

    expect(transport.stopSignalCalls, 1);
    expect(transport.disconnectCalls, disconnectsAfterStart + 1);
    expect(controller.sessionRunning, isFalse);
  });

  test(
    'stopSignalKeepConnection disconnects when the stop cannot be confirmed',
    () async {
      final _FakeTransport transport = _FakeTransport(
        _firmware(2, 0, revision: 3),
      );
      final SessionController controller = SessionController(
        transport: transport,
      );
      await controller.prepareAndStartSignal(
        host: '127.0.0.1',
        port: 55533,
        outputMode: OutputModeSelection.threePhase,
        beforeStartSignal: () async {},
        onConnectionLost: () {},
      );
      controller.markConnectionState(FocstimConnectionState.connected);
      final int disconnectsAfterStart = transport.disconnectCalls;
      transport.failStopSignal = true;

      await expectLater(
        controller.stopSignalKeepConnection(),
        throwsA(isA<Exception>()),
      );

      expect(transport.disconnectCalls, disconnectsAfterStart + 1);
      expect(controller.sessionRunning, isFalse);
    },
  );
}

msg.ResponseFirmwareVersion _firmware(
  int major,
  int minor, {
  int revision = 0,
  String branch = 'main',
  msg.FirmwareVersion? esp32,
  bool includeStm32 = true,
}) {
  return msg.ResponseFirmwareVersion(
    board: enums.BoardIdentifier.BOARD_FOCSTIM_V4,
    stm32FirmwareVersion2: includeStm32
        ? msg.FirmwareVersion(
            major: major,
            minor: minor,
            revision: revision,
            branch: branch,
          )
        : null,
    esp32FirmwareVersion: esp32,
  );
}

class _FakeTransport implements DeviceTransport {
  _FakeTransport(this.firmwareResponse);

  final msg.ResponseFirmwareVersion firmwareResponse;
  int startSignalCalls = 0;
  int stopSignalCalls = 0;
  int disconnectCalls = 0;
  bool failStopSignal = false;
  bool _connected = true;

  @override
  Stream<rpc.Notification> get notifications => const Stream.empty();
  @override
  Stream<FocstimConnectionState> get stateStream => const Stream.empty();
  @override
  int get lastResponseMs => DateTime.now().millisecondsSinceEpoch;
  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(
    String host,
    int port, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    _connected = true;
  }
  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    _connected = false;
  }
  @override
  Future<msg.ResponseFirmwareVersion> getFirmwareVersion() async =>
      firmwareResponse;
  @override
  Future<msg.ResponseCapabilitiesGet> getCapabilities() async {
    return msg.ResponseCapabilitiesGet(
      threephase: true,
      fourphase: true,
      maximumWaveformAmplitudeAmps: 0.2,
    );
  }

  @override
  Future<void> startSignal(enums.OutputMode mode) async {
    startSignalCalls++;
  }

  @override
  Future<void> stopSignal() async {
    stopSignalCalls++;
    if (failStopSignal) {
      throw Exception('stop failed');
    }
  }
  @override
  Future<void> startLsm6dsox({
    double imuSamplerateHz = 104.0,
    double accFullscaleG = 4.0,
    double gyrFullscaleDps = 500.0,
  }) async {}
  @override
  Future<void> stopLsm6dsox() async {}
  @override
  Future<void> zeroAllAxes() async {}
  @override
  Future<rpc.Response> sendRequest(
    void Function(rpc.Request request) applyRequest, {
    int? timeoutMs,
  }) {
    throw UnimplementedError();
  }
}
