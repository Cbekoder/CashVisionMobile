class BanknoteResult {
  final String denomination;
  final String currency;
  final double confidence;
  final DateTime timestamp;

  const BanknoteResult({
    required this.denomination,
    required this.currency,
    required this.confidence,
    required this.timestamp,
  });

  BanknoteResult copyWith({
    String? denomination,
    String? currency,
    double? confidence,
    DateTime? timestamp,
  }) {
    return BanknoteResult(
      denomination: denomination ?? this.denomination,
      currency: currency ?? this.currency,
      confidence: confidence ?? this.confidence,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'denomination': denomination,
      'currency': currency,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BanknoteResult.fromJson(Map<String, dynamic> json) {
    return BanknoteResult(
      denomination: json['denomination'] as String,
      currency: json['currency'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BanknoteResult &&
        other.denomination == denomination &&
        other.currency == currency &&
        other.confidence == confidence &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return Object.hash(denomination, currency, confidence, timestamp);
  }

  @override
  String toString() {
    return 'BanknoteResult(denomination: $denomination, currency: $currency, confidence: $confidence, timestamp: $timestamp)';
  }
}
