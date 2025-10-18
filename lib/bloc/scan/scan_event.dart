import 'package:equatable/equatable.dart';

abstract class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

class StartScanningEvent extends ScanEvent {
  const StartScanningEvent();
}

class StopScanningEvent extends ScanEvent {
  const StopScanningEvent();
}

class ProcessFrameEvent extends ScanEvent {
  final dynamic cameraImage;

  const ProcessFrameEvent(this.cameraImage);

  @override
  List<Object?> get props => [cameraImage];
}
