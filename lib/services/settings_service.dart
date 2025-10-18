import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../utils/constants.dart';

class SettingsService {
  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService(prefs);
  }

  Future<AppSettings> loadSettings() async {
    final jsonString = _prefs.getString(AppConstants.settingsKey);

    if (jsonString != null) {
      try {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        return AppSettings.fromJson(json);
      } catch (e) {
        // If parsing fails, return default settings
        return const AppSettings();
      }
    }

    return const AppSettings();
  }

  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final jsonString = jsonEncode(settings.toJson());
      return await _prefs.setString(AppConstants.settingsKey, jsonString);
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearSettings() async {
    return await _prefs.remove(AppConstants.settingsKey);
  }
}
