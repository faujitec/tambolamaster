import 'package:flutter/services.dart';

/// Light tap feedback used by [NeuButton] and interactive chrome (tabs, settings).
void playUiClick() {
  SystemSound.play(SystemSoundType.click);
  HapticFeedback.selectionClick();
}
