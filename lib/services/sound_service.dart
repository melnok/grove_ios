import 'package:flutter/services.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();
  Future<void> playCoin() async => HapticFeedback.mediumImpact();
  Future<void> playTap() async => HapticFeedback.lightImpact();
}
