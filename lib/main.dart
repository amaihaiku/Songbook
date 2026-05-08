import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/state/settings_provider.dart';
import 'package:app/core/parser/chordpro_parser.dart';
import 'package:app/features/live_mode/views/live_view.dart';
import 'package:app/features/edit_mode/views/edit_view.dart';
import 'package:app/features/setup_mode/views/setup_view.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/l10n/app_localizations.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Songbook Pro',
      theme: AppTheme.paperTheme,
      darkTheme: AppTheme.midnightTheme,
      themeMode: settings.themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hu'),
      ],
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Navigation: 0 = Live, 1 = Setup
  int _currentIndex = 0;

  // Mock Data
  String _mockSongContent = '''
{title: Onnara Songbook Demo}
{artist: Gemini & Jules}
{key: G}
{tempo: 120}

{sot}
E|---3---0---2---
B|---0---1---3---
G|---0---0---2---
{eot}

[G]This is the [C]first verse of our [D]app.
[G]The chords should be [C]perfectly [D]aligned.

{start_of_chorus}
[C]Oh Jules, [G]build it [D]great,
[C]With Apple [G]style, it's [D]our fate!
{end_of_chorus}
''';

  late ParsedSong _parsedSong;

  @override
  void initState() {
    super.initState();
    _parsedSong = ChordProParser.parse(_mockSongContent);
  }

  void _updateSong(String content) {
    setState(() {
      _mockSongContent = content;
      _parsedSong = ChordProParser.parse(content);
    });
  }

  void _navigateToEdit() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditView(
          initialContent: _mockSongContent,
          onSave: _updateSong,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    Widget body;
    if (_currentIndex == 0) {
      body = LiveView(
        song: _parsedSong,
        onEdit: _navigateToEdit,
      );
    } else {
      body = const SetupView();
    }

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.library_music),
                  label: Text('Live'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings),
                  label: Text('Setup'),
                ),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Live',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Setup',
          ),
        ],
      ),
    );
  }
}
