import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import '../ui/components.dart';
import '../ui/live_camera.dart';
import '../ui/scaffolds.dart';

/// The low-level frame path: hand each camera frame straight to detect /
/// detectLargest / extractTemplate with no gallery in between.
class FrameLabScreen extends StatefulWidget {
  const FrameLabScreen({super.key});

  @override
  State<FrameLabScreen> createState() => _FrameLabScreenState();
}

class _FrameLabScreenState extends State<FrameLabScreen> {
  int _faceCount = 0;
  FaceObservation? _largest;
  String _lastB64 = '';
  int _templateBytes = 0;
  bool _extracting = false;

  Future<void> _onFrame(CamFrame frame) async {
    _lastB64 = frame.base64;
    try {
      final faces = await IdentixiaFaceSdk.detect(
        frame.base64,
        options: const DetectOptions(wantQuality: true, wantPose: true),
      );
      if (!mounted) return;
      setState(() {
        _faceCount = faces.length;
        _largest = faces.isEmpty
            ? null
            : faces.reduce((a, b) => _area(a) >= _area(b) ? a : b);
      });
    } catch (_) {}
  }

  double _area(FaceObservation f) {
    final w = (f.bounds['right'] ?? 0) - (f.bounds['left'] ?? 0);
    final h = (f.bounds['bottom'] ?? 0) - (f.bounds['top'] ?? 0);
    return (w * h).toDouble();
  }

  Future<void> _extract() async {
    if (_lastB64.isEmpty) return;
    setState(() => _extracting = true);
    try {
      final tpl = await IdentixiaFaceSdk.extractTemplate(_lastB64);
      if (mounted) setState(() => _templateBytes = tpl.length);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _extracting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = _largest;
    return DetailScaffold(
      title: 'Frame operations',
      subtitle: 'Live detect, largest-face selection and template extraction on raw frames.',
      children: [
        LiveCameraView(onFrame: _onFrame),
        SurfaceCard(
          child: Row(
            children: [
              Expanded(child: MetricTile(label: 'Faces', value: '$_faceCount')),
              Expanded(
                child: MetricTile(
                  label: 'Top conf.',
                  value: f == null ? '–' : f.detectionConfidence.toStringAsFixed(2),
                ),
              ),
              Expanded(
                child: MetricTile(
                  label: 'Quality',
                  value: f?.qualityScore == null ? '–' : f!.qualityScore!.toStringAsFixed(2),
                ),
              ),
            ],
          ),
        ),
        if (f != null)
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Largest face', eyebrow: 'detectLargest'),
                const SizedBox(height: 8),
                if (f.yaw != null)
                  KeyValueRow(
                    label: 'Pose (yaw/pitch/roll)',
                    value: '${f.yaw!.toStringAsFixed(0)}° / '
                        '${f.pitch?.toStringAsFixed(0) ?? '–'}° / '
                        '${f.roll?.toStringAsFixed(0) ?? '–'}°',
                  ),
                KeyValueRow(
                  label: 'Bounds',
                  value: '${(f.bounds['left'] ?? 0).round()},${(f.bounds['top'] ?? 0).round()} · '
                      '${(f.bounds['right'] ?? 0).round()},${(f.bounds['bottom'] ?? 0).round()}',
                ),
                if (_templateBytes > 0)
                  KeyValueRow(label: 'Template', value: '$_templateBytes B (base64)'),
              ],
            ),
          ),
        FilledButton.icon(
          onPressed: _extracting || _lastB64.isEmpty ? null : _extract,
          icon: _extracting
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.fingerprint, size: 18),
          label: const Text('Extract template from frame'),
        ),
      ],
    );
  }
}
