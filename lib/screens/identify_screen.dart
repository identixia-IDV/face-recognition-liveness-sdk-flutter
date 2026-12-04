import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_state.dart';
import '../data/face_ops.dart';
import '../data/image_util.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class IdentifyScreen extends StatefulWidget {
  const IdentifyScreen({super.key});

  @override
  State<IdentifyScreen> createState() => _IdentifyScreenState();
}

class _IdentifyScreenState extends State<IdentifyScreen> {
  PickedImage? _probe;
  List<Candidate>? _candidates;
  bool _busy = false;
  String? _error;

  Future<void> _run(ImageSource source) async {
    final app = AppScope.read(context);
    final picked = await ImageUtil.pick(source);
    if (picked == null) return;
    setState(() {
      _probe = picked;
      _candidates = null;
      _error = null;
      _busy = true;
    });
    try {
      final candidates = await FaceOps.identify(
        probeImageBase64: picked.base64,
        people: app.people,
        matchThreshold: app.settings.matchThreshold,
      );
      setState(() {
        _candidates = candidates;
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
    final hasRoster = app.people.isNotEmpty;

    return ScrollScreen(
      eyebrow: '1:N search',
      title: 'Identify',
      subtitle: hasRoster
          ? 'Search a probe face against all ${app.people.length} enrolled templates.'
          : 'Enrol some faces first — Identify searches against the on-device roster.',
      children: [
        ImageCard(bytes: _probe?.bytes, label: 'No probe yet'),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: !hasRoster || _busy ? null : () => _run(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: !hasRoster || _busy ? null : () => _run(ImageSource.gallery),
                icon: const Icon(Icons.travel_explore, size: 18),
                label: const Text('Identify'),
              ),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Identify failed', detail: _error),
        if (_candidates != null) _results(context, threshold),
      ],
    );
  }

  Widget _results(BuildContext context, double threshold) {
    final candidates = _candidates!;
    if (candidates.isEmpty) {
      return const VerdictBanner(
        verdict: Verdict.fail,
        title: 'No match',
        detail: 'No enrolled face scored above the match threshold.',
      );
    }
    final best = candidates.first;
    final pass = best.similarity >= threshold;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VerdictBanner(
          verdict: pass ? Verdict.pass : Verdict.fail,
          title: pass ? 'Match: ${best.tag}' : 'Below threshold',
          detail: 'Best similarity ${best.similarity.toStringAsFixed(3)} · threshold '
              '${threshold.toStringAsFixed(2)}',
        ),
        const SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Candidates', eyebrow: 'Ranked'),
              const SizedBox(height: 10),
              for (var i = 0; i < candidates.length; i++)
                _CandidateRow(
                  rank: i + 1,
                  candidate: candidates[i],
                  pass: candidates[i].similarity >= threshold,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CandidateRow extends StatelessWidget {
  const _CandidateRow({required this.rank, required this.candidate, required this.pass});
  final int rank;
  final Candidate candidate;
  final bool pass;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$rank', style: t.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(width: 12),
              Expanded(child: Text(candidate.tag, style: t.titleMedium)),
              Text(candidate.similarity.toStringAsFixed(3),
                  style: t.titleMedium?.copyWith(
                      color: pass ? scheme.secondary : scheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: candidate.similarity.clamp(0, 1).toDouble(),
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
              color: pass ? scheme.secondary : scheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
