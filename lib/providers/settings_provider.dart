import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  bool _voiceAnnouncement = true;
  int _autoIntervalSeconds = 5;
  bool _darkMode = false;

  bool get voiceAnnouncement => _voiceAnnouncement;
  int get autoIntervalSeconds => _autoIntervalSeconds;
  bool get darkMode => _darkMode;

  void setVoiceAnnouncement(bool value) {
    _voiceAnnouncement = value;
    notifyListeners();
  }

  void setAutoIntervalSeconds(int value) {
    _autoIntervalSeconds = value;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
  }
}

