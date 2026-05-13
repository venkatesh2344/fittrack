import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'weight_entry.dart';
import 'package:fitos/utils/preferences_helper.dart';

class WeightController extends GetxController {
  final RxList<WeightEntry> weightList = <WeightEntry>[].obs;
  final RxnDouble goalWeight = RxnDouble();
  
  final RxString weightUnit = 'kg'.obs;
  final RxString heightUnit = 'cm'.obs;

  @override
  void onInit() {
    super.onInit();
    loadWeights();
    loadSettings();
  }

  Future<void> loadSettings() async {
    weightUnit.value = await PreferencesHelper.getWeightUnit();
    heightUnit.value = await PreferencesHelper.getHeightUnit();
  }

  Future<void> updateWeightUnit(String unit) async {
    weightUnit.value = unit;
    await PreferencesHelper.saveWeightUnit(unit);
  }

  Future<void> updateHeightUnit(String unit) async {
    heightUnit.value = unit;
    await PreferencesHelper.saveHeightUnit(unit);
  }

  Future<void> loadWeights() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('weight_list');
    final double? goal = prefs.getDouble('goal_weight');

    if (data != null) {
      final List decoded = jsonDecode(data);
      weightList.value = decoded.map((e) => WeightEntry.fromJson(e)).toList();
    }
    goalWeight.value = goal;
  }

  Future<void> saveWeights() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(weightList.map((e) => e.toJson()).toList());
    await prefs.setString('weight_list', data);
  }

  Future<void> addWeightWithDate(double weight, DateTime date,
      {String? note}) async {
    final entry = WeightEntry(date: date, weight: weight, note: note);
    weightList.add(entry);
    weightList.sort((a, b) => a.date.compareTo(b.date));
    await saveWeights();
  }

  Future<void> setGoal(double goal) async {
    goalWeight.value = goal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('goal_weight', goal);
  }

  Future<void> removeGoal() async {
    goalWeight.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('goal_weight');
  }

  Future<void> resetAllData() async {
    weightList.clear();
    goalWeight.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('weight_list');
    await prefs.remove('goal_weight');
  }
}
