import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:tambola_master_house/providers/meanings_provider.dart';
import 'package:tambola_master_house/providers/settings_provider.dart';
import 'package:tambola_master_house/services/tts_service.dart';

enum GamePhase { idle, running, finished }

class GameProvider extends ChangeNotifier {
  GameProvider(this._settings, this._tts, this._meanings) {
    _shuffleBag();
  }

  final SettingsProvider _settings;
  final TtsService _tts;
  final MeaningsProvider _meanings;

  final List<int> _bag = [];
  final List<int> _history = [];
  GamePhase _phase = GamePhase.idle;
  bool _autoRunning = false;
  Timer? _autoTimer;
  Timer? _autoCountdownTimer;
  DateTime? _autoNextAt;
  int _autoCountdownSeconds = 0;

  List<int> get callHistory => List.unmodifiable(_history);
  List<int> get remainingNumbers => List.unmodifiable(_bag);
  int get remainingCount => _bag.length;
  int? get currentNumber => _history.isEmpty ? null : _history.last;
  bool get autoRunning => _autoRunning;
  GamePhase get phase => _phase;
  int get autoCountdownSeconds => _autoCountdownSeconds;

  String meaningForCurrent() {
    final n = currentNumber;
    if (n == null) return '';
    return _meanings.meaningFor(n);
  }

  void _shuffleBag() {
    _bag
      ..clear()
      ..addAll(List.generate(90, (i) => i + 1))
      ..shuffle(Random());
  }

  void startGame() {
    if (_phase == GamePhase.idle || _phase == GamePhase.finished) {
      _history.clear();
      _shuffleBag();
      _phase = GamePhase.running;
      notifyListeners();
    }
  }

  Future<void> nextNumber() async {
    if (_phase == GamePhase.finished) return;
    if (_phase == GamePhase.idle) startGame();
    if (_bag.isEmpty) {
      _phase = GamePhase.finished;
      _stopAutoInternal();
      notifyListeners();
      return;
    }
    final n = _bag.removeAt(0);
    _history.add(n);
    if (_bag.isEmpty) {
      _phase = GamePhase.finished;
      _stopAutoInternal();
    }
    notifyListeners();
    if (_settings.voiceAnnouncement) {
      await _tts.speakNumberAndMeaning(n, _meanings.meaningFor(n));
    }
  }

  void resetGame() {
    _stopAutoInternal();
    _history.clear();
    _shuffleBag();
    _phase = GamePhase.idle;
    notifyListeners();
  }

  void startAuto() {
    if (_autoRunning) return;
    if (_phase == GamePhase.idle || _phase == GamePhase.finished) {
      startGame();
    }
    _autoRunning = true;
    _scheduleNextAutoCall();
    notifyListeners();
  }

  void stopAuto() {
    _stopAutoInternal();
    notifyListeners();
  }

  void _stopAutoInternal() {
    _autoTimer?.cancel();
    _autoTimer = null;
    _autoCountdownTimer?.cancel();
    _autoCountdownTimer = null;
    _autoNextAt = null;
    _autoCountdownSeconds = 0;
    _autoRunning = false;
  }

  void _scheduleNextAutoCall() {
    _autoTimer?.cancel();
    _autoCountdownTimer?.cancel();
    final seconds = _settings.autoIntervalSeconds;
    _autoNextAt = DateTime.now().add(Duration(seconds: seconds));
    _autoCountdownSeconds = seconds;
    _autoCountdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_autoRunning || _autoNextAt == null) return;
      final left = _autoNextAt!.difference(DateTime.now()).inSeconds;
      _autoCountdownSeconds = left < 0 ? 0 : left;
      notifyListeners();
    });
    _autoTimer = Timer(Duration(seconds: seconds), () async {
      if (!_autoRunning) return;
      await nextNumber();
      if (_autoRunning && _phase == GamePhase.running) {
        _scheduleNextAutoCall();
      } else {
        _stopAutoInternal();
        notifyListeners();
      }
    });
  }
}

