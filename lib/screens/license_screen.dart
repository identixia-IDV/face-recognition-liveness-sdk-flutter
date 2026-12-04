import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class LicenseScreen extends StatefulWidget {
  const LicenseScreen({super.key});

  @override
  State<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends State<LicenseScreen> {
  late final TextEditingController _key;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _key = TextEditingController(text: AppScope.read(context).settings.licenseKey);
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    setState(() => _applying = true);
    await AppScope.read(context).applyLicense(_key.text.trim());
    if (!mounted) return;
    setState(() => _applying = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('License applied — engine restarted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final lic = app.license;
    final licensed = lic?.licensed ?? false;

    return DetailScaffold(
      title: 'License',
      bottomBar: FilledButton(
        onPressed: _applying ? null : _apply,
        child: _applying
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : const Text('Apply license & restart'),
      ),
      children: [
        VerdictBanner(
          verdict: licensed ? Verdict.pass : Verdict.fail,
          title: licensed ? 'Licensed' : 'Not licensed',
          detail: lic?.label.isNotEmpty == true ? lic!.label : 'Paste a key below to activate.',
        ),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Capabilities', eyebrow: 'Entitlements'),
              const SizedBox(height: 8),
              KeyValueRow(label: 'Level', value: lic == null ? '–' : '${lic.levelName} (${lic.level})'),
              KeyValueRow(label: 'Recognition', value: (lic?.recognition ?? false) ? 'Enabled' : 'Off'),
              KeyValueRow(label: 'Liveness', value: (lic?.liveness ?? false) ? 'Enabled' : 'Off'),
            ],
          ),
        ),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Machine code',
                eyebrow: 'This device',
                trailing: IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: app.machineCode.isEmpty
                      ? null
                      : () {
                          Clipboard.setData(ClipboardData(text: app.machineCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Machine code copied')),
                          );
                        },
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(
                app.machineCode.isEmpty ? '…' : app.machineCode,
                style: const TextStyle(fontFamily: 'monospace', height: 1.4),
              ),
            ],
          ),
        ),
        TextField(
          controller: _key,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'License key',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
