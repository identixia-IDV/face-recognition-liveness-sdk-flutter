import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import '../data/app_state.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

/// Active liveness, run by the SDK's own native screen.
///
/// The challenge prompts, coaching and verdict come from facesdk-ui / IdentixiaFaceUI,
/// so this looks and behaves exactly like the Android and iOS samples — there is no
/// second implementation of the camera UX to drift.
class ActiveLivenessScreen extends StatefulWidget {
  const ActiveLivenessScreen({super.key});

  @override
  State<ActiveLivenessScreen> createState() => _ActiveLivenessScreenState();
}

class _ActiveLivenessScreenState extends State<ActiveLivenessScreen> {
  FaceFlowResult? _result;
  bool _busy = false;
  String? _error;

  Future<void> _run() async {
    final app = AppScope.read(context);
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await IdentixiaFaceSdk.startActiveLivenessFlow(
        livenessThreshold: app.settings.livenessThreshold,
      );
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;

    return DetailScaffold(
      title: 'Active liveness',
      subtitle:
          'Blink, smile and turn on the SDK’s own challenge screen — the same UI the native apps use.',
      bottomBar: FilledButton.icon(
        onPressed: _busy ? null : _run,
        icon: _busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.gesture, size: 18),
        label: Text(result == null ? 'Start session' : 'Run again'),
      ),
      children: [
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Could not start', detail: _error),
        if (result != null) ..._outcome(result),
        if (result == null && _error == null)
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Challenge-response',
                  eyebrow: 'Native flow',
                  subtitle:
                      'The SDK asks for a short sequence of actions and scores passive liveness underneath.',
                ),
                const SizedBox(height: 14),
                _bullet(context, 'Prompts, coaching and the verdict are drawn by the SDK'),
                _bullet(context, 'Backing out is reported as cancelled, not an error'),
                _bullet(context, 'Thresholds follow your Settings'),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _outcome(FaceFlowResult result) {
    if (result.isCancelled) {
      return [
        const VerdictBanner(
          verdict: Verdict.unknown,
          title: 'Cancelled',
          detail: 'The session was closed before it finished.',
        ),
      ];
    }
    if (result.isFailure) {
      return [
        VerdictBanner(
          verdict: Verdict.fail,
          title: 'Active liveness failed',
          detail: '${result.error} · ${result.message}',
        ),
      ];
    }

    final passed = result.passed ?? false;
    final score = (result.value['passiveScore'] as num?)?.toDouble();
    return [
      VerdictBanner(
        verdict: passed ? Verdict.pass : Verdict.fail,
        title: passed ? 'Live person' : 'Not verified',
        detail: 'Failure: ${result.value['failure'] ?? '—'}',
      ),
      SurfaceCard(
        child: Column(
          children: [
            KeyValueRow(label: 'Passed', value: passed ? 'Yes' : 'No'),
            if (score != null)
              KeyValueRow(label: 'Passive score', value: score.toStringAsFixed(3)),
            KeyValueRow(
              label: 'Passive gate',
              value: (result.value['passivePassed'] == true) ? 'Pass' : 'Fail',
            ),
            KeyValueRow(
              label: 'Samples',
              value: '${result.value['passiveSamples'] ?? 0}',
            ),
          ],
        ),
      ),
    ];
  }

  Widget _bullet(BuildContext context, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 18, color: scheme.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35)),
          ),
        ],
      ),
    );
  }
}
