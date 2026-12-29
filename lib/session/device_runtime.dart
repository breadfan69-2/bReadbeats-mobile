import 'dart:async';

import '../generated/protobuf/constants.pbenum.dart' as enums;
import '../generated/protobuf/focstim_rpc.pb.dart' as rpc;
import '../models/device_models.dart';
import '../models/device_profile.dart';
import '../providers/button_state_machine.dart';
import '../providers/calibration_controller.dart';
import '../providers/heartbeat_loop_controller.dart';
import '../providers/telemetry_state.dart';
import '../services/focstim_api_service.dart';
import 'session_controller.dart';
import 'session_runtime_controller.dart';

class DeviceRuntime {
  DeviceRuntime({required this.transport, this.profile})
    : sessionController = SessionController(transport: transport);

  DeviceProfile? profile;
  final FocstimApiService transport;
  final SessionController sessionController;
  final SessionRuntimeController sessionRuntimeController =
      SessionRuntimeController();
  final HeartbeatLoopController heartbeatLoop = HeartbeatLoopController();
  final CalibrationController calibrationController = CalibrationController();
  final ButtonStateMachine buttonStateMachine = ButtonStateMachine();
  final TelemetryState telemetryState = TelemetryState();
  double cal3Neutral = 0.0;
  double cal3Right = 0.0;
  double cal3Center = -0.7;
  double cal4A = 0.0;
  double cal4B = 0.0;
  double cal4C = 0.0;
  double cal4D = 0.0;
  StreamSubscription<FocstimConnectionState>? _stateSubscription;
  StreamSubscription<rpc.Notification>? _notificationSubscription;

  FocstimConnectionState get connectionState =>
      sessionController.connectionState;
  bool get sessionRunning => sessionController.sessionRunning;
  FocstimFirmwareVersion? get firmware => sessionController.firmware;
  FocstimCapabilities? get capabilities => sessionController.capabilities;
  FocstimProtocolMode get protocolMode => sessionController.protocolMode;
  String get imuStreamingStatus => sessionController.imuStreamingStatus;
  int get motionCommandTicks => sessionRuntimeController.motionCommandTicks;
  double get lastAmplitudeAmps => sessionRuntimeController.lastAmplitudeAmps;
  bool get heartbeatRunning => heartbeatLoop.running;

  void updateProfile(DeviceProfile? nextProfile) {
    profile = nextProfile;
  }

  void updateCalibrationValues({
    required double cal3Neutral,
    required double cal3Right,
    required double cal3Center,
    required double cal4A,
    required double cal4B,
    required double cal4C,
    required double cal4D,
  }) {
    this.cal3Neutral = cal3Neutral;
    this.cal3Right = cal3Right;
    this.cal3Center = cal3Center;
    this.cal4A = cal4A;
    this.cal4B = cal4B;
    this.cal4C = cal4C;
    this.cal4D = cal4D;
  }

  void markConnectionState(FocstimConnectionState state) {
    sessionController.markConnectionState(state);
  }

  void bindTransportStreams({
    required void Function(
      FocstimConnectionState state,
      FocstimConnectionState previous,
    )
    onStateChanged,
    required void Function(rpc.Notification notification) onNotification,
  }) {
    _stateSubscription = transport.stateStream.listen((
      FocstimConnectionState state,
    ) {
      final FocstimConnectionState previous = connectionState;
      markConnectionState(state);
      onStateChanged(state, previous);
    });

    _notificationSubscription = transport.notifications.listen(onNotification);
  }

  Future<void> cancelTransportStreams() async {
    await _stateSubscription?.cancel();
    await _notificationSubscription?.cancel();
    _stateSubscription = null;
    _notificationSubscription = null;
  }

  Future<void> connectOnly({required String host, required int port}) {
    return sessionController.connectOnly(host, port);
  }

  Future<void> prepareAndStartSignal({
    required String host,
    required int port,
    required OutputModeSelection outputMode,
    required bool enableImuStreaming,
    required Future<void> Function() beforeStartSignal,
    required void Function() onConnectionLost,
  }) {
    return sessionController.prepareAndStartSignal(
      host: host,
      port: port,
      outputMode: outputMode,
      enableImuStreaming: enableImuStreaming,
      beforeStartSignal: beforeStartSignal,
      onConnectionLost: onConnectionLost,
    );
  }

  void beginSession() {
    sessionRuntimeController.beginSession();
  }

