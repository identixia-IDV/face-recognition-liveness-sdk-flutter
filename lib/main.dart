import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';
import 'package:image_picker/image_picker.dart';

import 'app/theme.dart';
import 'data/demo_license.dart';
import 'data/people_store.dart';
import 'screens/overview_screen.dart';
import 'screens/people_screen.dart';
import 'screens/identify_screen.dart';
import 'screens/lab_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await IdentixiaFaceSdk.initialize(licenseKey: kDemoLicensePlaceholder);
  runApp(const FaceSdkDemoApp());
}

class FaceSdkDemoApp extends StatelessWidget {
  const FaceSdkDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Face SDK Flutter',
      theme: FaceSdkTheme.light(),
      home: const HomeShell(),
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
  final _people = PeopleStore();

  Future<String?> _pickPhotoB64() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return null;
    final bytes = await File(file.path).readAsBytes();
    return base64Encode(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const OverviewScreen(),
      PeopleScreen(store: _people, pickPhoto: _pickPhotoB64),
      IdentifyScreen(store: _people, pickPhoto: _pickPhotoB64),
      LabScreen(pickPhoto: _pickPhotoB64),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'People'),
          NavigationDestination(icon: Icon(Icons.fingerprint), label: 'Identify'),
          NavigationDestination(icon: Icon(Icons.science_outlined), label: 'Lab'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}