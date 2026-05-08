import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/state/settings_provider.dart';

class SetupView extends ConsumerWidget {
  const SetupView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode (Midnight)'),
            value: settings.themeMode == ThemeMode.dark,
            onChanged: (val) {
              ref.read(settingsProvider.notifier).setThemeMode(
                val ? ThemeMode.dark : ThemeMode.light,
              );
            },
          ),
          ListTile(
            title: const Text('Notation System'),
            trailing: DropdownButton<NotationSystem>(
              value: settings.notationSystem,
              onChanged: (NotationSystem? newValue) {
                if (newValue != null) {
                  ref.read(settingsProvider.notifier).setNotationSystem(newValue);
                }
              },
              items: const [
                DropdownMenuItem(
                  value: NotationSystem.international,
                  child: Text('International (B, Bb)'),
                ),
                DropdownMenuItem(
                  value: NotationSystem.hungarian,
                  child: Text('Hungarian/German (H, B)'),
                ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Font Size'),
            subtitle: Slider(
              value: settings.fontSize,
              min: 12.0,
              max: 36.0,
              divisions: 24,
              label: settings.fontSize.round().toString(),
              onChanged: (val) {
                ref.read(settingsProvider.notifier).setFontSize(val);
              },
            ),
          ),
        ],
      ),
    );
  }
}
