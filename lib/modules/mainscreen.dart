import 'package:flutter/material.dart';
import 'package:fitos/modules/home/weight_controller.dart';
import 'package:fitos/modules/home/home_screen.dart';
import 'package:fitos/modules/bmi_calorie/bmi_calorie_tab_screen.dart';
import 'package:fitos/modules/settings/settings_screen.dart';
import 'package:get/get.dart';

class MainNavigationScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const MainNavigationScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;
  final WeightController controller = Get.find();

  // Track if bottom sheet is open
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onToggleTheme: widget.onToggleTheme,
        isDarkMode: widget.isDarkMode,
      ),
      const BmiCalorieTabScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = widget.isDarkMode;

    final Color activeColor = theme.colorScheme.primary.withValues(alpha: 0.9);
    final Color inactiveColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return GestureDetector(
      onTap: () {
        // Close keyboard and bottom sheet if user taps outside
        FocusScope.of(context).unfocus();
        if (_isSheetOpen) Navigator.of(context).pop();
        _isSheetOpen = false;
      },
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: _screens[_currentIndex],
        ),

        floatingActionButton: _currentIndex == 0
            ? FloatingActionButton.extended(
                onPressed: () => showAddWeightDialog(context),
                icon: const Icon(Icons.add),
                label: const Text("Add Weight"),
                backgroundColor: activeColor,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            color: Colors.transparent,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 6,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavIcon(
                    context,
                    icon: Icons.track_changes_rounded,
                    label: 'Progress',
                    index: 0,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                  ),
                  const SizedBox(width: 80), // Space for FAB
                  _buildNavIcon(
                    context,
                    icon: Icons.fitness_center_rounded,
                    label: 'Tools',
                    index: 1,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final bool isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        // Close bottom sheet (if open) before switching tab
        if (_isSheetOpen) Navigator.of(context).pop();
        setState(() {
          _isSheetOpen = false;
          _currentIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 30,
          color: isActive ? activeColor : inactiveColor,
        ),
      ),
    );
  }

  void showAddWeightDialog(BuildContext context) async {
    final TextEditingController weightController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    _isSheetOpen = true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                24, // extra bottom space
            left: 20,
            right: 20,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        height: 4,
                        width: 40,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Text(
                      'Add Weight',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => selectedDate = picked);
                            }
                          },
                          child: const Text('Select Date'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        final weightText = weightController.text.trim();
                        if (weightText.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a weight')),
                          );
                          return;
                        }
                        final weight = double.tryParse(weightText);
                        if (weight != null && weight > 0 && weight < 500) {
                          controller.addWeightWithDate(weight, selectedDate);
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a valid weight (0-500 kg)')),
                          );
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save Weight'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ), // extra bottom space for visual comfort
                  ],
                );
              },
            ),
          ),
        );
      },
    );

    _isSheetOpen = false;
  }
}
