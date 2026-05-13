import 'package:fitos/modules/home/weight_controller.dart';
import 'package:fitos/modules/mainscreen.dart';
import 'package:fitos/modules/onboarding/onboarding_screen.dart';
import 'package:fitos/utils/app_theme.dart';
import 'package:fitos/utils/preferences_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inject WeightController globally so it's available everywhere
  Get.put(WeightController());
  
  final bool firstRun = await PreferencesHelper.isFirstRun();
  runApp(FitTrackApp(initialRoute: firstRun ? '/onboarding' : '/'));
}

class FitTrackApp extends StatefulWidget {
  final String initialRoute;
  const FitTrackApp({super.key, required this.initialRoute});

  @override
  State<FitTrackApp> createState() => _FitTrackAppState();
}

class _FitTrackAppState extends State<FitTrackApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Fitos',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      initialRoute: widget.initialRoute,
      getPages: [
        GetPage(
          name: '/',
          page: () => MainNavigationScreen(
            onToggleTheme: _toggleTheme,
            isDarkMode: _themeMode == ThemeMode.dark,
          ),
        ),
        GetPage(
          name: '/onboarding',
          page: () => const OnboardingScreen(),
        ),
      ],
    );
  }
}
