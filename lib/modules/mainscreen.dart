import 'package:flutter/material.dart';
import 'package:fitos/utils/preferences_helper.dart';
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
    final String currentUnit = await PreferencesHelper.getWeightUnit();

    _isSheetOpen = true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 12,
          ),
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                final theme = Theme.of(context);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        height: 5,
                        width: 50,
                        margin: const EdgeInsets.only(bottom: 24),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Text(
                      'Log Weight',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Keeping a consistent log helps track your progress.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: weightController,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Weight',
                        suffixText: currentUnit,
                        prefixIcon: const Icon(Icons.monitor_weight_rounded),
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          builder: (context, child) {
                            return Theme(
                              data: theme.copyWith(
                                colorScheme: theme.colorScheme.copyWith(
                                  primary: theme.colorScheme.primary,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_month_rounded, color: theme.colorScheme.primary),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date of entry',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "${selectedDate.day} ${_getMonth(selectedDate.month)} ${selectedDate.year}",
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () async {
                        final weightText = weightController.text.trim();
                        if (weightText.isEmpty) {
                          Get.snackbar('Error', 'Please enter a weight', snackPosition: SnackPosition.BOTTOM);
                          return;
                        }
                        final weight = double.tryParse(weightText);
                        
                        // Validation limits
                        bool isValid = false;
                        if (currentUnit == 'kg') {
                          isValid = weight != null && weight >= 20 && weight <= 600;
                        } else {
                          isValid = weight != null && weight >= 45 && weight <= 1300;
                        }

                        if (isValid) {
                          double finalWeight = weight!;
                          // Store in KG internally if needed, but the current controller 
                          // likely expects whatever the user enters? 
                          // Looking at weight_controller, it doesn't seem to care.
                          // However, it's better to store KG internally if the user 
                          // can switch units later.
                          if (currentUnit == 'lb') {
                            finalWeight = finalWeight * 0.453592;
                          }

                          controller.addWeightWithDate(finalWeight, selectedDate);
                          Navigator.pop(context);
                        } else {
                          Get.snackbar(
                            'Invalid Weight', 
                            'Please enter a realistic weight (${currentUnit == 'kg' ? '20-600kg' : '45-1300lb'})',
                            snackPosition: SnackPosition.BOTTOM
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text('Save Entry', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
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

  String _getMonth(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
