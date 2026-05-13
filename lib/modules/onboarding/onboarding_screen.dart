import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fitos/modules/home/weight_controller.dart';
import 'package:fitos/utils/preferences_helper.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final WeightController _weightController = Get.find<WeightController>();
  
  final TextEditingController _currentWeightCtrl = TextEditingController();
  final TextEditingController _goalWeightCtrl = TextEditingController();
  
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  _buildWelcomeStep(theme),
                  _buildWeightStep(theme),
                  _buildGoalStep(theme),
                ],
              ),
            ),
            _buildFooter(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 100, color: theme.colorScheme.primary),
          const SizedBox(height: 40),
          Text(
            'Welcome to Fitos',
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            'Your personal companion for weight tracking and fitness tools. Let\'s get you set up in 2 easy steps.',
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWeightStep(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Current Weight',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _currentWeightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: '0.0',
              suffixText: 'kg',
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 10),
          const Text('This will be your first entry in the log.'),
        ],
      ),
    );
  }

  Widget _buildGoalStep(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Target Weight',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _goalWeightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: '0.0',
              suffixText: 'kg',
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 10),
          const Text('What is your weight goal?'),
        ],
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
              child: const Text('Back'),
            )
          else
            const SizedBox(width: 60),
          ElevatedButton(
            onPressed: _onNext,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(120, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            ),
            child: Text(_currentPage == 2 ? 'Get Started' : 'Next'),
          ),
        ],
      ),
    );
  }

  void _onNext() async {
    if (_currentPage == 0) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else if (_currentPage == 1) {
      final weight = double.tryParse(_currentWeightCtrl.text);
      if (weight != null && weight > 0) {
        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      } else {
        Get.snackbar('Invalid Input', 'Please enter your current weight');
      }
    } else if (_currentPage == 2) {
      final goal = double.tryParse(_goalWeightCtrl.text);
      final current = double.tryParse(_currentWeightCtrl.text);
      
      if (goal != null && goal > 0) {
        await _weightController.addWeightWithDate(current!, DateTime.now());
        await _weightController.setGoal(goal);
        await PreferencesHelper.setFirstRunCompleted();
        Get.offAllNamed('/'); // Navigate to main screen
      } else {
        Get.snackbar('Invalid Input', 'Please enter your goal weight');
      }
    }
  }
}
