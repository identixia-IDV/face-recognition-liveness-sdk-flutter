import 'package:flutter/material.dart';

import '../ui/components.dart';
import '../ui/scaffolds.dart';
import 'about_screen.dart';
import 'active_liveness_screen.dart';
import 'analyze_screen.dart';
import 'compare_screen.dart';
import 'frame_lab_screen.dart';
import 'ip_camera_screen.dart';
import 'license_screen.dart';
import 'liveness_screen.dart';
import 'tracker_screen.dart';

class LabScreen extends StatelessWidget {
  const LabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void push(Widget s) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => s));

    return ScrollScreen(
      eyebrow: 'Every entry point',
      title: 'SDK lab',
      subtitle: 'Each public call in the Identixia Face SDK, wired to a screen you can run.',
      children: [
        const _Group(title: 'Recognition'),
        ActionRow(
          icon: Icons.compare_arrows,
          title: 'Compare (1:1)',
          body: 'Two faces, one similarity score.',
          onTap: () => push(const CompareScreen()),
        ),
        ActionRow(
          icon: Icons.auto_awesome,
          title: 'Analyze attributes',
          body: 'Pose, age, gender, quality, liveness, landmarks.',
          onTap: () => push(const AnalyzeScreen()),
        ),
        const _Group(title: 'Liveness'),
        ActionRow(
          icon: Icons.sensors,
          title: 'Passive liveness',
          body: 'Single-frame spoof check with quality.',
          onTap: () => push(const LivenessScreen()),
        ),
        ActionRow(
          icon: Icons.gesture,
          title: 'Active liveness',
          body: 'Challenge-response: blink, smile, turn.',
          onTap: () => push(const ActiveLivenessScreen()),
        ),
        const _Group(title: 'Live camera'),
        ActionRow(
          icon: Icons.track_changes,
          title: 'Tracker',
          body: 'Multi-face tracking, naming and 1:N match on the stream.',
          onTap: () => push(const TrackerScreen()),
        ),
        ActionRow(
          icon: Icons.videocam_outlined,
          title: 'IP camera',
          body: 'Run detection on JPEG snapshots from a network camera.',
          onTap: () => push(const IpCameraScreen()),
        ),
        ActionRow(
          icon: Icons.grid_on,
          title: 'Frame operations',
          body: 'Detect, extract and template directly from a frame.',
          onTap: () => push(const FrameLabScreen()),
        ),
        const _Group(title: 'SDK'),
        ActionRow(
          icon: Icons.verified_user_outlined,
          title: 'License',
          body: 'Capabilities, machine code and key.',
          onTap: () => push(const LicenseScreen()),
        ),
        ActionRow(
          icon: Icons.info_outline,
          title: 'About',
          body: 'SDK version, model and template format.',
          onTap: () => push(const AboutScreen()),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Eyebrow(title),
    );
  }
}
