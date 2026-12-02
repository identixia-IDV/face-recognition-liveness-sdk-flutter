import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import '../data/people_store.dart';

class IdentifyScreen extends StatefulWidget {
  const IdentifyScreen({super.key, required this.store, required this.pickPhoto});

  final PeopleStore store;
  final Future<String?> Function() pickPhoto;

  @override
  State<IdentifyScreen> createState() => _IdentifyScreenState();
}

class _IdentifyScreenState extends State<IdentifyScreen> {
  String _log = 'Pick a probe photo to run 1:N identify.';

  Future<void> _run() async {
    final b64 = await widget.pickPhoto();
    if (b64 == null) return;
    final people = await widget.store.load();
    final gallery = people
        .map((p) => {
              'subjectId': p.id,
              'tag': p.name,
              'templates': [p.templateB64],
            })
        .toList();
    final result = await IdentixiaFaceSdk.identify(
      probeImageBase64: b64,
      gallery: gallery,
    );
    final candidates = (result['candidates'] as List?)?.cast<Map>() ?? [];
    final best = candidates.isEmpty ? null : candidates.first;
    setState(() {
      _log = best == null
          ? 'No match above threshold.'
          : 'Best: ${best['tag']} · ${(best['similarity'] as num).toStringAsFixed(3)}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Identify', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          FilledButton(onPressed: _run, child: const Text('Identify from gallery photo')),
          const SizedBox(height: 16),
          Expanded(child: SingleChildScrollView(child: Text(_log))),
        ],
      ),
    );
  }
}