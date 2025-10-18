import 'package:vibration/vibration.dart';
import '../utils/constants.dart';

class VibrationService {
  Future<bool> hasVibrator() async {
    return await Vibration.hasVibrator();
  }

  Future<void> vibrateSuccess() async {
    final hasVib = await hasVibrator();
    if (hasVib) {
      await Vibration.vibrate(pattern: AppConstants.successVibration);
    }
  }

  Future<void> vibrateError() async {
    final hasVib = await hasVibrator();
    if (hasVib) {
      await Vibration.vibrate(pattern: AppConstants.errorVibration);
    }
  }

  Future<void> vibrateCustom({int duration = 100}) async {
    final hasVib = await hasVibrator();
    if (hasVib) {
      await Vibration.vibrate(duration: duration);
    }
  }

  Future<void> cancel() async {
    await Vibration.cancel();
  }
}
