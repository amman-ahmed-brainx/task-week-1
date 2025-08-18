import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared_features/theme/data/data_sources/themes.dart';
import '../../../../shared_features/theme/data/models/theme_model.dart';
import '../../../../shared_features/theme/view_models/bloc/theme_cubit.dart';

class ThemeSettingsPage extends StatelessWidget {
  const ThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Theme')),
      body: BlocBuilder<ThemeCubit, ThemeModel>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children:
                AppThemeData.themes.map((theme) {
                  IconData icon;
                  String subtitle;

                  switch (theme.themeMode) {
                    case ThemeMode.system:
                      icon = Icons.brightness_auto;
                      subtitle = 'Follow system settings';
                      break;
                    case ThemeMode.light:
                      icon = Icons.light_mode;
                      subtitle = 'Light theme';
                      break;
                    case ThemeMode.dark:
                      icon = Icons.dark_mode;
                      subtitle = 'Dark theme';
                      break;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildThemeCard(
                      context,
                      title: theme.name,
                      subtitle: subtitle,
                      icon: icon,
                      isSelected: state.themeMode == theme.themeMode,
                      onTap: () => context.read<ThemeCubit>().changeTheme(theme),
                    ),
                  );
                }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildThemeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: isSelected ? colorScheme.primaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? colorScheme.primary : Colors.grey.withOpacity(0.2), width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 28, color: isSelected ? colorScheme.primary : null),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isSelected ? colorScheme.primary : null)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 14, color: isSelected ? colorScheme.primary.withOpacity(0.8) : Colors.grey[600])),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
