import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/settings_service.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsService settingsService;

  SettingsBloc({required this.settingsService})
    : super(SettingsState.initial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<ToggleVibrationEvent>(_onToggleVibration);
    on<ToggleAudioEvent>(_onToggleAudio);
    on<ChangeLanguageEvent>(_onChangeLanguage);
  }

  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(state.copyWith(status: SettingsStatus.loading));

      final settings = await settingsService.loadSettings();

      emit(state.copyWith(status: SettingsStatus.loaded, settings: settings));
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onToggleVibration(
    ToggleVibrationEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final updatedSettings = state.settings.copyWith(
        vibrationEnabled: !state.settings.vibrationEnabled,
      );

      await settingsService.saveSettings(updatedSettings);

      emit(state.copyWith(settings: updatedSettings));
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onToggleAudio(
    ToggleAudioEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final updatedSettings = state.settings.copyWith(
        audioEnabled: !state.settings.audioEnabled,
      );

      await settingsService.saveSettings(updatedSettings);

      emit(state.copyWith(settings: updatedSettings));
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onChangeLanguage(
    ChangeLanguageEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final updatedSettings = state.settings.copyWith(language: event.language);

      await settingsService.saveSettings(updatedSettings);

      emit(state.copyWith(settings: updatedSettings));
    } catch (e) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
