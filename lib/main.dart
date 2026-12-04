import 'package:flutter/material.dart';

import 'app/shell_scope.dart';
import 'app/theme.dart';
import 'data/app_state.dart';
import 'data/demo_license.dart';
import 'screens/identify_screen.dart';
import 'screens/lab_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/people_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FaceSdkDemoApp());
}

class FaceSdkDemoApp extends StatefulWidget {
  const FaceSdkDemoApp({super.key});

  @override
  State<FaceSdkDemoApp> createState() => _FaceSdkDemoAppState();
}

class _FaceSdkDemoAppState extends State<FaceSdkDemoApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.bootstrap(fallbackLicense: kDemoLicensePlaceholder);
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Identixia Face SDK',
        debugShowCheckedModeBanner: false,
        theme: FaceSdkTheme.light(),
        darkTheme: FaceSdkTheme.dark(),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _switchTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      OverviewScreen(),
      PeopleScreen(),
      IdentifyScreen(),
      LabScreen(),
      SettingsScreen(),
    ];

    return ShellScope(
      switchTab: _switchTab,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: _tab, children: pages),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _switchTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'People',
            ),
            NavigationDestination(
              icon: Icon(Icons.travel_explore_outlined),
              selectedIcon: Icon(Icons.travel_explore),
              label: 'Identify',
            ),
            NavigationDestination(
              icon: Icon(Icons.science_outlined),
              selectedIcon: Icon(Icons.science),
              label: 'SDK lab',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
