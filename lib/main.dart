// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/timer_controller.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ctrl = TimerController();
  await ctrl.init();
  runApp(
    ChangeNotifierProvider.value(
      value: ctrl,
      child: const TimeBudgetApp(),
    ),
  );
}

class TimeBudgetApp extends StatelessWidget {
  const TimeBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Time Budget',
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}