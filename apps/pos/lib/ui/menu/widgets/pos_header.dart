import 'package:flutter/material.dart';

import 'package:pos/ui/core/widgets/theme_mode_control.dart';
import 'package:pos/ui/menu/menu_cubit.dart';

/// POS header with branding, live-stream status, and theme selection.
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
            const Flexible(
              child: Text(
                'PLUG-IN PROMOTIONS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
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
            const SizedBox(width: 8),
            const ThemeModeControl(),
          ],
        ),
      ),
    );
  }
}
