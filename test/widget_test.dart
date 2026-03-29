import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tambola_master_house/providers/game_provider.dart';
import 'package:tambola_master_house/providers/meanings_provider.dart';
import 'package:tambola_master_house/providers/settings_provider.dart';
import 'package:tambola_master_house/providers/ticket_provider.dart';
import 'package:tambola_master_house/screens/main_shell.dart';
import 'package:tambola_master_house/services/interstitial_controller.dart';
import 'package:tambola_master_house/services/tts_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Main shell renders', (WidgetTester tester) async {
    final settings = SettingsProvider();
    final meanings = MeaningsProvider();
    await meanings.load();
    final tts = TtsService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
          ChangeNotifierProvider<MeaningsProvider>.value(value: meanings),
          Provider<TtsService>.value(value: tts),
          ChangeNotifierProvider<GameProvider>(
            create: (_) => GameProvider(settings, tts, meanings),
          ),
          ChangeNotifierProvider(create: (_) => TicketProvider()),
          Provider<InterstitialController>(
            create: (_) => InterstitialController(),
          ),
        ],
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pump();
    expect(find.text('Tambola Master'), findsOneWidget);
  });
}
