import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_state.dart';
import '../data/image_util.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class LivenessScreen extends StatefulWidget {
  const LivenessScreen({super.key});

  @override
  State<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends State<LivenessScreen> {
  PickedImage? _image;
  Map<String, dynamic>? _result;
  bool _busy = false;
  String? _error;

  /// Run the SDK's own liveness screen: same camera UX as the native samples.
  Future<void> _runNativeFlow() async {
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _image = null;
    });
    try {
      final flow = await IdentixiaFaceSdk.startLivenessFlow(
        livenessThreshold: AppScope.read(context).settings.livenessThreshold,
      );
      if (!mounted) return;
      if (flow.isCancelled) {
        setState(() => _busy = false);
        return;
      }
      if (flow.isFailure) {
        setState(() {
          _error = '${flow.error} · ${flow.message}';
          _busy = false;
        });
        return;
      }
      setState(() {
        _result = flow.value;
        _busy = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _busy = false;
        });
      }
    }
  }

  Future<void> _run(ImageSource source) async {
    final picked = await ImageUtil.pick(source);
    if (picked == null) return;
    setState(() {
      _image = picked;
      _result = null;
      _error = null;
      _busy = true;
    });
    try {
      final result = await IdentixiaFaceSdk.checkLiveness(picked.base64);
      setState(() {
        _result = result;
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _busy = false;
      });
    }
  }

  double? get _score {
    final r = _result;
    if (r == null) return null;
    final v = r['score'] ?? r['livenessScore'] ?? r['liveness'];
    return v is num ? v.toDouble() : null;
  }

  double? get _quality {
    final v = _result?['quality'] ?? _result?['qualityScore'];
    return v is num ? v.toDouble() : null;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final threshold = app.settings.livenessThreshold;
    final score = _score;
    final live = score != null && score >= threshold;

    return DetailScaffold(
      title: 'Passive liveness',
      subtitle: 'Score a real face against a printed photo or a screen replay, with image quality.',
      children: [
        ImageCard(bytes: _image?.bytes, label: 'No photo yet'),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _runNativeFlow,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _run(ImageSource.gallery),
                icon: const Icon(Icons.sensors, size: 18),
                label: const Text('Check'),
              ),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Liveness failed', detail: _error),
        if (_result != null) ...[
          VerdictBanner(
            verdict: score == null ? Verdict.unknown : (live ? Verdict.pass : Verdict.fail),
            title: score == null
                ? 'No score returned'
                : (live ? 'Live face' : 'Spoof / not live'),
            detail: score == null
                ? null
                : 'Score ${score.toStringAsFixed(3)} · threshold ${threshold.toStringAsFixed(2)}',
          ),
          if (score != null || _quality != null)
            SurfaceCard(
              child: Column(
                children: [
                  if (score != null) KeyValueRow(label: 'Liveness score', value: score.toStringAsFixed(4)),
                  if (_quality != null) KeyValueRow(label: 'Image quality', value: _quality!.toStringAsFixed(3)),
                  KeyValueRow(label: 'Live threshold', value: threshold.toStringAsFixed(2)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
