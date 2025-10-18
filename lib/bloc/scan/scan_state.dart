import 'package:equatable/equatable.dart';
import '../../models/banknote_result.dart';

enum ScanStatus {
  initial,
  initializing,
  ready,
  capturing,
  processing,
  success,
  error,
}

class ScanState extends Equatable {
  final ScanStatus status;
  final BanknoteResult? result;
  final String? errorMessage;

  const ScanState({required this.status, this.result, this.errorMessage});

  factory ScanState.initial() {
    return const ScanState(status: ScanStatus.initial);
  }

  ScanState copyWith({
    ScanStatus? status,
    BanknoteResult? result,
    String? errorMessage,
  }) {
    return ScanState(
      status: status ?? this.status,
      result: result,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, result, errorMessage];
}
