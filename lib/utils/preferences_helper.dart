import 'package:shared_preferences/shared_preferences.dart';

class PreferencesHelper {
  static const _heightUnitKey = 'height_unit'; // 'cm' or 'ft'
  static const _weightUnitKey = 'weight_unit'; // 'kg' or 'lb'
  static const _firstRunKey = 'is_first_run';

  static Future<void> saveHeightUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_heightUnitKey, unit);
  }

  static Future<String> getHeightUnit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_heightUnitKey) ?? 'cm';
  }

  static Future<void> saveWeightUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weightUnitKey, unit);
  }

  static Future<String> getWeightUnit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_weightUnitKey) ?? 'kg';
  }

  static Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstRunKey) ?? true;
  }

  static Future<void> setFirstRunCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstRunKey, false);
  }
}
