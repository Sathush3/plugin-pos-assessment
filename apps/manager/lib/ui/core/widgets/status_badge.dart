import 'package:flutter/material.dart';

import 'package:manager/ui/core/theme/app_colors.dart';

/// Compact status label with an icon, text, and semantic color.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.icon,
    required this.label,
    required this.color,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Convenience badge for the availability state, using the semantic success
/// color (available) or error color (sold out) from the theme.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({required this.isAvailable, super.key});

  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final color = isAvailable
        ? Theme.of(context).extension<AppColors>()!.success
        : Theme.of(context).colorScheme.error;
    return StatusBadge(
      icon: isAvailable ? Icons.check_circle_outline : Icons.cancel_outlined,
      label: isAvailable ? 'Available' : 'Sold out',
      color: color,
    );
  }
}
