import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tambola_master_house/core/constants/app_constants.dart';
import 'package:tambola_master_house/core/theme/neumorphic_theme.dart';
import 'package:tambola_master_house/providers/game_provider.dart';
import 'package:tambola_master_house/providers/meanings_provider.dart';
import 'package:tambola_master_house/providers/settings_provider.dart';
import 'package:tambola_master_house/providers/ticket_provider.dart';
import 'package:tambola_master_house/screens/main_shell.dart';
import 'package:tambola_master_house/services/ad_service.dart';
import 'package:tambola_master_house/services/interstitial_controller.dart';
import 'package:tambola_master_house/services/tts_service.dart';

/// Root provider tree: explicit nesting (same order as [MultiProvider] / [Nested])
/// and no [context.read] inside sibling [create] callbacks.
Widget _rootProviders({
  required SettingsProvider settings,
  required MeaningsProvider meanings,
  required TtsService tts,
}) {
  return ChangeNotifierProvider<SettingsProvider>.value(
    value: settings,
    child: ChangeNotifierProvider<MeaningsProvider>.value(
      value: meanings,
      child: Provider<TtsService>.value(
        value: tts,
        child: ChangeNotifierProvider<GameProvider>(
          create: (_) => GameProvider(settings, tts, meanings),
          child: ChangeNotifierProvider<TicketProvider>(
            create: (_) => TicketProvider(),
            child: Provider<InterstitialController>(
              create: (_) {
                final c = InterstitialController();
                c.preload();
                return c;
              },
              child: const TambolaApp(),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  await AdService.instance.initialize();
  final tts = TtsService();
  await tts.init();

  final settings = SettingsProvider();
  final meanings = MeaningsProvider();
  await meanings.load();

  runApp(_rootProviders(settings: settings, meanings: meanings, tts: tts));
}

class TambolaApp extends StatelessWidget {
  const TambolaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: AppBranding.displayName,
      debugShowCheckedModeBanner: false,
      // Prevent accidental debug overlays in builds.
      showPerformanceOverlay: false,
      checkerboardOffscreenLayers: false,
      checkerboardRasterCacheImages: false,
      theme: buildNeumorphicTheme(isDark: false),
      darkTheme: buildNeumorphicTheme(isDark: true),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainShell(),
    );
  }
}
