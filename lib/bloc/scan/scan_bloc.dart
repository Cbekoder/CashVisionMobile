import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../../services/camera_service.dart';
import '../../services/ml_model_service.dart';
import '../../services/tts_service.dart';
import '../../services/vibration_service.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';
import 'scan_event.dart';
import 'scan_state.dart';

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final CameraService cameraService;
  final MlModelService mlModelService;
  final TtsService ttsService;
  final VibrationService vibrationService;

  AppSettings _settings = const AppSettings();
  int _frameCount = 0;
  bool _isProcessingFrame = false;

  ScanBloc({
    required this.cameraService,
    required this.mlModelService,
    required this.ttsService,
    required this.vibrationService,
  }) : super(ScanState.initial()) {
    on<StartScanningEvent>(_onStartScanning);
    on<StopScanningEvent>(_onStopScanning);
    on<ProcessFrameEvent>(_onProcessFrame);
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
  }

  Future<void> _onStartScanning(
    StartScanningEvent event,
    Emitter<ScanState> emit,
  ) async {
    try {
      emit(state.copyWith(status: ScanStatus.initializing));

      // Initialize services
      if (!cameraService.isInitialized) {
        await cameraService.initialize();
      }

      if (!mlModelService.isInitialized) {
        await mlModelService.initialize();
      }

      if (!ttsService.isInitialized) {
        await ttsService.initialize();
      }

      // Start camera stream
      await cameraService.startImageStream((CameraImage image) {
        add(ProcessFrameEvent(image));
      });

      emit(state.copyWith(status: ScanStatus.scanning));

      // Announce scanning started
      if (_settings.ttsEnabled) {
        final strings = AppStrings.getStrings(_settings.language);
        await ttsService.speak(strings['scanningActive']!);
      }
    } catch (e) {
      emit(
        state.copyWith(status: ScanStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onStopScanning(
    StopScanningEvent event,
    Emitter<ScanState> emit,
  ) async {
    try {
      await cameraService.stopImageStream();
      await ttsService.stop();

      emit(state.copyWith(status: ScanStatus.ready, result: null));

      // Announce scanning stopped
      if (_settings.ttsEnabled) {
        final strings = AppStrings.getStrings(_settings.language);
        await ttsService.speak(strings['scanningInactive']!);
      }
    } catch (e) {
      emit(
        state.copyWith(status: ScanStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onProcessFrame(
    ProcessFrameEvent event,
    Emitter<ScanState> emit,
  ) async {
    // Skip frames to reduce processing load
    _frameCount++;
    if (_frameCount % AppConstants.cameraFrameSkip != 0) {
      return;
    }

    // Prevent concurrent processing
    if (_isProcessingFrame) {
      return;
    }

    _isProcessingFrame = true;

    try {
      final result = await mlModelService.detectBanknote(event.cameraImage);

      if (result != null) {
        emit(state.copyWith(status: ScanStatus.detected, result: result));

        // Provide feedback
        if (_settings.vibrationEnabled) {
          await vibrationService.vibrateSuccess();
        }

        if (_settings.ttsEnabled) {
          await ttsService.speakBanknoteDetection(
            denomination: result.denomination,
            currency: result.currency,
            language: _settings.language,
          );
        }

        // Wait a bit before continuing to scan
        await Future.delayed(const Duration(seconds: 2));
        emit(state.copyWith(status: ScanStatus.scanning, result: null));
      }
    } catch (e) {
      // Silent error - continue scanning
    } finally {
      _isProcessingFrame = false;
    }
  }

  @override
  Future<void> close() async {
    await cameraService.dispose();
    mlModelService.dispose();
    ttsService.dispose();
    return super.close();
  }
}
