import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';
import 'package:image_picker/image_picker.dart';

import '../data/image_util.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class AnalyzeScreen extends StatefulWidget {
  const AnalyzeScreen({super.key});

  @override
  State<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends State<AnalyzeScreen> {
  PickedImage? _image;
  FaceObservation? _face;
  bool _busy = false;
  String? _error;

  Future<void> _run(ImageSource source) async {
    final picked = await ImageUtil.pick(source);
    if (picked == null) return;
    setState(() {
      _image = picked;
      _face = null;
      _error = null;
      _busy = true;
    });
    try {
      final face = await IdentixiaFaceSdk.detectLargest(
        picked.base64,
        options: const DetectOptions(
          wantPose: true,
          wantDemographics: true,
          wantExpression: true,
          wantQuality: true,
          wantLandmarks: true,
          wantLiveness: true,
        ),
      );
      setState(() {
        _face = face;
        _busy = false;
        _error = face == null ? 'No face found.' : null;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = _face;
    return DetailScaffold(
      title: 'Analyze attributes',
      subtitle: 'Pose, age, gender, quality, liveness and landmarks from a single detection call.',
      children: [
        ImageCard(bytes: _image?.bytes, label: 'No photo yet'),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _run(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _run(ImageSource.gallery),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text('Analyze'),
              ),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'No result', detail: _error),
        if (f != null) ...[
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Attributes', eyebrow: 'Largest face'),
                const SizedBox(height: 8),
                KeyValueRow(label: 'Detection confidence', value: f.detectionConfidence.toStringAsFixed(2)),
                if (f.age >= 0) KeyValueRow(label: 'Age (est.)', value: '${f.age}'),
                if (f.genderLabel.isNotEmpty) KeyValueRow(label: 'Gender', value: f.genderLabel),
                if (f.qualityScore != null) KeyValueRow(label: 'Quality', value: f.qualityScore!.toStringAsFixed(2)),
                if (f.livenessScore != null) KeyValueRow(label: 'Liveness', value: f.livenessScore!.toStringAsFixed(2)),
              ],
            ),
          ),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Geometry', eyebrow: 'Pose & bounds'),
                const SizedBox(height: 8),
                if (f.yaw != null) KeyValueRow(label: 'Yaw', value: '${f.yaw!.toStringAsFixed(1)}°'),
                if (f.pitch != null) KeyValueRow(label: 'Pitch', value: '${f.pitch!.toStringAsFixed(1)}°'),
                if (f.roll != null) KeyValueRow(label: 'Roll', value: '${f.roll!.toStringAsFixed(1)}°'),
                KeyValueRow(label: 'Landmarks', value: '${f.landmarks.length} points'),
                KeyValueRow(
                  label: 'Bounds',
                  value: '${_i(f.bounds['left'])},${_i(f.bounds['top'])} · '
                      '${_i(f.bounds['right'])},${_i(f.bounds['bottom'])}',
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _i(num? v) => (v ?? 0).round().toString();
}
