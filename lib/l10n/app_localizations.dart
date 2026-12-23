import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'bReadbeats'**
  String get appTitle;

  /// No description provided for @audioTitle.
  ///
  /// In en, this message translates to:
  /// **'AUDIO'**
  String get audioTitle;

  /// No description provided for @audioSource.
  ///
  /// In en, this message translates to:
  /// **'SOURCE'**
  String get audioSource;

  /// No description provided for @audioRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get audioRefresh;

  /// No description provided for @audioRefreshAppList.
  ///
  /// In en, this message translates to:
  /// **'Refresh app list'**
  String get audioRefreshAppList;

  /// No description provided for @audioStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get audioStart;

  /// No description provided for @audioStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get audioStop;

  /// No description provided for @audioNoSource.
  ///
  /// In en, this message translates to:
  /// **'No source'**
  String get audioNoSource;

  /// No description provided for @brainTitle.
  ///
  /// In en, this message translates to:
  /// **'BRAIN'**
  String get brainTitle;

  /// No description provided for @brainLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get brainLearning;

  /// No description provided for @brainTempoHold.
  ///
  /// In en, this message translates to:
  /// **'Tempo Hold'**
  String get brainTempoHold;

  /// No description provided for @brainAdaptiveLead.
  ///
  /// In en, this message translates to:
  /// **'Adaptive Lead'**
  String get brainAdaptiveLead;

  /// No description provided for @brainHardFillGate.
  ///
  /// In en, this message translates to:
  /// **'Hard Fill Gate'**
  String get brainHardFillGate;

  /// No description provided for @brainOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get brainOff;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'DEVICE'**
  String get deviceTitle;

  /// No description provided for @deviceDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get deviceDisconnected;

  /// No description provided for @deviceConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get deviceConnecting;

  /// No description provided for @deviceConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get deviceConnected;

  /// No description provided for @deviceError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get deviceError;

  /// No description provided for @pickAudioSource.
  ///
  /// In en, this message translates to:
  /// **'Pick audio source'**
  String get pickAudioSource;

  /// No description provided for @noCapturableApps.
  ///
  /// In en, this message translates to:
  /// **'No capturable apps found.\nOpen a music player first.'**
  String get noCapturableApps;

  /// No description provided for @audioCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio capture failed — check your source.'**
  String get audioCaptureFailed;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'LEVEL'**
  String get levelTitle;

  /// No description provided for @gateOpen.
  ///
  /// In en, this message translates to:
  /// **'Gate open'**
  String get gateOpen;

  /// No description provided for @gateClosed.
  ///
  /// In en, this message translates to:
  /// **'Gate closed'**
  String get gateClosed;

  /// No description provided for @selectAppToStartCapture.
  ///
  /// In en, this message translates to:
  /// **'Select an app above to start capture.'**
  String get selectAppToStartCapture;

  /// No description provided for @selectedAppBlockedOrSilent.
  ///
  /// In en, this message translates to:
  /// **'Selected app appears blocked or silent.'**
  String get selectedAppBlockedOrSilent;

  /// No description provided for @audioMonitoring.
  ///
  /// In en, this message translates to:
  /// **'MONITORING'**
  String get audioMonitoring;

  /// No description provided for @sensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get sensitivity;

  /// No description provided for @bassMonitorHz.
  ///
  /// In en, this message translates to:
  /// **'Bass Monitor (Hz)'**
  String get bassMonitorHz;

  /// No description provided for @onsetSensitivityWindow.
  ///
  /// In en, this message translates to:
  /// **'Onset Sensitivity Window'**
  String get onsetSensitivityWindow;

  /// No description provided for @onsetSmoothing.
  ///
  /// In en, this message translates to:
  /// **'Onset Smoothing'**
  String get onsetSmoothing;

  /// No description provided for @noAppsFoundRefresh.
  ///
  /// In en, this message translates to:
  /// **'No apps found — tap refresh'**
  String get noAppsFoundRefresh;

  /// No description provided for @selectApp.
  ///
  /// In en, this message translates to:
  /// **'Select app…'**
  String get selectApp;

  /// No description provided for @selectAppToCapture.
  ///
  /// In en, this message translates to:
  /// **'SELECT APP TO CAPTURE'**
  String get selectAppToCapture;

  /// No description provided for @audioCapture.
  ///
  /// In en, this message translates to:
  /// **'Audio Capture'**
  String get audioCapture;

  /// No description provided for @deviceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get deviceAdd;

  /// No description provided for @devicePortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get devicePortLabel;

  /// No description provided for @deviceConnection.
  ///
  /// In en, this message translates to:
  /// **'Device Connection'**
  String get deviceConnection;

  /// No description provided for @electrodeLabels.
  ///
  /// In en, this message translates to:
  /// **'Electrode {electrodeLabel} (dB)'**
  String electrodeLabels(Object electrodeLabel);

  /// No description provided for @fwPrettyBoard.
  ///
  /// In en, this message translates to:
  /// **'FW {pretty}  •  {board}'**
  String fwPrettyBoard(Object board, Object pretty);

  /// No description provided for @enableImuSensorStreaming.
  ///
  /// In en, this message translates to:
  /// **'Enable IMU sensor streaming'**
  String get enableImuSensorStreaming;

  /// No description provided for @imuSensorsDesc.
  ///
  /// In en, this message translates to:
  /// **'LSM6DSOX on-device sensors. Applies on next session start. Capability: {imuCapabilityStatus} • Status: {imuStreamingStatus}'**
  String imuSensorsDesc(Object imuCapabilityStatus, Object imuStreamingStatus);

  /// No description provided for @calibrationTitle.
  ///
  /// In en, this message translates to:
  /// **'CALIBRATION'**
  String get calibrationTitle;

  /// No description provided for @threePhaseCalibration.
  ///
  /// In en, this message translates to:
  /// **'3-Phase Calibration'**
  String get threePhaseCalibration;

  /// No description provided for @fourPhaseCalibration.
  ///
  /// In en, this message translates to:
  /// **'4-Phase Calibration'**
  String get fourPhaseCalibration;

  /// No description provided for @outputMode.
  ///
  /// In en, this message translates to:
  /// **'Output Mode'**
  String get outputMode;

  /// No description provided for @testPattern.
  ///
  /// In en, this message translates to:
  /// **'Test Pattern'**
  String get testPattern;

  /// No description provided for @speedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed ({value}×)'**
  String speedLabel(Object value);

  /// No description provided for @carrierFreqTitle.
  ///
  /// In en, this message translates to:
  /// **'CARRIER FREQ'**
  String get carrierFreqTitle;

  /// No description provided for @carrierFreqRange.
  ///
  /// In en, this message translates to:
  /// **'Carrier Freq Range (Hz)'**
  String get carrierFreqRange;

  /// No description provided for @calibrationPatternUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Calibration pattern unavailable while music capture is active'**
  String get calibrationPatternUnavailable;

  /// No description provided for @intensityCap.
  ///
  /// In en, this message translates to:
  /// **'Intensity Cap'**
  String get intensityCap;

  /// No description provided for @tauLabel.
  ///
  /// In en, this message translates to:
  /// **'Tau (μs)'**
  String get tauLabel;

  /// No description provided for @outputConstant.
  ///
  /// In en, this message translates to:
  /// **'Output stage constant: {value} Ω'**
  String outputConstant(Object value);

  /// No description provided for @editing.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get editing;

  /// No description provided for @playing.
  ///
  /// In en, this message translates to:
  /// **'PLAYING'**
  String get playing;

  /// No description provided for @patternNone.
  ///
  /// In en, this message translates to:
  /// **'PATTERN'**
  String get patternNone;

  /// No description provided for @patternCircleCW.
  ///
  /// In en, this message translates to:
  /// **'Circle (CW)'**
  String get patternCircleCW;

  /// No description provided for @patternCircleCCW.
  ///
  /// In en, this message translates to:
  /// **'Circle (CCW)'**
  String get patternCircleCCW;

  /// No description provided for @pattern1234.
  ///
  /// In en, this message translates to:
  /// **'1→2→3→4'**
  String get pattern1234;

  /// No description provided for @pattern4321.
  ///
  /// In en, this message translates to:
  /// **'4→3→2→1'**
  String get pattern4321;

  /// No description provided for @manualModeTitle.
  ///
  /// In en, this message translates to:
  /// **'MANUAL MODE'**
  String get manualModeTitle;

  /// No description provided for @playBtn.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playBtn;

  /// No description provided for @stopBtn.
  ///
  /// In en, this message translates to:
  /// **'STOP'**
  String get stopBtn;

  /// No description provided for @intensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get intensityLabel;

  /// No description provided for @axisLabel.
  ///
  /// In en, this message translates to:
  /// **'Axis'**
  String get axisLabel;

  /// No description provided for @telemetryTitle.
  ///
  /// In en, this message translates to:
  /// **'TELEMETRY'**
  String get telemetryTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get overview;

  /// No description provided for @signalCurrent.
  ///
  /// In en, this message translates to:
  /// **'SIGNAL + CURRENT'**
  String get signalCurrent;

  /// No description provided for @systemBattery.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM / BATTERY'**
  String get systemBattery;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @rateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateLabel;

  /// No description provided for @depthLabel.
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get depthLabel;

  /// No description provided for @categoriesSeen.
  ///
  /// In en, this message translates to:
  /// **'Categories Seen'**
  String get categoriesSeen;

  /// No description provided for @lastCategory.
  ///
  /// In en, this message translates to:
  /// **'Last Category'**
  String get lastCategory;

  /// No description provided for @hdlcDropped.
  ///
  /// In en, this message translates to:
  /// **'HDLC Dropped'**
  String get hdlcDropped;

  /// No description provided for @actualPulse.
  ///
  /// In en, this message translates to:
  /// **'Actual Pulse'**
  String get actualPulse;

  /// No description provided for @vDrive.
  ///
  /// In en, this message translates to:
  /// **'V Drive'**
  String get vDrive;

  /// No description provided for @transformerUtil.
  ///
  /// In en, this message translates to:
  /// **'Transformer Util.'**
  String get transformerUtil;

  /// No description provided for @voltageUtil.
  ///
  /// In en, this message translates to:
  /// **'Voltage Util.'**
  String get voltageUtil;

  /// No description provided for @outputPower.
  ///
  /// In en, this message translates to:
  /// **'Output Power'**
  String get outputPower;

  /// No description provided for @rmsLabel.
  ///
  /// In en, this message translates to:
  /// **'RMS'**
  String get rmsLabel;

  /// No description provided for @peakLabel.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peakLabel;

  /// No description provided for @systemVariant.
  ///
  /// In en, this message translates to:
  /// **'System Variant'**
  String get systemVariant;

  /// No description provided for @stm32Temp.
  ///
  /// In en, this message translates to:
  /// **'STM32 Temp'**
  String get stm32Temp;

  /// No description provided for @batteryLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get batteryLabel;

  /// No description provided for @deviceVolume.
  ///
  /// In en, this message translates to:
  /// **'Device Volume'**
  String get deviceVolume;

  /// No description provided for @pressureLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get pressureLabel;

  /// No description provided for @beatIntelligenceTitle.
  ///
  /// In en, this message translates to:
  /// **'BEAT INTELLIGENCE'**
  String get beatIntelligenceTitle;

  /// No description provided for @audioInterpretation.
  ///
  /// In en, this message translates to:
  /// **'AUDIO INTERPRETATION'**
  String get audioInterpretation;

  /// No description provided for @tempoHold.
  ///
  /// In en, this message translates to:
  /// **'Tempo Hold'**
  String get tempoHold;

  /// No description provided for @tempoHoldDesc.
  ///
  /// In en, this message translates to:
  /// **'Coast on last BPM when tempo lock drops'**
  String get tempoHoldDesc;

  /// No description provided for @adaptiveLead.
  ///
  /// In en, this message translates to:
  /// **'Adaptive Lead'**
  String get adaptiveLead;

  /// No description provided for @adaptiveLeadDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-correct phase timing from downbeat error'**
  String get adaptiveLeadDesc;

  /// No description provided for @hardFillGate.
  ///
  /// In en, this message translates to:
  /// **'Hard Fill Gate'**
  String get hardFillGate;

  /// No description provided for @hardFillGateDesc.
  ///
  /// In en, this message translates to:
  /// **'Force fill/creep while the audio gate is closed'**
  String get hardFillGateDesc;

  /// No description provided for @energyResponse.
  ///
  /// In en, this message translates to:
  /// **'Energy Response'**
  String get energyResponse;

  /// No description provided for @latencyOffset.
  ///
  /// In en, this message translates to:
  /// **'Latency Offset (ms)'**
  String get latencyOffset;

  /// No description provided for @mlIntelligence.
  ///
  /// In en, this message translates to:
  /// **'ML INTELLIGENCE'**
  String get mlIntelligence;

  /// No description provided for @intelligenceLayer.
  ///
  /// In en, this message translates to:
  /// **'Intelligence Layer'**
  String get intelligenceLayer;

  /// No description provided for @intelligenceDesc.
  ///
  /// In en, this message translates to:
  /// **'ML-guided cadence hints for beat orbit speed'**
  String get intelligenceDesc;

  /// No description provided for @intelligenceInfluence.
  ///
  /// In en, this message translates to:
  /// **'Intelligence Influence'**
  String get intelligenceInfluence;

  /// No description provided for @leadCorrectionSpeed.
  ///
  /// In en, this message translates to:
  /// **'Lead Correction Speed'**
  String get leadCorrectionSpeed;

  /// No description provided for @waveformTitle.
  ///
  /// In en, this message translates to:
  /// **'WAVEFORM'**
  String get waveformTitle;

  /// No description provided for @carrierFreqLabel.
  ///
  /// In en, this message translates to:
  /// **'Carrier Frequency (Hz)'**
  String get carrierFreqLabel;

  /// No description provided for @autoMode.
  ///
  /// In en, this message translates to:
  /// **'Auto (music)'**
  String get autoMode;

  /// No description provided for @manualModeText.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manualModeText;

  /// No description provided for @pulseFreqLabel.
  ///
  /// In en, this message translates to:
  /// **'Pulse Frequency (Hz)'**
  String get pulseFreqLabel;

  /// No description provided for @pulseRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pulse Range (Hz)'**
  String get pulseRangeLabel;

  /// No description provided for @pulseWidthLabel.
  ///
  /// In en, this message translates to:
  /// **'Pulse Width (cycles)'**
  String get pulseWidthLabel;

  /// No description provided for @pulseRiseTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pulse Rise Time (cycles)'**
  String get pulseRiseTimeLabel;

  /// No description provided for @pulseIntervalRandom.
  ///
  /// In en, this message translates to:
  /// **'Pulse Interval Random (%)'**
  String get pulseIntervalRandom;

  /// No description provided for @bassInfo.
  ///
  /// In en, this message translates to:
  /// **'Bass: {value} Hz'**
  String bassInfo(Object value);

  /// No description provided for @pulseFreq.
  ///
  /// In en, this message translates to:
  /// **'PULSE FREQ'**
  String get pulseFreq;

  /// No description provided for @pulseTitle.
  ///
  /// In en, this message translates to:
  /// **'PULSE (auto)'**
  String get pulseTitle;

  /// No description provided for @pulseInfo.
  ///
  /// In en, this message translates to:
  /// **'Pulse → {value} Hz'**
  String pulseInfo(Object value);

  /// No description provided for @rangeInfo.
  ///
  /// In en, this message translates to:
  /// **'Range: {min} – {max} Hz\n(Adjust range in Calibration)'**
  String rangeInfo(Object max, Object min);

  /// No description provided for @securityWarning.
  ///
  /// In en, this message translates to:
  /// **'Network Security Warning'**
  String get securityWarning;

  /// No description provided for @networkSecurityDesc.
  ///
  /// In en, this message translates to:
  /// **'This app communicates with your FOC-Stim device over unencrypted WiFi. Do not use on public or shared networks.\n\nAn attacker on the same network could intercept or inject device commands.'**
  String get networkSecurityDesc;

  /// No description provided for @enterIpInfo.
  ///
  /// In en, this message translates to:
  /// **'Enter the IP address of your FOC-Stim device. You can find it in the device\'s WiFi settings. Saved devices can be reused here without retyping the endpoint.'**
  String get enterIpInfo;

  /// No description provided for @savedDevices.
  ///
  /// In en, this message translates to:
  /// **'Saved Devices'**
  String get savedDevices;

  /// No description provided for @noSavedDevices.
  ///
  /// In en, this message translates to:
  /// **'No saved devices yet. Use Add Device to save more than one endpoint during setup.'**
  String get noSavedDevices;

  /// No description provided for @selectedDeviceAdd.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedDeviceAdd;

  /// No description provided for @editingLabel.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get editingLabel;

  /// No description provided for @testConnectionBtn.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnectionBtn;

  /// No description provided for @disconnectBtn.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectBtn;

  /// No description provided for @threePhase.
  ///
  /// In en, this message translates to:
  /// **'3-Phase'**
  String get threePhase;

  /// No description provided for @fourPhase.
  ///
  /// In en, this message translates to:
  /// **'4-Phase'**
  String get fourPhase;

  /// No description provided for @connectionDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get connectionDisconnected;

  /// No description provided for @connectionConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connectionConnecting;

  /// No description provided for @connectionConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionConnected;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get connectionError;

  /// No description provided for @refreshBtn.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshBtn;

  /// No description provided for @hostHistoryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Try common hosts like 192.168.1.x or your device\'s IP'**
  String get hostHistoryPlaceholder;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get chinese;

  /// No description provided for @stimPatternTitle.
  ///
  /// In en, this message translates to:
  /// **'Stim Pattern'**
  String get stimPatternTitle;

  /// No description provided for @muteWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Muted By FOC Device - Long Press Knob to Resume'**
  String get muteWarningTitle;

  /// No description provided for @outputModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Output Mode'**
  String get outputModeLabel;

  /// No description provided for @stimModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Stim Mode'**
  String get stimModeLabel;

  /// No description provided for @beatMode.
  ///
  /// In en, this message translates to:
  /// **'Beat'**
  String get beatMode;

  /// No description provided for @onsetMode.
  ///
  /// In en, this message translates to:
  /// **'Onset'**
  String get onsetMode;

  /// No description provided for @fourPhaseRadiusContrast.
  ///
  /// In en, this message translates to:
  /// **'4P Radius Contrast'**
  String get fourPhaseRadiusContrast;

  /// No description provided for @fourPhaseSpeedSpread.
  ///
  /// In en, this message translates to:
  /// **'4P Speed Spread'**
  String get fourPhaseSpeedSpread;

  /// No description provided for @electrodeCurvesTitle.
  ///
  /// In en, this message translates to:
  /// **'4P Electrode Curves'**
  String get electrodeCurvesTitle;

  /// No description provided for @electrodeCurvesDesc.
  ///
  /// In en, this message translates to:
  /// **'Per-electrode response shaping presets for beat orbit.'**
  String get electrodeCurvesDesc;

  /// No description provided for @curveLinear.
  ///
  /// In en, this message translates to:
  /// **'Linear'**
  String get curveLinear;

  /// No description provided for @curveEase.
  ///
  /// In en, this message translates to:
  /// **'Ease'**
  String get curveEase;

  /// No description provided for @curveBell.
  ///
  /// In en, this message translates to:
  /// **'Bell'**
  String get curveBell;

  /// No description provided for @onsetBandMappingTitle.
  ///
  /// In en, this message translates to:
  /// **'Onset Band Mapping'**
  String get onsetBandMappingTitle;

  /// No description provided for @onsetBandMappingDesc.
  ///
  /// In en, this message translates to:
  /// **'Select 1–3 frequency bands per electrode.'**
  String get onsetBandMappingDesc;

  /// No description provided for @bandSubBass.
  ///
  /// In en, this message translates to:
  /// **'Sub'**
  String get bandSubBass;

  /// No description provided for @bandBass.
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get bandBass;

  /// No description provided for @bandLowMid.
  ///
  /// In en, this message translates to:
  /// **'Lo-Mid'**
  String get bandLowMid;

  /// No description provided for @bandMid.
  ///
  /// In en, this message translates to:
  /// **'Mid'**
  String get bandMid;

  /// No description provided for @bandUpperMid.
  ///
  /// In en, this message translates to:
  /// **'Hi-Mid'**
  String get bandUpperMid;

  /// No description provided for @bandPresence.
  ///
  /// In en, this message translates to:
  /// **'Presence'**
  String get bandPresence;

  /// No description provided for @bandBrilliance.
  ///
  /// In en, this message translates to:
  /// **'Brilliance'**
  String get bandBrilliance;

  /// No description provided for @showElectrodeBarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Show electrode bars on tile'**
  String get showElectrodeBarsTitle;

  /// No description provided for @showElectrodeBarsDesc.
  ///
  /// In en, this message translates to:
  /// **'Mini intensity bars on the home screen session tile'**
  String get showElectrodeBarsDesc;

  /// No description provided for @outputSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get outputSectionLabel;

  /// No description provided for @liveMeterDescription3.
  ///
  /// In en, this message translates to:
  /// **'Live 3-electrode intensity meter'**
  String get liveMeterDescription3;

  /// No description provided for @liveMeterDescription4.
  ///
  /// In en, this message translates to:
  /// **'Live 4-electrode intensity meter'**
  String get liveMeterDescription4;

  /// No description provided for @startBtn.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get startBtn;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
