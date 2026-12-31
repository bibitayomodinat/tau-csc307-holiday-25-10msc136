import 'package:material_ui/material_ui.dart';

import 'screens/student_profile_screen.dart';
import 'theme/app_theme.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _StudentIdAppState();
}

class _StudentIdAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _setThemeMode(bool isDarkMode) {
    setState(() => _isDarkMode = isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student ID',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: StudentProfileScreen(
        isDarkMode: _isDarkMode,
        onThemeChanged: _setThemeMode,
      ),
    );
  }
}
