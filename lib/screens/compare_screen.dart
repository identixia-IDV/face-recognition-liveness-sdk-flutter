import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_state.dart';
import '../data/image_util.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  PickedImage? _a;
  PickedImage? _b;
  String _tplA = '';
  String _tplB = '';
  double? _similarity;
  bool _busy = false;
  String? _error;

  Future<void> _pick(bool isA) async {
    final picked = await ImageUtil.pick(ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      if (isA) {
        _a = picked;
        _tplA = '';
      } else {
        _b = picked;
        _tplB = '';
      }
      _similarity = null;
      _error = null;
      _busy = true;
    });
    try {
      final tpl = await IdentixiaFaceSdk.extractTemplate(picked.base64);
      setState(() {
        if (isA) {
          _tplA = tpl;
        } else {
          _tplB = tpl;
        }
        _busy = false;
        _error = tpl.isEmpty ? 'No face found in ${isA ? 'face A' : 'face B'}.' : null;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _busy = false;
      });
    }
  }

  Future<void> _compare() async {
    setState(() => _busy = true);
    try {
      final sim = await IdentixiaFaceSdk.compare(_tplA, _tplB);
      setState(() {
        _similarity = sim;
        _busy = false;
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
    final app = AppScope.of(context);
    final threshold = app.settings.matchThreshold;
    final ready = _tplA.isNotEmpty && _tplB.isNotEmpty && !_busy;

    return DetailScaffold(
      title: 'Compare (1:1)',
      subtitle: 'Extract a template from each face and score their similarity against your threshold.',
      bottomBar: FilledButton(
        onPressed: ready ? _compare : null,
        child: const Text('Compare faces'),
      ),
      children: [
        Row(
          children: [
            Expanded(child: _FacePicker(label: 'Face A', image: _a, hasTemplate: _tplA.isNotEmpty, onTap: () => _pick(true))),
            const SizedBox(width: 12),
            Expanded(child: _FacePicker(label: 'Face B', image: _b, hasTemplate: _tplB.isNotEmpty, onTap: () => _pick(false))),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Problem', detail: _error),
        if (_similarity != null) ...[
          VerdictBanner(
            verdict: _similarity! >= threshold ? Verdict.pass : Verdict.fail,
            title: _similarity! >= threshold ? 'Same person' : 'Different person',
            detail: 'Similarity ${_similarity!.toStringAsFixed(3)} · threshold ${threshold.toStringAsFixed(2)}',
          ),
          SurfaceCard(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _similarity!.clamp(0, 1).toDouble(),
                    minHeight: 8,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    color: _similarity! >= threshold
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 10),
                KeyValueRow(label: 'Similarity', value: _similarity!.toStringAsFixed(4)),
                KeyValueRow(label: 'Match threshold', value: threshold.toStringAsFixed(2)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FacePicker extends StatelessWidget {
  const _FacePicker({
    required this.label,
    required this.image,
    required this.hasTemplate,
    required this.onTap,
  });

  final String label;
  final PickedImage? image;
  final bool hasTemplate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: ImageCard(bytes: image?.bytes, label: 'Tap to pick', height: 150),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              hasTemplate ? Icons.check_circle : Icons.circle_outlined,
              size: 15,
              color: hasTemplate
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ],
    );
  }
}
