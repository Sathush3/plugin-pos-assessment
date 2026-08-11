import 'package:flutter/material.dart';

/// Phase 0 placeholder for the PLUGIN POS web/tablet app.
///
/// Product features (menu, cart, Firebase connectivity) arrive in later
/// phases. This widget exists only to prove the app boots.
class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'PLUGIN POS',
      home: PosPlaceholderPage(),
    );
  }
}

/// Boot screen for the POS until real product screens land in later phases.
class PosPlaceholderPage extends StatelessWidget {
  const PosPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PLUGIN POS')),
      body: const Center(
        child: Text('PLUGIN POS - Phase 0 scaffold. Menu coming soon.'),
      ),
    );
  }
}
