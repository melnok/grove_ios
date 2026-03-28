import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playCoin() async {
    try {
      await _player.play(AssetSource('sounds/coin.mp3'));
    } catch (_) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> playTap() async {
    try {
      await _player.play(AssetSource('sounds/tap.mp3'));
    } catch (_) {
      HapticFeedback.lightImpact();
    }
  }

  void dispose() {
    _player.dispose();
  }
}
