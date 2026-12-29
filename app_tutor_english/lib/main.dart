import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/gdg_theme.dart';
import 'presentation/screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: EnglishVoiceTutorApp(),
    ),
  );
}

class EnglishVoiceTutorApp extends StatelessWidget {
  const EnglishVoiceTutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Lingua',
      debugShowCheckedModeBanner: false,
      theme: GDGTheme.lightTheme(),
      darkTheme: GDGTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: const MainNavigationScreen(),
    );
  }
}
