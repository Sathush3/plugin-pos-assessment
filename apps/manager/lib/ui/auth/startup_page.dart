import 'package:flutter/material.dart';

/// Holds the branded startup surface while the saved session is restored.
class StartupPage extends StatelessWidget {
  const StartupPage({super.key});

  static const route = '/startup';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      body: Center(
        child: Semantics(
          label: 'Plugin Manager',
          image: true,
          child: const Image(
            image: AssetImage('assets/branding/plugin_splash.png'),
            width: 240,
          ),
        ),
      ),
    );
  }
}
