import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isInitialized = false;

  // Mapping of denomination to audio file
  static const Map<String, String> _audioFiles = {
    '2000': 'assets/audio/2_ming.mp3',
    '5000': 'assets/audio/5_ming.mp3',
    '10000': 'assets/audio/10_ming.mp3',
    '20000': 'assets/audio/20_ming.mp3',
    '50000': 'assets/audio/50_ming.mp3',
    '100000': 'assets/audio/100_ming.mp3',
  };

  Future<void> initialize() async {
    if (isInitialized) return;
    isInitialized = true;
  }

  /// Plays the audio file corresponding to the detected denomination
  Future<void> playBanknoteDetection({
    required String denomination,
    required String currency,
    required String language, // Kept for compatibility but not used
  }) async {
    if (!isInitialized) {
      await initialize();
    }

    final audioFile = _audioFiles[denomination];

    if (audioFile == null) {
      // No audio file for this denomination
      return;
    }

    try {
      // Stop any currently playing audio
      await _audioPlayer.stop();

      // Play the audio file
      await _audioPlayer.play(
        AssetSource(audioFile.replaceFirst('assets/', '')),
      );
    } catch (e) {
      // Silently fail if audio can't be played
    }
  }

  /// Generic method to play audio by denomination
  Future<void> play(String denomination) async {
    if (!isInitialized) {
      await initialize();
    }

    final audioFile = _audioFiles[denomination];

    if (audioFile == null) {
      return;
    }

    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        AssetSource(audioFile.replaceFirst('assets/', '')),
      );
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> stop() async {
    if (isInitialized) {
      await _audioPlayer.stop();
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
