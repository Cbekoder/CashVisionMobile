import 'package:equatable/equatable.dart';

abstract class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

class InitializeCameraEvent extends ScanEvent {
  const InitializeCameraEvent();
}

class CaptureImageEvent extends ScanEvent {
  const CaptureImageEvent();
}

class DisposeCameraEvent extends ScanEvent {
  const DisposeCameraEvent();
}
