import 'package:flutter/material.dart';

import '../app/shell_scope.dart';
import '../data/app_state.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';
import 'analyze_screen.dart';
import 'active_liveness_screen.dart';
import 'compare_screen.dart';
import 'enroll_screen.dart';
import 'license_screen.dart';
import 'liveness_screen.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final shell = ShellScope.of(context);

    void push(Widget screen) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    }

    void requireReady(VoidCallback action) {
      if (app.status.isReady) {
        action();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Engine not ready — fix the license first.')),
      );
      push(const LicenseScreen());
    }

    return ScrollScreen(
      eyebrow: 'Identixia · on-device',
      title: 'Face recognition and liveness',
      subtitle:
          'Every template, image and score in this app stays on the phone. Nothing is sent to Identixia.',
      leading: Image.asset('assets/identixia_logo.png', height: 26),
      children: [
        _EngineCard(app: app, onLicense: () => push(const LicenseScreen())),
        const SizedBox(height: 10),
        const SectionHeader(title: 'Start here', eyebrow: 'Actions'),
        const SizedBox(height: 4),
        ActionRow(
          icon: Icons.person_add_alt_1,
          title: 'Enroll a face',
          body: 'Detect, extract a template and check for duplicates before saving.',
          onTap: () => requireReady(() => push(const EnrollScreen())),
        ),
        ActionRow(
          icon: Icons.travel_explore,
          title: 'Identify (1:N)',
          body: 'Search every enrolled face, from the camera or from a photo.',
          onTap: () => requireReady(() => shell.switchTab(Tabs.identify)),
        ),
        ActionRow(
          icon: Icons.sensors,
          title: 'Passive liveness',
          body: 'Score a real face against a photo or a screen — with image quality.',
          onTap: () => requireReady(() => push(const LivenessScreen())),
        ),
        ActionRow(
          icon: Icons.gesture,
          title: 'Active liveness',
          body: 'Blink, smile, turn — challenge and response, with passive scoring underneath.',
          onTap: () => requireReady(() => push(const ActiveLivenessScreen())),
        ),
        ActionRow(
          icon: Icons.auto_awesome,
          title: 'Analyze attributes',
          body: 'Pose, age, gender, expression, quality and landmarks in one call.',
          onTap: () => requireReady(() => push(const AnalyzeScreen())),
        ),
        ActionRow(
          icon: Icons.compare_arrows,
          title: 'Compare two faces (1:1)',
          body: 'Two templates, one similarity score against your threshold.',
          onTap: () => requireReady(() => push(const CompareScreen())),
        ),
        const SizedBox(height: 10),
        _DeviceCard(app: app, onChange: () => shell.switchTab(Tabs.settings)),
        _LabCard(onOpen: () => requireReady(() => shell.switchTab(Tabs.lab))),
      ],
    );
  }
}

class _EngineCard extends StatelessWidget {
  const _EngineCard({required this.app, required this.onLicense});

  final AppState app;
  final VoidCallback onLicense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final ready = app.status.isReady;
    final starting = app.status.isStarting;
    final verdict = ready ? Verdict.pass : (starting ? Verdict.unknown : Verdict.fail);
    final lic = app.license;

    return SurfaceCard(
      color: ready || starting ? scheme.surfaceContainerLowest : scheme.errorContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: verdict.dot(scheme), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow('Engine'),
                    const SizedBox(height: 4),
                    Text(app.status.label, style: t.titleMedium),
                  ],
                ),
              ),
              if (starting)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                text: (lic?.recognition ?? false) ? 'Recognition' : 'No recognition',
                verdict: (lic?.recognition ?? false) ? Verdict.pass : Verdict.fail,
              ),
              StatusPill(
                text: (lic?.liveness ?? false) ? 'Liveness' : 'No liveness',
                verdict: (lic?.liveness ?? false) ? Verdict.pass : Verdict.fail,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Tag(lic?.label.isNotEmpty == true ? lic!.label : 'Unlicensed')),
              TextButton(onPressed: onLicense, child: Text(ready ? 'License' : 'Fix license')),
            ],
          ),
          if (!ready && !starting && app.lastError.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              app.lastError,
              style: t.bodySmall?.copyWith(color: scheme.onErrorContainer),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.app, required this.onChange});

  final AppState app;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final enrolled = app.enrolledCount;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'This device',
            eyebrow: 'Current settings',
            trailing: TextButton(onPressed: onChange, child: const Text('Change')),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Enrolled',
                  value: '$enrolled',
                  caption: enrolled == 1 ? 'person' : 'people',
                ),
              ),
              Expanded(
                child: MetricTile(
                  label: 'Match at',
                  value: app.settings.matchThreshold.toStringAsFixed(2),
                  caption: 'similarity',
                ),
              ),
              Expanded(
                child: MetricTile(
                  label: 'Live at',
                  value: app.settings.livenessThreshold.toStringAsFixed(2),
                  caption: 'threshold',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabCard extends StatelessWidget {
  const _LabCard({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'SDK lab',
            eyebrow: 'Every entry point',
            subtitle: 'Tracker, frame operations, IP camera and the raw license calls.',
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onOpen,
            label: const Text('Open the lab'),
            icon: const Icon(Icons.arrow_forward, size: 18),
          ),
        ],
      ),
    );
  }
}
