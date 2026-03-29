import 'package:flutter/material.dart';
import 'package:tambola_master_house/core/constants/app_constants.dart';
import 'package:tambola_master_house/core/utils/ui_feedback.dart';
import 'package:tambola_master_house/screens/host_screen.dart';
import 'package:tambola_master_house/screens/meanings_screen.dart';
import 'package:tambola_master_house/screens/rules_screen.dart';
import 'package:tambola_master_house/screens/settings_screen.dart';
import 'package:tambola_master_house/screens/tickets_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  bool _settingsOpen = false;

  static const _titles = [
    AppBranding.hostTabTitle,
    'Tickets',
    'Rules',
    'Meanings',
    'Settings',
  ];

  Widget _body() {
    if (_settingsOpen) return const SettingsScreen();
    switch (_tabIndex) {
      case 0:
        return const HostScreen();
      case 1:
        return const TicketsScreen();
      case 2:
        return const RulesScreen();
      case 3:
        return const MeaningsScreen();
      default:
        return const HostScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      body: _body(),
      bottomNavigationBar: _settingsOpen
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) {
                playUiClick();
                setState(() {
                  _tabIndex = i;
                  _settingsOpen = false;
                });
              },
              backgroundColor: surface,
              indicatorColor:
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(Icons.sports_esports),
                  label: 'Host',
                ),
                NavigationDestination(
                  icon: Icon(Icons.confirmation_number_outlined),
                  selectedIcon: Icon(Icons.confirmation_number),
                  label: 'Tickets',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'Rules',
                ),
                NavigationDestination(
                  icon: Icon(Icons.translate_outlined),
                  selectedIcon: Icon(Icons.translate),
                  label: 'Meanings',
                ),
              ],
            ),
      appBar: AppBar(
        title: Text(
          _titles[_settingsOpen ? 4 : _tabIndex],
          style: const TextStyle(letterSpacing: 1.0, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_settingsOpen)
            IconButton(
              tooltip: 'Back to Host',
              onPressed: () {
                playUiClick();
                setState(() => _settingsOpen = false);
              },
              icon: const Icon(Icons.arrow_back),
            )
          else if (_tabIndex == 0)
            IconButton(
              tooltip: 'Settings',
              onPressed: () {
                playUiClick();
                setState(() => _settingsOpen = true);
              },
              icon: const Icon(Icons.settings),
            ),
        ],
      ),
    );
  }
}

