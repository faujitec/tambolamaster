import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tambola_master_house/services/number_meanings.dart';

class MeaningsProvider extends ChangeNotifier {
  static const _prefsKey = 'custom_number_meanings';
  final Map<int, String> _custom = {};

  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null && raw.isNotEmpty) {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _custom
        ..clear()
        ..addEntries(
          json.entries
              .map((e) => MapEntry(int.parse(e.key), (e.value ?? '').toString())),
        );
    }
    _loaded = true;
    notifyListeners();
  }

  String meaningFor(int number) {
    final custom = _custom[number];
    if (custom != null && custom.trim().isNotEmpty) return custom.trim();
    return NumberMeanings.meaningFor(number);
  }

  String defaultMeaningFor(int number) => NumberMeanings.meaningFor(number);

  Future<void> setMeaning(int number, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _custom.remove(number);
    } else {
      _custom[number] = trimmed;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> resetAll() async {
    _custom.clear();
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, String>{};
    for (final entry in _custom.entries) {
      map['${entry.key}'] = entry.value;
    }
    await prefs.setString(_prefsKey, jsonEncode(map));
  }
}

