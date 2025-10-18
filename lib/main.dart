import 'package:fittrack/modules/home/HomeScreen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const FitTrackApp());
}

class FitTrackApp extends StatefulWidget {
  const FitTrackApp({super.key});

  @override
  State<FitTrackApp> createState() => _FitTrackAppState();
}

class _FitTrackAppState extends State<FitTrackApp> {
  ThemeMode _themeMode = ThemeMode.system; // default system theme

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitTrack',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF0066CC),
          secondary: Color(0xFF03A9F4),
          background: Colors.white,
          onPrimary: Colors.white,
          onBackground: Colors.black87,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2196F3),
          secondary: Color(0xFF03A9F4),
          background: Color(0xFF121212),
          onPrimary: Colors.white,
          onBackground: Colors.white70,
        ),
      ),
      home: HomeScreen(
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

// class HomeScreen extends StatelessWidget {
//   final VoidCallback onToggleTheme;
//   final bool isDarkMode;

//   const HomeScreen({
//     super.key,
//     required this.onToggleTheme,
//     required this.isDarkMode,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('FitTrack',textAlign: TextAlign.center,),
//         actions: [
//           IconButton(
//             icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
//             onPressed: onToggleTheme,
//           ),
//         ],
//       ),
//       body: const Center(
//         child: Text(
//           'Welcome to FitTrack!',
//           style: TextStyle(fontSize: 20),
//         ),
//       ),
//     );
//   }
// }
