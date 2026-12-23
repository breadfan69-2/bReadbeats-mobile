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
  String get audioSource => '音源';

  @override
  String get audioRefresh => '刷新';

  @override
  String get audioRefreshAppList => '刷新应用程序列表';

  @override
  String get audioStart => '开始';

  @override
  String get audioStop => '停止';

  @override
  String get audioNoSource => '无音源';

  @override
  String get brainTitle => '智能';

  @override
  String get brainLearning => '学习';

  @override
  String get brainTempoHold => '节奏保持';

  @override
  String get brainAdaptiveLead => '自适应引导';

  @override
  String get brainHardFillGate => '音频关闭强制填充';

  @override
  String get brainOff => '关闭';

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
  String get pickAudioSource => '选择音频源';

  @override
  String get noCapturableApps => '未找到可捕获的应用。\n请先打开音乐播放器。';

  @override
  String get audioCaptureFailed => '音频捕获失败 — 请检查音源。';

  @override
  String get levelTitle => '电平';

  @override
  String get gateOpen => '门开启';

  @override
  String get gateClosed => '门关闭';

  @override
  String get selectAppToStartCapture => '请在上方选择一个应用以开始捕获。';

  @override
  String get selectedAppBlockedOrSilent => '所选应用似乎已阻塞或无声。';

  @override
  String get audioMonitoring => '监测';

  @override
  String get sensitivity => '灵敏度';

  @override
  String get bassMonitorHz => '低频监测 (Hz)';

  @override
  String get onsetSensitivityWindow => '起始灵敏度窗口';

  @override
  String get onsetSmoothing => '起始平滑';

  @override
  String get noAppsFoundRefresh => '未找到应用 — 点击刷新';

  @override
  String get selectApp => '选择应用…';

  @override
  String get selectAppToCapture => '选择要捕获的应用';

  @override
  String get audioCapture => '音频捕获';

  @override
  String get deviceAdd => '添加设备';

  @override
  String get devicePortLabel => '端口';

  @override
  String get deviceConnection => '设备连接';

  @override
  String electrodeLabels(Object electrodeLabel) {
    return '电极 $electrodeLabel (dB)';
  }

  @override
  String fwPrettyBoard(Object board, Object pretty) {
    return 'FW $pretty  •  $board';
  }

  @override
  String get enableImuSensorStreaming => '启用 IMU 传感器流传输';

  @override
  String imuSensorsDesc(Object imuCapabilityStatus, Object imuStreamingStatus) {
    return 'LSM6DSOX 设备传感器。下次会话开始时生效。 能力：$imuCapabilityStatus • 状态：$imuStreamingStatus';
  }

  @override
  String get calibrationTitle => '校准';

  @override
  String get threePhaseCalibration => '三相校准';

  @override
  String get fourPhaseCalibration => '四相校准';

  @override
  String get outputMode => '输出模式';

  @override
  String get testPattern => '测试图案';

  @override
  String speedLabel(Object value) {
    return '速度 ($value×)';
  }

  @override
  String get carrierFreqTitle => '载波频率';

  @override
  String get carrierFreqRange => '载波频率范围 (Hz)';

  @override
  String get calibrationPatternUnavailable => '音乐捕捉处于活动状态时，校准模式不可用';

  @override
  String get intensityCap => '强度上限';

  @override
  String get tauLabel => '时间常数 (μs)';

  @override
  String outputConstant(Object value) {
    return '输出级恒定值：$value Ω';
  }

  @override
  String get editing => '编辑中';

  @override
  String get playing => '播放中';

  @override
  String get patternNone => '无';

  @override
  String get patternCircleCW => '圆形（顺时针）';

  @override
  String get patternCircleCCW => '圆形（逆时针）';

  @override
  String get pattern1234 => '1→2→3→4';

  @override
  String get pattern4321 => '4→3→2→1';

  @override
  String get manualModeTitle => '手动模式';

  @override
  String get playBtn => '播放';

  @override
  String get stopBtn => '停止';

  @override
  String get intensityLabel => '强度';

  @override
  String get axisLabel => '轴';

  @override
  String get telemetryTitle => '遥测';

  @override
  String get overview => '概览';

  @override
  String get signalCurrent => '信号 + 电流';

  @override
  String get systemBattery => '系统/电池';

  @override
  String get notifications => '通知';

  @override
  String get rateLabel => '采样率';

  @override
  String get depthLabel => '深度';

  @override
  String get categoriesSeen => '已见类别';

  @override
  String get lastCategory => '最后类别';

  @override
  String get hdlcDropped => 'HDLC 丢帧';

  @override
  String get actualPulse => '实际脉冲';

  @override
  String get vDrive => 'V 驱动';

  @override
  String get transformerUtil => '变压器利用率';

  @override
  String get voltageUtil => '电压利用率';

  @override
  String get outputPower => '输出功率';

  @override
  String get rmsLabel => 'RMS';

  @override
  String get peakLabel => '峰值';

  @override
  String get systemVariant => '系统版本';

  @override
  String get stm32Temp => 'STM32 温度';

  @override
  String get batteryLabel => '电池';

  @override
  String get deviceVolume => '设备音量';

  @override
  String get pressureLabel => '压力';

  @override
  String get beatIntelligenceTitle => '节拍智能';

  @override
  String get audioInterpretation => '音频解析';

  @override
  String get tempoHold => '节奏保持';

  @override
  String get tempoHoldDesc => '节奏锁定释放后保持最后的 BPM';

  @override
  String get adaptiveLead => '自适应引导';

  @override
  String get adaptiveLeadDesc => '根据弱拍误差自动校正相位时序';

  @override
  String get hardFillGate => '硬填充门';

  @override
  String get hardFillGateDesc => '音频门关闭时强制填充/蠕动';

  @override
  String get energyResponse => '能量响应';

  @override
  String get latencyOffset => '延迟偏移 (ms)';

  @override
  String get mlIntelligence => 'ML 智能';

  @override
  String get intelligenceLayer => '智能层';

  @override
  String get intelligenceDesc => 'ML 引导的节拍轨道速度提示';

  @override
  String get intelligenceInfluence => '智能影响';

  @override
  String get leadCorrectionSpeed => '引导校正速度';

  @override
  String get waveformTitle => '波形';

  @override
  String get carrierFreqLabel => '载波频率 (Hz)';

  @override
  String get autoMode => '自动（音乐）';

  @override
  String get manualModeText => '手动';

  @override
  String get pulseFreqLabel => '脉冲频率 (Hz)';

  @override
  String get pulseRangeLabel => '脉冲范围 (Hz)';

  @override
  String get pulseWidthLabel => '脉冲宽度 (周期)';

  @override
  String get pulseRiseTimeLabel => '脉冲上升时间 (周期)';

  @override
  String get pulseIntervalRandom => '脉冲间隔随机 (%)';

  @override
  String bassInfo(Object value) {
    return '低频：$value Hz';
  }

  @override
  String get pulseFreq => '脉冲频率';

  @override
  String get pulseTitle => '脉冲 (auto)';

  @override
  String pulseInfo(Object value) {
    return '脉冲 → $value Hz';
  }

  @override
  String rangeInfo(Object max, Object min) {
    return '范围：$min – $max Hz\n(在校准中调整范围)';
  }

  @override
  String get securityWarning => '网络安全警告';

  @override
  String get networkSecurityDesc =>
      '本应用通过未加密的 WiFi 与您的 FOC-Stim 设备通信。\n请勿在公共或共享网络中使用。\n\n同一网络上的攻击者可能拦截或注入设备命令。';

  @override
  String get enterIpInfo =>
      '输入您的 FOC-Stim 设备的 IP 地址。\n您可以在设备的 WiFi 设置中找到它。保存的设备可以在此处重复使用，无需重新输入端点。';

  @override
  String get savedDevices => '已保存设备';

  @override
  String get noSavedDevices => '暂无已保存设备。请使用\"添加设备\"在设置过程中保存多个端点。';

  @override
  String get selectedDeviceAdd => '已选择';

  @override
  String get editingLabel => '编辑中';

  @override
  String get testConnectionBtn => '测试连接';

  @override
  String get disconnectBtn => '断开连接';

  @override
  String get threePhase => '三相';

  @override
  String get fourPhase => '四相';

  @override
  String get connectionDisconnected => '已断开';

  @override
  String get connectionConnecting => '正在连接...';

  @override
  String get connectionConnected => '已连接';

  @override
  String get connectionError => '错误';

  @override
  String get refreshBtn => '刷新';

  @override
  String get hostHistoryPlaceholder => '尝试常见主机如 192.168.1.x 或您设备的 IP';

  @override
  String get language => '语言';

  @override
  String get english => 'English';

  @override
  String get chinese => '中文';

  @override
  String get stimPatternTitle => '刺激模式';

  @override
  String get muteWarningTitle => '已被 FOC 设备静音 - 长按旋钮恢复';

  @override
  String get outputModeLabel => '输出模式';

  @override
  String get stimModeLabel => '刺激模式';

  @override
  String get beatMode => '节拍';

  @override
  String get onsetMode => '起始点';

  @override
  String get fourPhaseRadiusContrast => '4P 半径对比度';

  @override
  String get fourPhaseSpeedSpread => '4P 速度扩散';

  @override
  String get electrodeCurvesTitle => '四相电极曲线';

  @override
  String get electrodeCurvesDesc => '为节拍轨道设置的每电极响应整形预设。';

  @override
  String get curveLinear => '线性';

  @override
  String get curveEase => '缓动';

  @override
  String get curveBell => '钟形';

  @override
  String get onsetBandMappingTitle => '起始点频段映射';

  @override
  String get onsetBandMappingDesc => '为每个电极选择 1-3 个频率段。';

  @override
  String get bandSubBass => '次低频';

  @override
  String get bandBass => '低频';

  @override
  String get bandLowMid => '低中频';

  @override
  String get bandMid => '中频';

  @override
  String get bandUpperMid => '高中频';

  @override
  String get bandPresence => '高频';

  @override
  String get bandBrilliance => '极高频';

  @override
  String get showElectrodeBarsTitle => '在图块上显示电极条';

  @override
  String get showElectrodeBarsDesc => '主屏幕会话图块上的迷你强度条';

  @override
  String get outputSectionLabel => '输出';

  @override
  String get liveMeterDescription3 => '实时三电极强度表';

  @override
  String get liveMeterDescription4 => '实时四电极强度表';

  @override
  String get startBtn => '开始';
}
