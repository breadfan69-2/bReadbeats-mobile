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
  String get audioNoSource => 'No source';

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
  String get telemetryTitle => 'TELEMETRY';

  @override
  String get carrierFreqTitle => 'CARRIER FREQ';

  @override
  String carrierFreqUnit(int value) {
    return '$value Hz';
  }

  @override
  String get pulseTitle => 'PULSE (auto)';

  @override
  String pulseUnit(String value) {
    return '$value Hz';
  }

  @override
  String get pickAudioSource => 'Pick audio source';

  @override
  String get noCapturableApps =>
      'No capturable apps found.\nOpen a music player first.';

  @override
  String get audioCaptureFailed => 'Audio capture failed — check your source.';

  @override
  String get fix => 'Fix';
}
