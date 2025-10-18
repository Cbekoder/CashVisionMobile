import 'package:flutter_tts/flutter_tts.dart';
import '../utils/constants.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool isInitialized = false;
  String _currentLanguage = AppConstants.languageEnglish;

  Future<void> initialize() async {
    if (isInitialized) return;

    await _flutterTts.setLanguage(_currentLanguage);
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    isInitialized = true;
  }

  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    if (isInitialized) {
      await _flutterTts.setLanguage(language);
    }
  }

  Future<void> speak(String text) async {
    if (!isInitialized) {
      await initialize();
    }

    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  Future<void> speakBanknoteDetection({
    required String denomination,
    required String currency,
    required String language,
  }) async {
    await setLanguage(language);

    final strings = AppStrings.getStrings(language);
    final text = '${strings['detected']} $denomination ${strings['sum']}';

    await speak(text);
  }

  Future<void> stop() async {
    if (isInitialized) {
      await _flutterTts.stop();
    }
  }

  void dispose() {
    _flutterTts.stop();
  }
}