  void markSessionRunning(bool running) {
    sessionController.markSessionRunning(running);
  }

  void clearSessionClock() {
    sessionRuntimeController.clearSessionClock();
  }

  double startupRampAt({
    required double nowSec,
    required double startupRampDurationSec,
  }) {
    return sessionRuntimeController.startupRampAt(
      nowSec: nowSec,
      startupRampDurationSec: startupRampDurationSec,
    );
  }

  void resetImuState({String status = 'not_requested'}) {
    sessionController.resetImuState(status: status);
  }

  Future<void> disconnect() {
    return sessionController.disconnect();
  }

  void stopWatchdog() {
    sessionController.stopWatchdog();
  }

  Future<void> stopSignalSession() {
    return sessionController.stopSignalSession();
  }

  Future<void> stopSignalKeepConnection() {
    return sessionController.stopSignalKeepConnection();
  }

  void handleConnectionLost() {
    sessionController.handleConnectionLost();
  }

  void resetButtonState({required bool resetMute}) {
    buttonStateMachine.reset(resetMute: resetMute);
  }

  void resetMotionActivity({bool resetTicks = false}) {
    sessionRuntimeController.resetMotionActivity(resetTicks: resetTicks);
  }

  bool isAudioMotionActive({
    required int nowMs,
    required bool sessionRunning,
    required bool captureRunning,
    required bool liveGateOpen,
    required double motionDriveLevel,
  }) {
    return sessionRuntimeController.isAudioMotionActive(
      nowMs: nowMs,
      sessionRunning: sessionRunning,
      captureRunning: captureRunning,
      liveGateOpen: liveGateOpen,
      motionDriveLevel: motionDriveLevel,
    );
  }

  void startHeartbeat({
    required Duration interval,
    required void Function() onTick,
  }) {
    heartbeatLoop.start(interval: interval, onTick: onTick);
  }

  void stopHeartbeat() {
    heartbeatLoop.stop();
  }

  bool tryBeginHeartbeatTick({
    required bool sessionRunning,
    required bool connected,
  }) {
    return heartbeatLoop.tryBeginTick(
      sessionRunning: sessionRunning,
      connected: connected,
    );
  }

  void endHeartbeatTick() {
    heartbeatLoop.endTick();
  }

  double consumeHeartbeatDtSec(double nowSec) {
    return heartbeatLoop.consumeDtSec(nowSec);
  }

  bool shouldForceHeartbeatSync(double nowSec) {
    return heartbeatLoop.shouldForceSync(nowSec);
  }

  void markHeartbeatFullSync(double nowSec) {
    heartbeatLoop.markFullSync(nowSec);
  }

  bool shouldSendHeartbeatAxis({
    required int axisKey,
    required double value,
    required bool forceSync,
  }) {
    return heartbeatLoop.shouldSendAxis(
      axisKey: axisKey,
      value: value,
      forceSync: forceSync,
    );
  }

  void resetHeartbeatTickClock() {
    heartbeatLoop.resetTickClock();
  }

  void recordCalibrationOutput({
    required double amplitudeToSend,
    required int nowMs,
  }) {
    sessionRuntimeController.recordCalibrationOutput(
      amplitudeToSend: amplitudeToSend,
      nowMs: nowMs,
    );
  }

  void recordMotionOutput({
    required double amplitudeToSend,
    required double base,
    required double amplitudeAmps,
    required int nowMs,
  }) {
    sessionRuntimeController.recordMotionOutput(
      amplitudeToSend: amplitudeToSend,
      base: base,
      amplitudeAmps: amplitudeAmps,
      nowMs: nowMs,
    );
  }

  void handleNotification({
    required rpc.Notification notification,
    required int nowMs,
    required void Function(enums.ButtonState state) onHardwareButtonState,
  }) {
    telemetryState.recordNotification(
      notification: notification,
      nowMs: nowMs,
      droppedFrames: transport.hdlcDroppedFrameCount,
    );

    if (notification.whichNotification() ==
        rpc.Notification_Notification.notificationButtonPress) {
      onHardwareButtonState(notification.notificationButtonPress.state);
    }

    telemetryState.applyNotificationPayload(notification: notification);
  }

  void resetTelemetry() {
    heartbeatLoop.resetDeltaSyncState();
    telemetryState.clear();
  }

  void dispose() {
    heartbeatLoop.dispose();
    clearSessionClock();
    stopWatchdog();
    buttonStateMachine.dispose();
  }
}
