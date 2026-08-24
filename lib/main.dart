import 'package:flutter/material.dart';

import 'screens/email_templates_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const EmailTemplateApp());
}

class EmailTemplateApp extends StatelessWidget {
  const EmailTemplateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Email Template Generator',
      theme: AppTheme.darkTheme,
      home: const StandaloneEmailTemplateShell(),
    );
  }
}

class StandaloneEmailTemplateShell extends StatelessWidget {
  const StandaloneEmailTemplateShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1500),
              child: const EmailTemplatesScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
