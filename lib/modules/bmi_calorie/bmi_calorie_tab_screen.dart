import 'package:flutter/material.dart';
import 'package:fitos/utils/preferences_helper.dart';
import 'package:fitos/modules/settings/settings_screen.dart';
import 'package:get/get.dart';

class BmiCalorieTabScreen extends StatefulWidget {
  const BmiCalorieTabScreen({super.key});

  @override
  State<BmiCalorieTabScreen> createState() => _BmiCalorieTabScreenState();
}

class _BmiCalorieTabScreenState extends State<BmiCalorieTabScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Fitness Tools'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Get.to(() => const SettingsScreen()),
            ),
          ],
          bottom: TabBar(
            indicatorColor: theme.colorScheme.primary,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onBackground.withOpacity(
              0.6,
            ),
            tabs: const [
              Tab(icon: Icon(Icons.monitor_weight_outlined), text: 'BMI'),
              Tab(
                icon: Icon(Icons.local_fire_department_rounded),
                text: 'Calories',
              ),
            ],
          ),
        ),
        body: const TabBarView(children: [BmiTab(), CalorieTab()]),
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

class _BmiTabState extends State<BmiTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final feetController = TextEditingController();
  final inchController = TextEditingController();

  String selectedUnit = 'cm';
  String selectedWeightUnit = 'kg';
  String result = '';
  String category = '';

  bool get isAllFieldsFilled {
    if (selectedUnit == 'cm') {
      return weightController.text.isNotEmpty &&
          heightController.text.isNotEmpty;
    } else {
      return weightController.text.isNotEmpty &&
          feetController.text.isNotEmpty &&
          inchController.text.isNotEmpty;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUnitPreference();

    weightController.addListener(_updateState);
    heightController.addListener(_updateState);
    feetController.addListener(_updateState);
    inchController.addListener(_updateState);
  }

  void _updateState() => setState(() {});

  Future<void> _loadUnitPreference() async {
    final hUnit = await PreferencesHelper.getHeightUnit();
    final wUnit = await PreferencesHelper.getWeightUnit();
    setState(() {
      selectedUnit = hUnit;
      selectedWeightUnit = wUnit;
    });
  }

  void _saveUnitPreference(String unit) =>
      PreferencesHelper.saveHeightUnit(unit);

  void _saveWeightUnitPreference(String unit) =>
      PreferencesHelper.saveWeightUnit(unit);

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
    FocusScope.of(context).unfocus();
    double? weight = double.tryParse(weightController.text.trim());
    final heightCm = _convertToCm();
    
    if (weight == null || weight <= 0 || weight > 1000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight')),
      );
      return;
    }

    // Convert to kg if lb is selected
    if (selectedWeightUnit == 'lb') {
      weight = weight * 0.453592;
    }
    
    if (heightCm <= 0 || heightCm > 300) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid height')),
      );
      return;
    }

    final bmi = weight / ((heightCm / 100) * (heightCm / 100));
    if (bmi < 18.5) {
      category = 'Underweight';
    } else if (bmi < 25) {
      category = 'Normal';
    } else if (bmi < 30) {
      category = 'Overweight';
    } else {
      category = 'Obese';
    }
    setState(() => result = bmi.toStringAsFixed(1));
  }

  Widget _buildWeightInput() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Weight Unit:', style: theme.textTheme.titleMedium),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'kg', label: Text('kg')),
                ButtonSegment(value: 'lb', label: Text('lb')),
              ],
              style: _segmentedButtonStyle(theme),
              selected: {selectedWeightUnit},
              onSelectionChanged: (val) {
                setState(() => selectedWeightUnit = val.first);
                _saveWeightUnitPreference(selectedWeightUnit);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Weight (${selectedWeightUnit})',
            prefixIcon: const Icon(Icons.monitor_weight_outlined),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  ButtonStyle _segmentedButtonStyle(ThemeData theme) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return theme.colorScheme.primary;
        }
        return theme.colorScheme.surface;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return theme.colorScheme.onSurface;
      }),
    );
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
              style: _segmentedButtonStyle(theme),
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
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'BMI Calculator',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const AlertDialog(
                  title: Text('About BMI'),
                  content: Text(
                    'BMI (Body Mass Index) is a measure of body fat based on height and weight.\n\n'
                    '• Below 18.5: Underweight\n• 18.5–24.9: Normal\n• 25–29.9: Overweight\n• 30+: Obese',
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          shadowColor: theme.shadowColor.withOpacity(0.2),
          color: theme.colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildWeightInput(),
                const SizedBox(height: 16),
                _buildHeightInput(),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isAllFieldsFilled ? calculateBMI : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: theme.colorScheme.onSurface
                        .withOpacity(0.2),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: const Text('Calculate BMI'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        if (result.isNotEmpty)
          Column(
            children: [
              Text(
                'Your BMI: $result',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                category,
                style: TextStyle(
                  fontSize: 20,
                  color: category == 'Normal'
                      ? Colors.green
                      : (category == 'Underweight'
                            ? Colors.orange
                            : Colors.red),
                ),
              ),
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

class _CalorieTabState extends State<CalorieTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final feetController = TextEditingController();
  final inchController = TextEditingController();
  final ageController = TextEditingController();

  String selectedUnit = 'cm';
  String selectedWeightUnit = 'kg';
  String gender = 'Male';
  String activity = 'Moderately active';
  String result = '';

  bool get isAllFieldsFilled =>
      weightController.text.isNotEmpty &&
      heightController.text.isNotEmpty &&
      ageController.text.isNotEmpty;

  final Map<String, Map<String, dynamic>> activityLevels = {
    'Sedentary': {'factor': 1.2, 'desc': 'Little or no exercise'},
    'Lightly active': {'factor': 1.375, 'desc': 'Exercise 1–3 days/week'},
    'Moderately active': {'factor': 1.55, 'desc': 'Exercise 3–5 days/week'},
    'Very active': {'factor': 1.725, 'desc': 'Hard exercise 6–7 days/week'},
    'Super active': {
      'factor': 1.9,
      'desc': 'Very hard exercise or physical job',
    },
  };

  @override
  void initState() {
    super.initState();
    _loadUnitPreference();
    weightController.addListener(_updateState);
    heightController.addListener(_updateState);
    feetController.addListener(_updateState);
    inchController.addListener(_updateState);
    ageController.addListener(_updateState);
  }

  Future<void> _loadUnitPreference() async {
    final hUnit = await PreferencesHelper.getHeightUnit();
    final wUnit = await PreferencesHelper.getWeightUnit();
    setState(() {
      selectedUnit = hUnit;
      selectedWeightUnit = wUnit;
    });
  }

  void _saveUnitPreference(String unit) =>
      PreferencesHelper.saveHeightUnit(unit);

  void _saveWeightUnitPreference(String unit) =>
      PreferencesHelper.saveWeightUnit(unit);

  void _updateState() => setState(() {});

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
    FocusScope.of(context).unfocus();
    double? weight = double.tryParse(weightController.text.trim());
    final heightCm = _convertToCm();
    final age = int.tryParse(ageController.text.trim());

    if (weight == null || weight <= 0 || weight > 1000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight')),
      );
      return;
    }

    // Convert to kg if lb is selected
    if (selectedWeightUnit == 'lb') {
      weight = weight * 0.453592;
    }

    if (heightCm <= 0 || heightCm > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid height')),
      );
      return;
    }
    if (age == null || age <= 0 || age > 120) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid age')),
      );
      return;
    }

    double bmr = gender == 'Male'
        ? 10 * weight + 6.25 * heightCm - 5 * age + 5
        : 10 * weight + 6.25 * heightCm - 5 * age - 161;
    final factor = activityLevels[activity]!['factor'];
    final calories = bmr * factor;
    setState(() => result = calories.toStringAsFixed(0));
  }

  Widget _buildWeightInput() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Weight Unit:', style: theme.textTheme.titleMedium),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'kg', label: Text('kg')),
                ButtonSegment(value: 'lb', label: Text('lb')),
              ],
              style: _segmentedButtonStyle(theme),
              selected: {selectedWeightUnit},
              onSelectionChanged: (val) {
                setState(() => selectedWeightUnit = val.first);
                _saveWeightUnitPreference(selectedWeightUnit);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Weight (${selectedWeightUnit})',
            prefixIcon: const Icon(Icons.monitor_weight_outlined),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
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
              style: _segmentedButtonStyle(theme),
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
                ),
              ),
            ],
          ),
      ],
    );
  }

  ButtonStyle _segmentedButtonStyle(ThemeData theme) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return theme.colorScheme.primary;
        }
        return theme.colorScheme.surface;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return theme.colorScheme.onSurface;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Calorie Calculator',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('About Calorie Calculation'),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Calorie needs are estimated using your Basal Metabolic Rate (BMR) and activity level.\n\n',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        ...activityLevels.entries.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text('${e.key} — ${e.value['desc']}'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          shadowColor: theme.shadowColor.withOpacity(0.25),
          color: theme.colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildWeightInput(),
                const SizedBox(height: 10),
                _buildHeightInput(),
                const SizedBox(height: 10),
                TextField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Age',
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
                ElevatedButton(
                  onPressed: isAllFieldsFilled ? calculateCalories : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: theme.colorScheme.onSurface
                        .withOpacity(0.2),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: const Text('Calculate Calories'),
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
              Text(
                '$result kcal/day',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text('to maintain your current weight.'),
            ],
          ),
      ],
    );
  }
}
