import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo_license.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _controller = TextEditingController(text: kDemoLicensePlaceholder);
  String _machineCode = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('facesdk_license');
    if (saved != null) _controller.text = saved;
    _machineCode = await IdentixiaFaceSdk.getMachineCode();
    if (mounted) setState(() {});
  }

  Future<void> _apply() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('facesdk_license', _controller.text.trim());
    await IdentixiaFaceSdk.close();
    await IdentixiaFaceSdk.initialize(licenseKey: _controller.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('License applied')));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: 'License key',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _apply, child: const Text('Apply license')),
        const SizedBox(height: 24),
        Text('Machine code', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SelectableText(_machineCode.isEmpty ? '…' : _machineCode),
      ],
    );
  }
}