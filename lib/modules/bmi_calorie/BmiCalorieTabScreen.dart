import 'package:flutter/material.dart';
import 'package:fittrack/utils/preferences_helper.dart';

class BmiCalorieTabScreen extends StatelessWidget {
  const BmiCalorieTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Fitness Tools'),
          centerTitle: true,
          bottom: TabBar(
            indicatorColor: theme.colorScheme.primary,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor:
                theme.colorScheme.onBackground.withOpacity(0.6),
            tabs: const [
              Tab(icon: Icon(Icons.monitor_weight_outlined), text: 'BMI'),
              Tab(icon: Icon(Icons.local_fire_department_rounded), text: 'Calories'),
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

//
// -------------------- BMI TAB --------------------
//
class BmiTab extends StatefulWidget {
  const BmiTab({super.key});
  @override
  State<BmiTab> createState() => _BmiTabState();
}

class _BmiTabState extends State<BmiTab> {
  final weightController = TextEditingController();
  final heightController = TextEditingController(); // cm
  final feetController = TextEditingController(); // ft
  final inchController = TextEditingController(); // in
  String selectedUnit = 'cm';
  String result = '';
  String category = '';

  @override
  void initState() {
    super.initState();
    _loadUnitPreference();
  }

  Future<void> _loadUnitPreference() async {
    final unit = await PreferencesHelper.getHeightUnit();
    setState(() => selectedUnit = unit);
  }

  void _saveUnitPreference(String unit) {
    PreferencesHelper.saveHeightUnit(unit);
  }

  double _convertToCm() {
    if (selectedUnit == 'cm') {
      return double.tryParse(heightController.text) ?? 0.0;
    } else {
      final feet = double.tryParse(feetController.text) ?? 0.0;
      final inches = double.tryParse(inchController.text) ?? 0.0;
      return (feet * 30.48) + (inches * 2.54);
    }
  }

  void calculateBMI() {
    final weight = double.tryParse(weightController.text);
    final heightCm = _convertToCm();
    if (weight != null && heightCm > 0) {
      final bmi = weight / ((heightCm / 100) * (heightCm / 100));
      if (bmi < 18.5) category = 'Underweight';
      else if (bmi < 25) category = 'Normal';
      else if (bmi < 30) category = 'Overweight';
      else category = 'Obese';
      setState(() => result = bmi.toStringAsFixed(1));
    }
  }

  Widget _buildHeightInput() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Height Unit:', style: theme.textTheme.titleMedium),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'cm', label: Text('cm')),
                ButtonSegment(value: 'ft', label: Text('ft/in')),
              ],
              selected: {selectedUnit},
              onSelectionChanged: (val) {
                setState(() => selectedUnit = val.first);
                _saveUnitPreference(selectedUnit);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (selectedUnit == 'cm')
          TextField(
            controller: heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Height (cm)',
              prefixIcon: Icon(Icons.height),
              border: OutlineInputBorder(),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: feetController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Feet',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: inchController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Inches',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    final inches = double.tryParse(val) ?? 0;
                    if (inches > 12) {
                      inchController.text = '12';
                      inchController.selection =
                          TextSelection.fromPosition(TextPosition(offset: 2));
                    } else if (inches < 0) {
                      inchController.text = '0';
                    }
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('BMI Calculator',
                style:
                    theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('About BMI'),
                    content: const Text(
                        'BMI (Body Mass Index) is a measure of body fat based on height and weight.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Got it')),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                _buildHeightInput(),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calculate BMI'),
                  onPressed: calculateBMI,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        if (result.isNotEmpty)
          Column(
            children: [
              Text('Your BMI: $result',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(category,
                  style: TextStyle(
                      fontSize: 20,
                      color: category == 'Normal'
                          ? Colors.green
                          : (category == 'Underweight'
                              ? Colors.orange
                              : Colors.red))),
            ],
          ),
      ],
    );
  }
}

//
// -------------------- CALORIE TAB --------------------
//
class CalorieTab extends StatefulWidget {
  const CalorieTab({super.key});
  @override
  State<CalorieTab> createState() => _CalorieTabState();
}

class _CalorieTabState extends State<CalorieTab> {
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final feetController = TextEditingController();
  final inchController = TextEditingController();
  final ageController = TextEditingController();
  String gender = 'Male';
  String activity = 'Moderately active';
  String selectedUnit = 'cm';
  String result = '';

  final Map<String, double> activityLevels = {
    'Sedentary': 1.2,
    'Lightly active': 1.375,
    'Moderately active': 1.55,
    'Very active': 1.725,
    'Super active': 1.9,
  };

  @override
  void initState() {
    super.initState();
    _loadUnitPreference();
  }

  Future<void> _loadUnitPreference() async {
    final unit = await PreferencesHelper.getHeightUnit();
    setState(() => selectedUnit = unit);
  }

  void _saveUnitPreference(String unit) {
    PreferencesHelper.saveHeightUnit(unit);
  }

  double _convertToCm() {
    if (selectedUnit == 'cm') {
      return double.tryParse(heightController.text) ?? 0.0;
    } else {
      final feet = double.tryParse(feetController.text) ?? 0.0;
      final inches = double.tryParse(inchController.text) ?? 0.0;
      return (feet * 30.48) + (inches * 2.54);
    }
  }

  void calculateCalories() {
    final weight = double.tryParse(weightController.text);
    final height = _convertToCm();
    final age = int.tryParse(ageController.text);
    if (weight != null && height > 0 && age != null) {
      double bmr;
      if (gender == 'Male') {
        bmr = 10 * weight + 6.25 * height - 5 * age + 5;
      } else {
        bmr = 10 * weight + 6.25 * height - 5 * age - 161;
      }
      final calories = bmr * activityLevels[activity]!;
      setState(() => result = calories.toStringAsFixed(0));
    }
  }

  Widget _buildHeightInput() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Height Unit:', style: theme.textTheme.titleMedium),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'cm', label: Text('cm')),
                ButtonSegment(value: 'ft', label: Text('ft/in')),
              ],
              selected: {selectedUnit},
              onSelectionChanged: (val) {
                setState(() => selectedUnit = val.first);
                _saveUnitPreference(selectedUnit);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (selectedUnit == 'cm')
          TextField(
            controller: heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Height (cm)',
              prefixIcon: Icon(Icons.height),
              border: OutlineInputBorder(),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: feetController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Feet',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: inchController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Inches',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    final inches = double.tryParse(val) ?? 0;
                    if (inches > 12) {
                      inchController.text = '12';
                      inchController.selection =
                          TextSelection.fromPosition(TextPosition(offset: 2));
                    } else if (inches < 0) {
                      inchController.text = '0';
                    }
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Calorie Calculator',
                style:
                    theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('About Calories'),
                    content: const Text(
                        'Your daily calorie needs are based on your Basal Metabolic Rate (BMR) and your activity level.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Got it')),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                _buildHeightInput(),
                const SizedBox(height: 10),
                TextField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.cake_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: gender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Male', 'Female']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => gender = val!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: activity,
                  decoration: const InputDecoration(
                    labelText: 'Activity Level',
                    border: OutlineInputBorder(),
                  ),
                  items: activityLevels.keys
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => activity = val!),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.local_fire_department_rounded),
                  label: const Text('Calculate Calories'),
                  onPressed: calculateCalories,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        if (result.isNotEmpty)
          Column(
            children: [
              Text('You need around', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('$result kcal/day',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('to maintain your current weight.'),
            ],
          ),
      ],
    );
  }
}
