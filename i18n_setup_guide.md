# bREadbeats Mobile 国际化设置指南

## 概述

本项目已配置 Flutter 国际化 (i18n) 框架，支持中文和英文两种语言。用户可以在 app 内切换语言。

## 已完成的工作

### 1. 资源包创建
- ✅ `lib/l10n/app_zh.arb` - 中文翻译资源
- ✅ `lib/l10n/app_en.arb` - 英文翻译资源  
- ✅ `lib/l10n/app_localizations.dart` - 本地化辅助类
- ✅ `lib/core/i18n_wrapper.dart` - I18n 简化 API

### 2. 主应用国际化配置
- ✅ `lib/main.dart` - 添加了语言初始化、支持的语言列表和切换 UI

## 使用步骤

### Step 1: 安装依赖

在命令行中运行：

```bash
flutter pub get
```

这会自动安装 flutter_intl 包。

### Step 2: 生成国际化代码

运行以下命令生成本地化代码：

```bash
flutter gen-l10n
```

生成的文件会位于 `build/l10n/` 目录中。

### Step 3: 编译和运行应用

```bash
flutter run
```

## 在代码中使用国际化

### 方法一：使用 I18n 类（推荐）

```dart
import 'package:breadbeats_mobile/core/i18n_wrapper.dart';

// 获取翻译文本
String title = I18n.t('setup_step_0_title');

// 格式化带有占位符的文本
String speedText = I18n.format(I18n.t('setup_step_2_speed'), [speedValue.toStringAsFixed(2)]);
```

### 方法二：使用 LocalizationHelper（底层 API）

```dart
import 'package:breadbeats_mobile/core/localization_helper.dart';

String text = LocalizationHelper.getText('key');
```

## 需要汉化的文件列表

按优先级排序，建议逐个修改：

1. **lib/screens/home_screen.dart** - 主界面文本
   - "Pick audio source" → I18n.t('status_pick_audio_source')
   - "No capturable apps found" → I18n.t('status_no_capturable_apps')
   - "Audio capture failed" → I18n.t('status_audio_capture_failed')
   - "Fix" → I18n.t('status_fix')

2. **lib/screens/audio_screen.dart** - 音频界面文本
   - "SOURCE", "LEVEL", "MONITORING" 等标签
   - "Start", "Stop", "Refresh" 按钮
   - "Sensitivity", "Bass Monitor (Hz)" 等设置项

3. **lib/widgets/shared_widgets.dart** - 共享组件文本
   - StatusChip 中的连接状态文本
   - HostHistoryTextField 的占位符

4. **lib/screens/device_screen.dart** - 设备设置界面

5. **lib/screens/calibration_screen.dart** - 校准界面

6. **lib/screens/manual_mode_screen.dart** - 手动模式界面

7. **lib/screens/telemetry_screen.dart** - 遥测数据界面

8. **lib/screens/beat_intelligence_screen.dart** - 节拍智能界面

9. **lib/screens/waveform_screen.dart** - 波形界面

10. **lib/screens/stim_pattern_screen.dart** - 刺激图案界面

## 语言切换功能

用户可以在 app 右上角点击语言图标切换语言：
- 🇬🇧 English
- 🇨🇳 中文

选择后会自动保存设置并刷新 UI。

## 添加新语言

1. 在 `assets/l10n/` 目录下创建新的 JSON 文件（如 `ja.json`）
2. 格式参照现有的 zh.json 和 en.json
3. 在 `lib/core/localization_helper.dart` 中添加新语言的代码
4. 在 `main.dart` 的 `supportedLocales` 中添加新语言

## 翻译键命名规范

- 使用小写字母和下划线：`setup_step_0_title`
- 避免特殊字符
- 保持语义清晰，易于理解

## 测试国际化

1. 切换到英文：点击设置图标 → English
2. 切换回中文：点击设置图标 → 中文  
3. 检查所有界面文本是否正确显示

## 常见问题

**Q: 为什么有些文本没有翻译？**
A: 需要在对应的 JSON 文件中添加翻译键，或者在代码中将硬编码的英文替换为 `I18n.t('key')`。

**Q: 切换语言后 UI 不刷新怎么办？**
A: 确保使用了 `LocalizationHelper.saveLocale()` 来保存设置，并且 UI 组件重新构建。

**Q: 如何添加格式化文本？**
A: 使用 `I18n.format(text, [args])` 方法，例如：
```dart
'I18n.t('setup_step_2_speed'), speedValue.toStringAsFixed(2)]);
```

## 下一步操作

1. 运行 `flutter pub get`
2. 运行 `flutter gen-l10n`
3. 开始修改各个文件中的硬编码文本为 I18n.t() 调用
4. 测试语言切换功能
