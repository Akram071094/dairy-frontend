import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/dashboard/screens/dashboard_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DashboardScreen(),
    );
  }
}
