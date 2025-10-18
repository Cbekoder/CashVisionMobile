import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'bloc/scan/scan_bloc.dart';
import 'bloc/settings/settings_bloc.dart';
import 'bloc/settings/settings_event.dart';
import 'bloc/settings/settings_state.dart';
import 'services/camera_service.dart';
import 'services/ml_model_service.dart';
import 'services/tts_service.dart';
import 'services/vibration_service.dart';
import 'services/settings_service.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Request camera permission
  await Permission.camera.request();

  // Initialize services
  final settingsService = await SettingsService.create();

  runApp(MainApp(settingsService: settingsService));
}

class MainApp extends StatelessWidget {
  final SettingsService settingsService;

  const MainApp({super.key, required this.settingsService});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => CameraService()),
        RepositoryProvider(create: (_) => MlModelService()),
        RepositoryProvider(create: (_) => TtsService()),
        RepositoryProvider(create: (_) => VibrationService()),
        RepositoryProvider.value(value: settingsService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                SettingsBloc(settingsService: context.read<SettingsService>())
                  ..add(const LoadSettingsEvent()),
          ),
          BlocProvider(
            create: (context) => ScanBloc(
              cameraService: context.read<CameraService>(),
              mlModelService: context.read<MlModelService>(),
              ttsService: context.read<TtsService>(),
              vibrationService: context.read<VibrationService>(),
            ),
          ),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settingsState) {
            return MaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: _buildTheme(Brightness.light),
              darkTheme: _buildTheme(Brightness.dark),
              themeMode: ThemeMode.system,
              home: const HomeScreen(),
            );
          },
        ),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 2,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      // Enhanced accessibility
      visualDensity: VisualDensity.comfortable,
    );
  }
}
