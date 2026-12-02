import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

class LabScreen extends StatefulWidget {
  const LabScreen({super.key, required this.pickPhoto});

  final Future<String?> Function() pickPhoto;

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  String _output = 'Run detect / liveness / compare probes on a still photo.';

  Future<void> _detect() async {
    final b64 = await widget.pickPhoto();
    if (b64 == null) return;
    final faces = await IdentixiaFaceSdk.detect(
      b64,
      options: const DetectOptions(wantPose: true, wantQuality: true, wantDemographics: true),
    );
    setState(() => _output = 'Faces: ${faces.length}\n${jsonEncode(faces.map((f) => f.bounds).toList())}');
  }

  Future<void> _liveness() async {
    final b64 = await widget.pickPhoto();
    if (b64 == null) return;
    final r = await IdentixiaFaceSdk.checkLiveness(b64);
    setState(() => _output = const JsonEncoder.withIndent('  ').convert(r));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Lab', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(onPressed: _detect, child: const Text('Detect')),
              FilledButton(onPressed: _liveness, child: const Text('Liveness')),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: SingleChildScrollView(child: SelectableText(_output))),
        ],
      ),
    );
  }
}