import 'package:flutter/foundation.dart';

/// Holds user preferences for voice, romaji display and playback speed
class AppSettings extends ChangeNotifier {
  String _voiceName = 'ja-JP-NanamiNeural'; // female default
  bool _showRomaji = true;
  double _speed = 1.0; // 0.8 slow, 1.0 normal, 1.2 fast

  String get voiceName => _voiceName;
  bool get showRomaji => _showRomaji;
  double get speed => _speed;

  void setVoice(String voice) {
    if (voice == _voiceName) return;
    _voiceName = voice;
    notifyListeners();
  }

  void toggleRomaji(bool value) {
    if (value == _showRomaji) return;
    _showRomaji = value;
    notifyListeners();
  }

  void setSpeed(double value) {
    if (value == _speed) return;
    _speed = value;
    notifyListeners();
  }
}


