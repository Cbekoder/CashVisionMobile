import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';
import '../utils/constants.dart';
import '../utils/extensions.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final strings = AppStrings.getStrings(state.settings.language);

        return Scaffold(
          appBar: AppBar(title: Text(strings['settings']!)),
          body: ListView(
            children: [
              // Audio Feedback
              SwitchListTile(
                title: Text(
                  strings['audioEnabled']!,
                  style: context.textTheme.titleMedium,
                ),
                subtitle: const Text('Enable audio announcements'),
                value: state.settings.audioEnabled,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(const ToggleAudioEvent());
                },
                secondary: const Icon(Icons.volume_up),
              ),

              const Divider(),

              // Vibration
              SwitchListTile(
                title: Text(
                  strings['vibration']!,
                  style: context.textTheme.titleMedium,
                ),
                subtitle: const Text('Enable haptic feedback'),
                value: state.settings.vibrationEnabled,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(
                    const ToggleVibrationEvent(),
                  );
                },
                secondary: const Icon(Icons.vibration),
              ),

              const Divider(),

              // Language
              ListTile(
                title: Text(
                  strings['language']!,
                  style: context.textTheme.titleMedium,
                ),
                subtitle: Text(
                  state.settings.language == AppConstants.languageEnglish
                      ? 'English'
                      : 'O\'zbekcha',
                ),
                leading: const Icon(Icons.language),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => _showLanguageDialog(context, state),
              ),

              const Divider(),

              // App Info
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.accessibility_new,
                      size: 64,
                      color: context.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppConstants.appName,
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Version ${AppConstants.appVersion}',
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'An accessibility-first app for visually impaired users to identify banknotes',
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsState state) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: AppConstants.languageEnglish,
              groupValue: state.settings.language,
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsBloc>().add(ChangeLanguageEvent(value));
                  Navigator.of(dialogContext).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('O\'zbekcha'),
              value: AppConstants.languageUzbek,
              groupValue: state.settings.language,
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsBloc>().add(ChangeLanguageEvent(value));
                  Navigator.of(dialogContext).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
