import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/journey_progress.dart';
import 'providers/providers.dart';
import 'screens/home_screen.dart';
import 'screens/journey_map_screen.dart';
import 'screens/real_map_screen.dart';
import 'widgets/random_event_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: WanderQuestApp()));
}

class WanderQuestApp extends StatelessWidget {
  const WanderQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WanderQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFC9A84C),
          secondary: Color(0xFF4CAF50),
          surface: Color(0xFF16213E),
          onPrimary: Colors.black,
          onSurface: Color(0xFFE8DCC8),
        ),
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF0D0D1A),
          indicatorColor: const Color(0xFFC9A84C).withOpacity(0.18),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(color: Color(0xFF9E9E9E), fontSize: 11),
          ),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: Color(0xFFC9A84C));
            }
            return const IconThemeData(color: Color(0xFF5A6A8A));
          }),
        ),
        useMaterial3: true,
      ),
      home: const _MainShell(),
    );
  }
}

class _MainShell extends ConsumerStatefulWidget {
  const _MainShell();

  @override
  ConsumerState<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<_MainShell> {
  int _index = 0;

  static const _screens = [
    JourneyMapScreen(),
    RealMapScreen(),
    HomeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Listen for random events and show the sheet whenever one fires.
    ref.listen<JourneyProgress>(progressProvider, (_, next) {
      final event =
          ref.read(progressProvider.notifier).consumePendingEvent();
      if (event != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) RandomEventSheet.show(context, event);
        });
      }
    });

    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Journey',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Real Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}
