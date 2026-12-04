import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final v = app.version;
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return DetailScaffold(
      title: 'About',
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset('assets/identixia_logo.png', height: 26),
              const SizedBox(height: 14),
              Text('Identixia Face SDK', style: t.titleLarge),
              const SizedBox(height: 6),
              Text(
                'On-device face detection, recognition and liveness. This Flutter sample '
                'calls the published identixia_facesdk binder — the same engine as the native app.',
                style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
              ),
            ],
          ),
        ),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Build', eyebrow: 'Version'),
              const SizedBox(height: 8),
              KeyValueRow(label: 'SDK version', value: v?.sdkVersion.isNotEmpty == true ? v!.sdkVersion : '–'),
              KeyValueRow(label: 'Model', value: v?.modelId.isNotEmpty == true ? v!.modelId : '–'),
              KeyValueRow(label: 'Template format', value: v == null ? '–' : 'v${v.templateFormatVersion}'),
              KeyValueRow(label: 'Template size', value: v == null ? '–' : '${v.templateSizeBytes} B'),
            ],
          ),
        ),
        SurfaceCard(
          color: scheme.secondaryContainer,
          child: Row(
            children: [
              Icon(Icons.lock_outline, color: scheme.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Every template, image and score stays on this device. Nothing is sent to Identixia.',
                  style: t.bodyMedium?.copyWith(color: scheme.onSecondaryContainer, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
