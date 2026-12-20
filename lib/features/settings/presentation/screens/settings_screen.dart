import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Оформление',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),

          // Theme selection radio tiles
          RadioListTile<ThemeMode>(
            title: const Text('Системная тема'),
            subtitle: const Text('Следовать настройкам устройства'),
            secondary: const Icon(Icons.brightness_auto_rounded),
            value: ThemeMode.system,
            groupValue: themeMode,
            onChanged: (val) {
              if (val != null) themeNotifier.setThemeMode(val);
            },
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Светлая тема'),
            secondary: const Icon(Icons.light_mode_rounded),
            value: ThemeMode.light,
            groupValue: themeMode,
            onChanged: (val) {
              if (val != null) themeNotifier.setThemeMode(val);
            },
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Тёмная тема'),
            secondary: const Icon(Icons.dark_mode_rounded),
            value: ThemeMode.dark,
            groupValue: themeMode,
            onChanged: (val) {
              if (val != null) themeNotifier.setThemeMode(val);
            },
          ),

          const Divider(),

          // About app section
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('О приложении'),
            subtitle: Text('Period — планировщик периодических задач v1.0.0'),
          ),
        ],
      ),
    );
  }
}
