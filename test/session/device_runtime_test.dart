import 'dart:async';

import 'package:breadbeats_mobile/generated/protobuf/constants.pbenum.dart'
    as enums;
import 'package:breadbeats_mobile/generated/protobuf/focstim_rpc.pb.dart'
    as rpc;
import 'package:breadbeats_mobile/generated/protobuf/notifications.pb.dart'
    as notif;
import 'package:breadbeats_mobile/session/device_runtime.dart';
import 'package:breadbeats_mobile/models/device_models.dart';
import 'package:breadbeats_mobile/services/focstim_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFocstimApiService extends FocstimApiService {
  _FakeFocstimApiService({required this.droppedFrames});

  final int droppedFrames;
  final StreamController<rpc.Notification> _notificationController =
      StreamController<rpc.Notification>.broadcast();
  final StreamController<FocstimConnectionState> _stateController =
      StreamController<FocstimConnectionState>.broadcast();

  @override
  int get hdlcDroppedFrameCount => droppedFrames;

  @override
  Stream<rpc.Notification> get notifications => _notificationController.stream;

  @override
  Stream<FocstimConnectionState> get stateStream => _stateController.stream;

  void emitConnectionState(FocstimConnectionState state) {
    _stateController.add(state);
  }

  void emitNotification(rpc.Notification notification) {
    _notificationController.add(notification);
  }

  Future<void> disposeFake() async {
    await _notificationController.close();
    await _stateController.close();
  }
}

void main() {
  group('DeviceRuntime', () {
    test('handleNotification records battery telemetry on the runtime', () {
      final DeviceRuntime runtime = DeviceRuntime(
        transport: _FakeFocstimApiService(droppedFrames: 4),
      );

      runtime.handleNotification(
        notification: rpc.Notification()
          ..notificationBattery = (notif.NotificationBattery()
            ..batteryVoltage = 12.3
            ..batterySoc = 0.61
            ..wallPowerPresent = true
            ..chipTemperature = 28.5),
        nowMs: 1000,
        onHardwareButtonState: (_) {},
      );

      expect(runtime.telemetryState.notificationCount, 1);
      expect(runtime.telemetryState.lastCategory, 'battery');
      expect(runtime.telemetryState.hdlcDroppedFrames, 4);
      expect(runtime.telemetryState.batteryVoltage, closeTo(12.3, 1e-9));
      expect(runtime.telemetryState.batterySoc, closeTo(61.0, 1e-9));
      expect(runtime.telemetryState.wallPowerPresent, isTrue);
      expect(
        runtime.telemetryState.batteryChipTemperature,
        closeTo(28.5, 1e-9),
      );
    });

    test('handleNotification delegates button presses to the callback', () {
      final DeviceRuntime runtime = DeviceRuntime(
        transport: _FakeFocstimApiService(droppedFrames: 0),
      );
      enums.ButtonState? observedState;

      runtime.handleNotification(
        notification: rpc.Notification()
          ..notificationButtonPress = (notif.NotificationButtonPress()
            ..state = enums.ButtonState.BUTTON_DOWN
            ..timestampMs = 321),
        nowMs: 1500,
        onHardwareButtonState: (enums.ButtonState state) {
          observedState = state;
        },
      );

      expect(observedState, enums.ButtonState.BUTTON_DOWN);
      expect(runtime.telemetryState.notificationCount, 1);
      expect(runtime.telemetryState.lastCategory, 'button_press');
      expect(runtime.telemetryState.buttonState, 'BUTTON_DOWN');
      expect(runtime.telemetryState.buttonTimestampMs, 321);
    });

    test(
      'bindTransportStreams updates runtime state and forwards notifications',
      () async {
        final _FakeFocstimApiService api = _FakeFocstimApiService(
          droppedFrames: 2,
        );
        final DeviceRuntime runtime = DeviceRuntime(transport: api);
        final List<FocstimConnectionState> observedStates =
            <FocstimConnectionState>[];
        int notificationCount = 0;

        runtime.bindTransportStreams(
          onStateChanged:
              (FocstimConnectionState state, FocstimConnectionState previous) {
                observedStates.add(previous);
                observedStates.add(state);
              },
          onNotification: (rpc.Notification notification) {
            notificationCount += 1;
          },
        );

        api.emitConnectionState(FocstimConnectionState.connected);
        api.emitNotification(
          rpc.Notification()
            ..notificationBattery = (notif.NotificationBattery()
              ..batteryVoltage = 12.0
              ..batterySoc = 0.5),
        );
        await Future<void>.delayed(Duration.zero);

        expect(observedStates, <FocstimConnectionState>[
          FocstimConnectionState.disconnected,
          FocstimConnectionState.connected,
        ]);
        expect(runtime.connectionState, FocstimConnectionState.connected);
        expect(notificationCount, 1);

        await runtime.cancelTransportStreams();
        await api.disposeFake();
      },
    );
  });
}
