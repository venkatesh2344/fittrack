import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'weight_entry.dart';

class WeightController extends GetxController {
  final RxList<WeightEntry> weightList = <WeightEntry>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadWeights();
  }

  Future<void> loadWeights() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('weight_list');
    if (data != null) {
      final List decoded = jsonDecode(data);
      weightList.value =
          decoded.map((e) => WeightEntry.fromJson(e)).toList();
    }
  }

  Future<void> addWeight(double weight) async {
    final entry = WeightEntry(date: DateTime.now(), weight: weight);
    weightList.add(entry);
    await saveWeights();
  }

  Future<void> saveWeights() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(weightList.map((e) => e.toJson()).toList());
    await prefs.setString('weight_list', data);
  }
  Future<void> addWeightWithDate(double weight, DateTime date) async {
  final entry = WeightEntry(date: date, weight: weight);
  weightList.add(entry);
  // Sort list by date
  weightList.sort((a, b) => a.date.compareTo(b.date));
  await saveWeights();
}

}
