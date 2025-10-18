import 'package:equatable/equatable.dart';
import '../../models/banknote_result.dart';

enum ScanStatus { initial, initializing, ready, scanning, detected, error }

class ScanState extends Equatable {
  final ScanStatus status;
  final BanknoteResult? result;
  final String? errorMessage;
  final bool isProcessing;

  const ScanState({
    required this.status,
    this.result,
    this.errorMessage,
    this.isProcessing = false,
  });

  factory ScanState.initial() {
    return const ScanState(status: ScanStatus.initial);
  }

  ScanState copyWith({
    ScanStatus? status,
    BanknoteResult? result,
    String? errorMessage,
    bool? isProcessing,
  }) {
    return ScanState(
      status: status ?? this.status,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }

  @override
  List<Object?> get props => [status, result, errorMessage, isProcessing];
}
