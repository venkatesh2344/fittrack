import 'package:flutter/material.dart';

class BmiCalorieToggleScreen extends StatefulWidget {
  const BmiCalorieToggleScreen({super.key});

  @override
  State<BmiCalorieToggleScreen> createState() => _BmiCalorieToggleScreenState();
}

class _BmiCalorieToggleScreenState extends State<BmiCalorieToggleScreen> {
  bool showBMI = true;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  String gender = 'Male';
  String resultText = '';

  void calculateBMI() {
    final double? weight = double.tryParse(weightController.text);
    final double? height = double.tryParse(heightController.text);
    if (weight != null && height != null && height > 0) {
      final bmi = weight / ((height / 100) * (height / 100));
      setState(() {
        resultText = 'BMI: ${bmi.toStringAsFixed(1)}';
      });
    }
  }

  void calculateCalories() {
    final double? weight = double.tryParse(weightController.text);
    final double? height = double.tryParse(heightController.text);
    final int? age = int.tryParse(ageController.text);
    if (weight != null && height != null && age != null) {
      double bmr;
      if (gender == 'Male') {
        bmr = 10 * weight + 6.25 * height - 5 * age + 5;
      } else {
        bmr = 10 * weight + 6.25 * height - 5 * age - 161;
      }
      setState(() {
        resultText = 'Calories/day: ${bmr.toStringAsFixed(0)} kcal';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI & Calorie Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Toggle buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('BMI'),
                  selected: showBMI,
                  onSelected: (_) => setState(() => showBMI = true),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Calorie'),
                  selected: !showBMI,
                  onSelected: (_) => setState(() => showBMI = false),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Input fields
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Height (cm)',
                border: OutlineInputBorder(),
              ),
            ),
            if (!showBMI) ...[
              const SizedBox(height: 10),
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age (years)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButton<String>(
                value: gender,
                items: ['Male', 'Female']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => gender = val);
                },
              ),
            ],

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: showBMI ? calculateBMI : calculateCalories,
              child: const Text('Calculate'),
            ),
            const SizedBox(height: 20),
            Text(resultText, style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
