import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/image_util.dart';
import '../data/people_store.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';
import 'enroll_screen.dart';
import 'person_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final people = app.people;

    void enroll() {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EnrollScreen()));
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: enroll,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Enroll'),
      ),
      body: ScrollScreen(
        eyebrow: 'On-device roster',
        title: 'People',
        subtitle:
            '${people.length} ${people.length == 1 ? 'face' : 'faces'} enrolled. Templates stay on this phone.',
        children: [
          if (people.isEmpty)
            SurfaceCard(
              child: Column(
                children: [
                  Icon(Icons.groups_outlined,
                      size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('No one enrolled yet',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Enroll a face to build the gallery that Identify searches against.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: enroll,
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: const Text('Enroll a face'),
                  ),
                ],
              ),
            )
          else
            for (final p in people) _PersonTile(person: p),
        ],
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.person});
  final PersonRecord person;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final bytes = ImageUtil.decode(person.imageB64);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: const EdgeInsets.all(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PersonScreen(personId: person.id)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: scheme.primaryContainer,
              foregroundImage: bytes == null ? null : MemoryImage(bytes),
              child: bytes == null
                  ? Text(
                      _initials(person.name),
                      style: TextStyle(
                          color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text('Enrolled ${_ago(person.createdAt)}',
                      style: t.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  static String _ago(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    if (diff.inDays < 30) return '${diff.inDays} d ago';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
