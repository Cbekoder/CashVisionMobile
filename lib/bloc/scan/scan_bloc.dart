import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/camera_service.dart';
import '../../services/api_service.dart';
import '../../services/audio_service.dart';
import '../../services/vibration_service.dart';
import '../../models/app_settings.dart';
import 'scan_event.dart';
import 'scan_state.dart';

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final CameraService cameraService;
  final ApiService apiService;
  final AudioService audioService;
  final VibrationService vibrationService;

  AppSettings _settings = const AppSettings();

  ScanBloc({
    required this.cameraService,
    required this.apiService,
    required this.audioService,
    required this.vibrationService,
  }) : super(ScanState.initial()) {
    on<InitializeCameraEvent>(_onInitializeCamera);
    on<CaptureImageEvent>(_onCaptureImage);
    on<DisposeCameraEvent>(_onDisposeCamera);
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
  }

  Future<void> _onInitializeCamera(
    InitializeCameraEvent event,
    Emitter<ScanState> emit,
  ) async {
    try {
      emit(state.copyWith(status: ScanStatus.initializing));

      // Initialize services
      if (!cameraService.isInitialized) {
        await cameraService.initialize();
      }

      if (!apiService.isInitialized) {
        await apiService.initialize();
      }

      if (!audioService.isInitialized) {
        await audioService.initialize();
      }

      emit(state.copyWith(status: ScanStatus.ready));

      // Announce ready
      if (_settings.audioEnabled) {
        // Could play a "ready" sound here if you have one
        // await audioService.play('ready');
      }
    } catch (e) {
      emit(
        state.copyWith(status: ScanStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onCaptureImage(
    CaptureImageEvent event,
    Emitter<ScanState> emit,
  ) async {
    if (state.status == ScanStatus.capturing ||
        state.status == ScanStatus.processing) {
      return; // Prevent multiple simultaneous captures
    }

    try {
      emit(state.copyWith(status: ScanStatus.capturing));

      // Play capturing sound if available
      // await audioService.play('capturing');

      // Take picture
      final imagePath = await cameraService.takePicture();

      emit(state.copyWith(status: ScanStatus.processing));

      // Play processing sound if available
      // await audioService.play('processing');

      // Send to API
      final result = await apiService.recognizeBanknote(imagePath);

      if (result != null) {
        emit(state.copyWith(status: ScanStatus.success, result: result));

        // Provide feedback
        if (_settings.vibrationEnabled) {
          await vibrationService.vibrateSuccess();
        }

        if (_settings.audioEnabled) {
          await audioService.playBanknoteDetection(
            denomination: result.denomination,
            currency: result.currency,
            language: _settings.language,
          );
        }

        // Wait before going back to ready state
        await Future.delayed(const Duration(seconds: 3));
        emit(state.copyWith(status: ScanStatus.ready, result: null));
      } else {
        throw Exception('No banknote detected');
      }
    } catch (e) {
      emit(
        state.copyWith(status: ScanStatus.error, errorMessage: e.toString()),
      );

      // Play error sound if available
      if (_settings.audioEnabled) {
        // await audioService.play('error');
      }

      // Return to ready after error
      await Future.delayed(const Duration(seconds: 2));
      emit(state.copyWith(status: ScanStatus.ready, errorMessage: null));
    }
  }

  Future<void> _onDisposeCamera(
    DisposeCameraEvent event,
    Emitter<ScanState> emit,
  ) async {
    try {
      await cameraService.dispose();
      await audioService.stop();
      emit(ScanState.initial());
    } catch (e) {
      emit(
        state.copyWith(status: ScanStatus.error, errorMessage: e.toString()),
      );
    }
  }

  @override
  Future<void> close() async {
    await cameraService.dispose();
    apiService.dispose();
    audioService.dispose();
    return super.close();
  }
}
