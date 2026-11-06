import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'ui/app_theme.dart';
import 'ui/launch_reveal.dart';

class BillCheckerApp extends StatelessWidget {
  const BillCheckerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Electricity Bill Pakistan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LaunchReveal(child: HomeScreen()),
    );
  }
}
