import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  Future<void> init() async {
    await _tts.setLanguage('en-IN');
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.45);
  }

  Future<void> speakNumberAndMeaning(int number, String meaning) async {
    final message = meaning.isEmpty ? '$number' : '$number, $meaning';
    await _tts.stop();
    await _tts.speak(message);
  }
}

