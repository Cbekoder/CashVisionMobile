class AppSettings {
  final bool vibrationEnabled;
  final String language; // 'en' or 'uz'
  final bool audioEnabled;

  const AppSettings({
    this.vibrationEnabled = true,
    this.language = 'en',
    this.audioEnabled = true,
  });

  AppSettings copyWith({
    bool? vibrationEnabled,
    String? language,
    bool? audioEnabled,
  }) {
    return AppSettings(
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      language: language ?? this.language,
      audioEnabled: audioEnabled ?? this.audioEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vibrationEnabled': vibrationEnabled,
      'language': language,
      'audioEnabled': audioEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      language: json['language'] as String? ?? 'en',
      audioEnabled: json['audioEnabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.vibrationEnabled == vibrationEnabled &&
        other.language == language &&
        other.audioEnabled == audioEnabled;
  }

  @override
  int get hashCode {
    return Object.hash(vibrationEnabled, language, audioEnabled);
  }

  @override
  String toString() {
    return 'AppSettings(vibrationEnabled: $vibrationEnabled, language: $language, audioEnabled: $audioEnabled)';
  }
}
