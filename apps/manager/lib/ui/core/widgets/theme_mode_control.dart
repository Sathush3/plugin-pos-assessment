import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';

/// Compact System / Light / Dark selector backed by [ThemeCubit].
class ThemeModeControl extends StatelessWidget {
  const ThemeModeControl({super.key});

  static const Map<AppThemeMode, IconData> _iconFor = {
    AppThemeMode.system: Icons.brightness_auto_outlined,
    AppThemeMode.light: Icons.light_mode_outlined,
    AppThemeMode.dark: Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ThemeCubit>();
    final current = cubit.state;
    return Semantics(
      label: 'Theme: ${current.storageValue}',
      button: true,
      child: Tooltip(
        message: 'Theme: ${current.storageValue}',
        child: PopupMenuButton<AppThemeMode>(
          icon: Icon(_iconFor[current]),
          tooltip: 'Select theme',
          initialValue: current,
          onSelected: (mode) {
            if (mode != current) {
              cubit.setMode(mode);
            }
          },
          itemBuilder: (context) => [
            for (final mode in AppThemeMode.values)
              PopupMenuItem<AppThemeMode>(
                value: mode,
                child: Row(
                  children: [
                    Icon(
                      _iconFor[mode],
                      size: 18,
                      color: mode == current
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Text(_label(mode)),
                    if (mode == current)
                      const Padding(
                        padding: EdgeInsets.only(left: 10),
                        child: Icon(Icons.check, size: 16),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _label(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => 'System',
      AppThemeMode.light => 'Light',
      AppThemeMode.dark => 'Dark',
    };
  }
}
