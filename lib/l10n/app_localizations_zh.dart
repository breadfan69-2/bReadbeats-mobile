// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'bReadbeats';

  @override
  String get audioTitle => '音频';

  @override
  String get audioNoSource => '无音源';

  @override
  String get deviceTitle => '设备';

  @override
  String get deviceDisconnected => '未连接';

  @override
  String get deviceConnecting => '连接中...';

  @override
  String get deviceConnected => '已连接';

  @override
  String get deviceError => '错误';

  @override
  String get brainTitle => '脑波';

  @override
  String get brainLearning => '学习';

  @override
  String get brainTempoHold => '节奏保持';

  @override
  String get brainAdaptiveLead => '自适应引导';

  @override
  String get brainHardFillGate => '硬填充门';

  @override
  String get brainOff => '关闭';

  @override
  String get telemetryTitle => '遥测';

  @override
  String get carrierFreqTitle => '载波频率';

  @override
  String carrierFreqUnit(int value) {
    return '$value 赫兹';
  }

  @override
  String get pulseTitle => '脉冲（自动）';

  @override
  String pulseUnit(String value) {
    return '$value 赫兹';
  }

  @override
  String get pickAudioSource => '选择音频源';

  @override
  String get noCapturableApps => '未找到可捕获的应用。\n请先打开音乐播放器。';

  @override
  String get audioCaptureFailed => '音频捕获失败 — 请检查音源。';

  @override
  String get fix => '修复';
}
