import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';
import 'about_screen.dart';
import 'license_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ready = app.status.isReady;

    void push(Widget s) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => s));

    return ScrollScreen(
      eyebrow: 'This device',
      title: 'Settings',
      subtitle: 'Thresholds apply to Identify, Compare and liveness across the app.',
      children: [
        SurfaceCard(
          color: ready ? scheme.surfaceContainerLowest : scheme.errorContainer,
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: (ready ? Verdict.pass : Verdict.fail).dot(scheme),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow('Engine'),
                    const SizedBox(height: 4),
                    Text(app.status.label, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
              TextButton(onPressed: app.refreshEngine, child: const Text('Refresh')),
            ],
          ),
        ),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Thresholds', eyebrow: 'Tuning'),
              const SizedBox(height: 8),
              _Slider(
                label: 'Match threshold',
                value: app.settings.matchThreshold,
                min: 0.50,
                max: 0.99,
                onChanged: app.setMatchThreshold,
              ),
              const SizedBox(height: 12),
              _Slider(
                label: 'Liveness threshold',
                value: app.settings.livenessThreshold,
                min: 0.10,
                max: 0.95,
                onChanged: app.setLivenessThreshold,
              ),
            ],
          ),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _NavTile(
                icon: Icons.verified_user_outlined,
                title: 'License',
                subtitle: app.license?.label.isNotEmpty == true
                    ? app.license!.label
                    : 'Manage key & capabilities',
                onTap: () => push(const LicenseScreen()),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              _NavTile(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'SDK ${app.version?.sdkVersion ?? ''}'.trim(),
                onTap: () => push(const AboutScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Slider extends StatelessWidget {
  const _Slider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: t.titleMedium)),
            Text(value.toStringAsFixed(2),
                style: t.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) * 100).round(),
          label: value.toStringAsFixed(2),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: scheme.onSurfaceVariant),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
