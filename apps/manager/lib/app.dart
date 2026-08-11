import 'package:flutter/material.dart';

/// Phase 0 placeholder for the PLUGIN POS Manager phone app.
///
/// Product features (authentication, menu management) arrive in later phases.
/// This widget exists only to prove the app boots.
class ManagerApp extends StatelessWidget {
  const ManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'PLUGIN POS Manager',
      home: ManagerPlaceholderPage(),
    );
  }
}

/// Boot screen for the Manager until real product screens land in later
/// phases.
class ManagerPlaceholderPage extends StatelessWidget {
  const ManagerPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PLUGIN POS Manager')),
      body: const Center(
        child: Text(
          'PLUGIN POS Manager - Phase 0 scaffold. Login coming soon.',
        ),
      ),
    );
  }
}
