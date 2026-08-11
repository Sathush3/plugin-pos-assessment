import 'package:flutter/material.dart';

import 'package:pos/ui/menu/menu_cubit.dart';

/// POS header: product title plus a clear live-stream status (text + icon +
/// color).
class PosHeader extends StatelessWidget {
  const PosHeader({
    required this.status,
    super.key,
  });

  final MenuState status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (status) {
      MenuLoading() => ('Connecting…', Icons.sync, Colors.orange),
      MenuLoaded() => ('Live', Icons.cloud_done_outlined, Colors.green),
      MenuFailure() => ('Offline', Icons.cloud_off_outlined, Colors.red),
      MenuInitial() => ('Connecting…', Icons.sync, Colors.orange),
    };

    return Material(
      elevation: 2,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Theme.of(context).colorScheme.surface,
        child: Row(
          children: [
            Icon(
              Icons.storefront,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'PLUGIN POS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Tooltip(
              message: 'Menu stream status',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(color: color, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
