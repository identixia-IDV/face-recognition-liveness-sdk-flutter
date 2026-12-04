import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/image_util.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class PersonScreen extends StatelessWidget {
  const PersonScreen({super.key, required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final person = app.personById(personId);

    if (person == null) {
      return const DetailScaffold(
        title: 'Person',
        children: [Text('This person is no longer in the roster.')],
      );
    }

    final bytes = ImageUtil.decode(person.imageB64);

    Future<void> rename() async {
      final controller = TextEditingController(text: person.name);
      final name = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Rename'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      if (name != null && name.isNotEmpty) {
        await app.renamePerson(personId, name);
      }
    }

    Future<void> remove() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Remove ${person.name}?'),
          content: const Text('This deletes the enrolled template from this device.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remove'),
            ),
          ],
        ),
      );
      if (ok == true) {
        await app.removePerson(personId);
        if (context.mounted) Navigator.of(context).pop();
      }
    }

    return DetailScaffold(
      title: person.name,
      actions: [
        IconButton(onPressed: rename, icon: const Icon(Icons.edit_outlined)),
      ],
      children: [
        ImageCard(bytes: bytes, label: 'No photo stored', height: 260),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Enrollment', eyebrow: 'Template'),
              const SizedBox(height: 8),
              KeyValueRow(label: 'Name', value: person.name),
              KeyValueRow(label: 'Template size', value: '${person.templateB64.length} B (base64)'),
              KeyValueRow(
                label: 'Enrolled',
                value: '${person.createdAt.year}-'
                    '${person.createdAt.month.toString().padLeft(2, '0')}-'
                    '${person.createdAt.day.toString().padLeft(2, '0')}',
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: remove,
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
            side: BorderSide(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5)),
          ),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Remove from roster'),
        ),
      ],
    );
  }
}
