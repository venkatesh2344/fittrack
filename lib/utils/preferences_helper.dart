import 'package:shared_preferences/shared_preferences.dart';

class PreferencesHelper {
  static const _heightUnitKey = 'height_unit'; // 'cm' or 'ft'

  static Future<void> saveHeightUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_heightUnitKey, unit);
  }

  static Future<String> getHeightUnit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_heightUnitKey) ?? 'cm';
  }
}
