import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../bloc/scan/scan_bloc.dart';
import '../bloc/scan/scan_event.dart';
import '../bloc/scan/scan_state.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../utils/constants.dart';
import '../utils/extensions.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-start scanning when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanBloc>().add(const StartScanningEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listener: (context, settingsState) {
        // Update scan bloc with new settings
        context.read<ScanBloc>().updateSettings(settingsState.settings);
      },
      child: Scaffold(
        body: BlocBuilder<ScanBloc, ScanState>(
          builder: (context, scanState) {
            return Stack(
              children: [
                // Full-screen camera preview
                _buildCameraPreview(context, scanState),

                // Top bar with settings
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _buildTopBar(context, scanState),
                ),

                // Bottom detection result overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildResultOverlay(context, scanState),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCameraPreview(BuildContext context, ScanState scanState) {
    final scanBloc = context.read<ScanBloc>();

    if (scanState.status == ScanStatus.error) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  scanState.errorMessage ?? 'An error occurred',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if ((scanState.status == ScanStatus.scanning ||
            scanState.status == ScanStatus.detected) &&
        scanBloc.cameraService.controller != null &&
        scanBloc.cameraService.controller!.value.isInitialized) {
      return Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen camera
          CameraPreview(scanBloc.cameraService.controller!),

          // Scanning frame indicator
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.width * 0.5,
              decoration: BoxDecoration(
                border: Border.all(
                  color: scanState.status == ScanStatus.detected
                      ? Colors.green
                      : Colors.white.withOpacity(0.7),
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child:
                  scanState.status == ScanStatus.detected &&
                      scanState.result != null
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: BlocBuilder<SettingsBloc, SettingsState>(
                        builder: (context, settingsState) {
                          final strings = AppStrings.getStrings(
                            settingsState.settings.language,
                          );
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '${scanState.result!.denomination} ${strings['sum']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${(scanState.result!.confidence * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    )
                  : null,
            ),
          ),
        ],
      );
    }

    // Loading/initializing state
    return Container(
      color: Colors.black,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Initializing camera...',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, ScanState scanState) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withOpacity(0.7), Colors.transparent],
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 24,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, settingsState) {
              final strings = AppStrings.getStrings(
                settingsState.settings.language,
              );
              return Text(
                strings['appName']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 28),
            onPressed: () {
              context.push(const SettingsScreen());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResultOverlay(BuildContext context, ScanState scanState) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final strings = AppStrings.getStrings(settingsState.settings.language);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withOpacity(0.8), Colors.transparent],
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 16,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (scanState.result != null) ...[
                Text(
                  '${strings['detected']!}',
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  '${scanState.result!.denomination} ${strings['sum']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (scanState.status == ScanStatus.scanning) ...[
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Text(
                      scanState.status == ScanStatus.scanning
                          ? strings['detecting']!
                          : strings['scanningActive']!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
