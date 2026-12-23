// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'bReadbeats';

  @override
  String get audioTitle => 'AUDIO';

  @override
  String get audioSource => 'SOURCE';

  @override
  String get audioRefresh => 'Refresh';

  @override
  String get audioRefreshAppList => 'Refresh app list';

  @override
  String get audioStart => 'Start';

  @override
  String get audioStop => 'Stop';

  @override
  String get audioNoSource => 'No source';

  @override
  String get brainTitle => 'BRAIN';

  @override
  String get brainLearning => 'Learning';

  @override
  String get brainTempoHold => 'Tempo Hold';

  @override
  String get brainAdaptiveLead => 'Adaptive Lead';

  @override
  String get brainHardFillGate => 'Hard Fill Gate';

  @override
  String get brainOff => 'Off';

  @override
  String get deviceTitle => 'DEVICE';

  @override
  String get deviceDisconnected => 'Disconnected';

  @override
  String get deviceConnecting => 'Connecting...';

  @override
  String get deviceConnected => 'Connected';

  @override
  String get deviceError => 'Error';

  @override
  String get pickAudioSource => 'Pick audio source';

  @override
  String get noCapturableApps =>
      'No capturable apps found.\nOpen a music player first.';

  @override
  String get audioCaptureFailed => 'Audio capture failed — check your source.';

  @override
  String get levelTitle => 'LEVEL';

  @override
  String get gateOpen => 'Gate open';

  @override
  String get gateClosed => 'Gate closed';

  @override
  String get selectAppToStartCapture => 'Select an app above to start capture.';

  @override
  String get selectedAppBlockedOrSilent =>
      'Selected app appears blocked or silent.';

  @override
  String get audioMonitoring => 'MONITORING';

  @override
  String get sensitivity => 'Sensitivity';

  @override
  String get bassMonitorHz => 'Bass Monitor (Hz)';

  @override
  String get onsetSensitivityWindow => 'Onset Sensitivity Window';

  @override
  String get onsetSmoothing => 'Onset Smoothing';

  @override
  String get noAppsFoundRefresh => 'No apps found — tap refresh';

  @override
  String get selectApp => 'Select app…';

  @override
  String get selectAppToCapture => 'SELECT APP TO CAPTURE';

  @override
  String get audioCapture => 'Audio Capture';

  @override
  String get deviceAdd => 'Add device';

  @override
  String get devicePortLabel => 'Port';

  @override
  String get deviceConnection => 'Device Connection';

  @override
  String electrodeLabels(Object electrodeLabel) {
    return 'Electrode $electrodeLabel (dB)';
  }

  @override
  String fwPrettyBoard(Object board, Object pretty) {
    return 'FW $pretty  •  $board';
  }

  @override
  String get enableImuSensorStreaming => 'Enable IMU sensor streaming';

  @override
  String imuSensorsDesc(Object imuCapabilityStatus, Object imuStreamingStatus) {
    return 'LSM6DSOX on-device sensors. Applies on next session start. Capability: $imuCapabilityStatus • Status: $imuStreamingStatus';
  }

  @override
  String get calibrationTitle => 'CALIBRATION';

  @override
  String get threePhaseCalibration => '3-Phase Calibration';

  @override
  String get fourPhaseCalibration => '4-Phase Calibration';

  @override
  String get outputMode => 'Output Mode';

  @override
  String get testPattern => 'Test Pattern';

  @override
  String speedLabel(Object value) {
    return 'Speed ($value×)';
  }

  @override
  String get carrierFreqTitle => 'CARRIER FREQ';

  @override
  String get carrierFreqRange => 'Carrier Freq Range (Hz)';

  @override
  String get calibrationPatternUnavailable =>
      'Calibration pattern unavailable while music capture is active';

  @override
  String get intensityCap => 'Intensity Cap';

  @override
  String get tauLabel => 'Tau (μs)';

  @override
  String outputConstant(Object value) {
    return 'Output stage constant: $value Ω';
  }

  @override
  String get editing => 'Editing';

  @override
  String get playing => 'PLAYING';

  @override
  String get patternNone => 'PATTERN';

  @override
  String get patternCircleCW => 'Circle (CW)';

  @override
  String get patternCircleCCW => 'Circle (CCW)';

  @override
  String get pattern1234 => '1→2→3→4';

  @override
  String get pattern4321 => '4→3→2→1';

  @override
  String get manualModeTitle => 'MANUAL MODE';

  @override
  String get playBtn => 'Play';

  @override
  String get stopBtn => 'STOP';

  @override
  String get intensityLabel => 'Intensity';

  @override
  String get axisLabel => 'Axis';

  @override
  String get telemetryTitle => 'TELEMETRY';

  @override
  String get overview => 'OVERVIEW';

  @override
  String get signalCurrent => 'SIGNAL + CURRENT';

  @override
  String get systemBattery => 'SYSTEM / BATTERY';

  @override
  String get notifications => 'Notifications';

  @override
  String get rateLabel => 'Rate';

  @override
  String get depthLabel => 'Depth';

  @override
  String get categoriesSeen => 'Categories Seen';

  @override
  String get lastCategory => 'Last Category';

  @override
  String get hdlcDropped => 'HDLC Dropped';

  @override
  String get actualPulse => 'Actual Pulse';

  @override
  String get vDrive => 'V Drive';

  @override
  String get transformerUtil => 'Transformer Util.';

  @override
  String get voltageUtil => 'Voltage Util.';

  @override
  String get outputPower => 'Output Power';

  @override
  String get rmsLabel => 'RMS';

  @override
  String get peakLabel => 'Peak';

  @override
  String get systemVariant => 'System Variant';

  @override
  String get stm32Temp => 'STM32 Temp';

  @override
  String get batteryLabel => 'Battery';

  @override
  String get deviceVolume => 'Device Volume';

  @override
  String get pressureLabel => 'Pressure';

  @override
  String get beatIntelligenceTitle => 'BEAT INTELLIGENCE';

  @override
  String get audioInterpretation => 'AUDIO INTERPRETATION';

  @override
  String get tempoHold => 'Tempo Hold';

  @override
  String get tempoHoldDesc => 'Coast on last BPM when tempo lock drops';

  @override
  String get adaptiveLead => 'Adaptive Lead';

  @override
  String get adaptiveLeadDesc =>
      'Auto-correct phase timing from downbeat error';

  @override
  String get hardFillGate => 'Hard Fill Gate';

  @override
  String get hardFillGateDesc =>
      'Force fill/creep while the audio gate is closed';

  @override
  String get energyResponse => 'Energy Response';

  @override
  String get latencyOffset => 'Latency Offset (ms)';

  @override
  String get mlIntelligence => 'ML INTELLIGENCE';

  @override
  String get intelligenceLayer => 'Intelligence Layer';

  @override
  String get intelligenceDesc => 'ML-guided cadence hints for beat orbit speed';

  @override
  String get intelligenceInfluence => 'Intelligence Influence';

  @override
  String get leadCorrectionSpeed => 'Lead Correction Speed';

  @override
  String get waveformTitle => 'WAVEFORM';

  @override
  String get carrierFreqLabel => 'Carrier Frequency (Hz)';

  @override
  String get autoMode => 'Auto (music)';

  @override
  String get manualModeText => 'Manual';

  @override
  String get pulseFreqLabel => 'Pulse Frequency (Hz)';

  @override
  String get pulseRangeLabel => 'Pulse Range (Hz)';

  @override
  String get pulseWidthLabel => 'Pulse Width (cycles)';

  @override
  String get pulseRiseTimeLabel => 'Pulse Rise Time (cycles)';

  @override
  String get pulseIntervalRandom => 'Pulse Interval Random (%)';

  @override
  String bassInfo(Object value) {
    return 'Bass: $value Hz';
  }

  @override
  String get pulseFreq => 'PULSE FREQ';

  @override
  String get pulseTitle => 'PULSE (auto)';

  @override
  String pulseInfo(Object value) {
    return 'Pulse → $value Hz';
  }

  @override
  String rangeInfo(Object max, Object min) {
    return 'Range: $min – $max Hz\n(Adjust range in Calibration)';
  }

  @override
  String get securityWarning => 'Network Security Warning';

  @override
  String get networkSecurityDesc =>
      'This app communicates with your FOC-Stim device over unencrypted WiFi. Do not use on public or shared networks.\n\nAn attacker on the same network could intercept or inject device commands.';

  @override
  String get enterIpInfo =>
      'Enter the IP address of your FOC-Stim device. You can find it in the device\'s WiFi settings. Saved devices can be reused here without retyping the endpoint.';

  @override
  String get savedDevices => 'Saved Devices';

  @override
  String get noSavedDevices =>
      'No saved devices yet. Use Add Device to save more than one endpoint during setup.';

  @override
  String get selectedDeviceAdd => 'Selected';

  @override
  String get editingLabel => 'Editing';

  @override
  String get testConnectionBtn => 'Test Connection';

  @override
  String get disconnectBtn => 'Disconnect';

  @override
  String get threePhase => '3-Phase';

  @override
  String get fourPhase => '4-Phase';

  @override
  String get connectionDisconnected => 'Disconnected';

  @override
  String get connectionConnecting => 'Connecting...';

  @override
  String get connectionConnected => 'Connected';

  @override
  String get connectionError => 'Error';

  @override
  String get refreshBtn => 'Refresh';

  @override
  String get hostHistoryPlaceholder =>
      'Try common hosts like 192.168.1.x or your device\'s IP';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get chinese => '中文';

  @override
  String get stimPatternTitle => 'Stim Pattern';

  @override
  String get muteWarningTitle =>
      'Muted By FOC Device - Long Press Knob to Resume';

  @override
  String get outputModeLabel => 'Output Mode';

  @override
  String get stimModeLabel => 'Stim Mode';

  @override
  String get beatMode => 'Beat';

  @override
  String get onsetMode => 'Onset';

  @override
  String get fourPhaseRadiusContrast => '4P Radius Contrast';

  @override
  String get fourPhaseSpeedSpread => '4P Speed Spread';

  @override
  String get electrodeCurvesTitle => '4P Electrode Curves';

  @override
  String get electrodeCurvesDesc =>
      'Per-electrode response shaping presets for beat orbit.';

  @override
  String get curveLinear => 'Linear';

  @override
  String get curveEase => 'Ease';

  @override
  String get curveBell => 'Bell';

  @override
  String get onsetBandMappingTitle => 'Onset Band Mapping';

  @override
  String get onsetBandMappingDesc =>
      'Select 1–3 frequency bands per electrode.';

  @override
  String get bandSubBass => 'Sub';

  @override
  String get bandBass => 'Bass';

  @override
  String get bandLowMid => 'Lo-Mid';

  @override
  String get bandMid => 'Mid';

  @override
  String get bandUpperMid => 'Hi-Mid';

  @override
  String get bandPresence => 'Presence';

  @override
  String get bandBrilliance => 'Brilliance';

  @override
  String get showElectrodeBarsTitle => 'Show electrode bars on tile';

  @override
  String get showElectrodeBarsDesc =>
      'Mini intensity bars on the home screen session tile';

  @override
  String get outputSectionLabel => 'Output';

  @override
  String get liveMeterDescription3 => 'Live 3-electrode intensity meter';

  @override
  String get liveMeterDescription4 => 'Live 4-electrode intensity meter';

  @override
  String get startBtn => 'START';
}
