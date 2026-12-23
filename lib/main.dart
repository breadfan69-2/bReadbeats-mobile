import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/connection_provider.dart';
import 'screens/home_screen.dart';
import 'screens/setup_wizard_screen.dart';
import 'widgets/neumorphic_tile.dart';

import 'l10n/app_localizations.dart';

final ValueNotifier<Locale> appLocaleNotifier = ValueNotifier<Locale>(
  const Locale('zh'),
);

const _localePrefsKey = 'app_locale';

/// 切换语言并保存到本地，可在任意页面调用
Future<void> setAppLocale(Locale locale) async {
  appLocaleNotifier.value = locale;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_localePrefsKey, locale.languageCode);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BreadbeatsMobileApp());
}

class BreadbeatsMobileApp extends StatefulWidget {
  const BreadbeatsMobileApp({super.key});

  @override
  State<BreadbeatsMobileApp> createState() => _BreadbeatsMobileAppState();
}

class _BreadbeatsMobileAppState extends State<BreadbeatsMobileApp>
    with WidgetsBindingObserver {
  final _provider = ConnectionProvider();
  bool? _setupComplete;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkSetupWizard();
  }

  Future<void> _checkSetupWizard() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // 读取上次保存的语言，默认保持中文
    final savedLang = prefs.getString(_localePrefsKey);
    if (savedLang != null) {
      appLocaleNotifier.value = Locale(savedLang);
    }

    if (!mounted) return;
    setState(() {
      _setupComplete = prefs.getBool(SetupWizardScreen.prefsKey) ?? false;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _provider.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      _provider.stopAudioCapture(releaseProjection: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ConnectionProvider>.value(
      value: _provider,
      child: ValueListenableBuilder<Locale>(
        valueListenable: appLocaleNotifier,
        builder: (context, locale, _) {
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF00AAFF),
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: kNeumorphicBase,
              snackBarTheme: SnackBarThemeData(
                backgroundColor: kNeumorphicLighter,
                contentTextStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: kAccentCyan.withValues(alpha: 0.25)),
                ),
                behavior: SnackBarBehavior.floating,
                elevation: 0,
              ),
            ),
            themeMode: ThemeMode.dark,
            home: _setupComplete == null
                ? const Scaffold(
                    backgroundColor: Color(0xFF1A1A2E),
                    body: Center(child: CircularProgressIndicator()),
                  )
                : _setupComplete!
                ? const HomeScreen()
                : const SetupWizardScreen(),
          );
        },
      ),
    );
  }
}
