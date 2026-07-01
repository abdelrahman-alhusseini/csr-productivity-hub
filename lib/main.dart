import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CsrHubApp());
}

class CsrHubApp extends StatelessWidget {
  const CsrHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CSR Productivity Hub',
      theme: AppTheme.lightTheme,
      home: const HomeShell(),
    );
  }
}
