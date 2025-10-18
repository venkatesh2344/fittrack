import 'package:flutter/material.dart';

class BmiCalorieTabScreen extends StatelessWidget {
  const BmiCalorieTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('BMI & Calorie Calculator'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'BMI'),
              Tab(text: 'Calories'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            BmiTab(),
            CalorieTab(),
          ],
        ),
      ),
    );
  }
}

class BmiTab extends StatefulWidget {
  const BmiTab({super.key});

  @override
  State<BmiTab> createState() => _BmiTabState();
}

class _BmiTabState extends State<BmiTab> {
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  String result = '';

  void calculateBMI() {
    final weight = double.tryParse(weightController.text);
    final height = double.tryParse(heightController.text);
    if (weight != null && height != null && height > 0) {
      final bmi = weight / ((height / 100) * (height / 100));
      setState(() => result = 'BMI: ${bmi.toStringAsFixed(1)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Weight (kg)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Height (cm)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: calculateBMI,
            child: const Text('Calculate BMI'),
          ),
          const SizedBox(height: 20),
          Text(result, style: const TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}

class CalorieTab extends StatefulWidget {
  const CalorieTab({super.key});

  @override
  State<CalorieTab> createState() => _CalorieTabState();
}

class _CalorieTabState extends State<CalorieTab> {
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  String gender = 'Male';
  String result = '';

  void calculateCalories() {
    final weight = double.tryParse(weightController.text);
    final height = double.tryParse(heightController.text);
    final age = int.tryParse(ageController.text);
    if (weight != null && height != null && age != null) {
      double bmr;
      if (gender == 'Male') {
        bmr = 10 * weight + 6.25 * height - 5 * age + 5;
      } else {
        bmr = 10 * weight + 6.25 * height - 5 * age - 161;
      }
      setState(() => result = 'Calories/day: ${bmr.toStringAsFixed(0)} kcal');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Weight (kg)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Height (cm)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: ageController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Age', border: OutlineInputBorder()),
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
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: calculateCalories,
            child: const Text('Calculate Calories'),
          ),
          const SizedBox(height: 20),
          Text(result, style: const TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}
