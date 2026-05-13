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
  String _selectedUnit = 'kg';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.brightness == Brightness.dark
                ? [const Color(0xFF1A237E), const Color(0xFF000000)]
                : [const Color(0xFFE3F2FD), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) => _buildIndicator(index, theme)),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const ClampingScrollPhysics(),
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  children: [
                    SingleChildScrollView(child: _buildWelcomeStep(theme)),
                    SingleChildScrollView(child: _buildWeightStep(theme)),
                    SingleChildScrollView(child: _buildGoalStep(theme)),
                  ],
                ),
              ),
              _buildFooter(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator(int index, ThemeData theme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? theme.colorScheme.primary : theme.colorScheme.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildWelcomeStep(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.fitness_center_rounded, size: 80, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 40),
          Text(
            'Elevate Your Fitness',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Track your progress, calculate vital metrics, and reach your goals with Fitos.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildUnitToggle(ThemeData theme) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'kg', label: Text('Kilograms (kg)')),
        ButtonSegment(value: 'lb', label: Text('Pounds (lb)')),
      ],
      selected: {_selectedUnit},
      onSelectionChanged: (val) => setState(() => _selectedUnit = val.first),
      style: ButtonStyle(
        side: WidgetStateProperty.all(BorderSide.none),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return theme.colorScheme.primary;
          return theme.colorScheme.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return theme.colorScheme.onSurface;
        }),
      ),
    );
  }

  Widget _buildWeightStep(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Text(
            'Current Weight',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _buildUnitToggle(theme),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: TextField(
              controller: _currentWeightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                hintText: '0.0',
                suffixText: _selectedUnit,
                border: InputBorder.none,
                filled: false,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Your starting point for a better you.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildGoalStep(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Text(
            'Set your target weight',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _buildUnitToggle(theme),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: TextField(
              controller: _goalWeightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                hintText: '0.0',
                suffixText: _selectedUnit,
                border: InputBorder.none,
                filled: false,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Define what success looks like.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: _onNext,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 60),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            child: Text(
              _currentPage == 2 ? 'Let\'s Go!' : 'Continue',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          if (_currentPage > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
              child: Text(
                'Go Back',
                style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5)),
              ),
            )
          else
            const SizedBox(height: 48),
        ],
      ),
    );
  }

  bool _isValidWeight(double? weight) {
    if (weight == null) return false;
    if (_selectedUnit == 'kg') {
      return weight >= 20 && weight <= 600;
    } else {
      return weight >= 45 && weight <= 1300;
    }
  }

  void _onNext() async {
    if (_currentPage == 0) {
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutQuart);
    } else if (_currentPage == 1) {
      final weight = double.tryParse(_currentWeightCtrl.text);
      if (_isValidWeight(weight)) {
        _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutQuart);
      } else {
        Get.snackbar(
          'Invalid Weight',
          'Please enter a realistic weight (${_selectedUnit == 'kg' ? '20-600kg' : '45-1300lb'}).',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
        );
      }
    } else if (_currentPage == 2) {
      final goal = double.tryParse(_goalWeightCtrl.text);
      final current = double.tryParse(_currentWeightCtrl.text);
      
      if (_isValidWeight(goal)) {
        // Convert to kg for storage if needed, or just save unit pref
        double currentKg = current!;
        double goalKg = goal!;
        if (_selectedUnit == 'lb') {
          currentKg = currentKg * 0.453592;
          goalKg = goalKg * 0.453592;
        }

        // Clear existing weights to avoid "concatenation" of old data
        _weightController.weightList.clear();
        
        await _weightController.addWeightWithDate(currentKg, DateTime.now());
        await _weightController.setGoal(goalKg);
        await _weightController.updateWeightUnit(_selectedUnit);
        await PreferencesHelper.setFirstRunCompleted();
        Get.offAllNamed('/');
      } else {
        Get.snackbar(
          'Invalid Goal',
          'Please enter a realistic target weight.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
        );
      }
    }
  }
}
