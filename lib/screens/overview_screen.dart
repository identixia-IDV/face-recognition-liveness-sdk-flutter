import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  SdkStatus? _status;
  SdkCapabilities? _caps;
  SdkVersionInfo? _version;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final status = await IdentixiaFaceSdk.getStatus();
    final caps = await IdentixiaFaceSdk.getCapabilities();
    final ver = await IdentixiaFaceSdk.getVersionInfo();
    if (!mounted) return;
    setState(() {
      _status = status;
      _caps = caps;
      _version = ver;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Overview', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: const Text('Engine status'),
            subtitle: Text(_status?.status ?? '…'),
          ),
        ),
        if (_caps != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Detection ${_caps!.detection} · Recognition ${_caps!.recognition} · '
                'Liveness ${_caps!.passiveLiveness} · Tracker ${_caps!.tracking}',
              ),
            ),
          ),
        if (_version != null)
          Card(
            child: ListTile(
              title: Text('SDK ${_version!.sdkVersion}'),
              subtitle: Text('Model ${_version!.modelId} · template v${_version!.templateFormatVersion}'),
            ),
          ),
        FilledButton(onPressed: _refresh, child: const Text('Refresh')),
      ],
    );
  }
}