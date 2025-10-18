class AppSettings {
  final bool vibrationEnabled;
  final String language; // 'en' or 'uz'
  final bool ttsEnabled;

  const AppSettings({
    this.vibrationEnabled = true,
    this.language = 'en',
    this.ttsEnabled = true,
  });

  AppSettings copyWith({
    bool? vibrationEnabled,
    String? language,
    bool? ttsEnabled,
  }) {
    return AppSettings(
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      language: language ?? this.language,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vibrationEnabled': vibrationEnabled,
      'language': language,
      'ttsEnabled': ttsEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      language: json['language'] as String? ?? 'en',
      ttsEnabled: json['ttsEnabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.vibrationEnabled == vibrationEnabled &&
        other.language == language &&
        other.ttsEnabled == ttsEnabled;
  }

  @override
  int get hashCode {
    return Object.hash(vibrationEnabled, language, ttsEnabled);
  }

  @override
  String toString() {
    return 'AppSettings(vibrationEnabled: $vibrationEnabled, language: $language, ttsEnabled: $ttsEnabled)';
  }
}
