import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'weight_entry.dart';

class WeightController extends GetxController {
  final RxList<WeightEntry> weightList = <WeightEntry>[].obs;
  final RxnDouble goalWeight = RxnDouble();

  @override
  void onInit() {
    super.onInit();
    loadWeights();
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
}
