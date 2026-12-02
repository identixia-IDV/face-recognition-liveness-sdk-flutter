import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import '../data/people_store.dart';

typedef PickPhoto = Future<String?> Function();

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key, required this.store, required this.pickPhoto});

  final PeopleStore store;
  final PickPhoto pickPhoto;

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  List<PersonRecord> _people = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async => setState(() => _people = await widget.store.load());

  Future<void> _enroll() async {
    final b64 = await widget.pickPhoto();
    if (b64 == null) return;
    final template = await IdentixiaFaceSdk.extractTemplate(b64);
    if (template.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No template extracted')));
      return;
    }
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _people = [..._people, PersonRecord(id: id, name: 'Person ${_people.length + 1}', templateB64: template)];
    await widget.store.save(_people);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Text('People', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              FilledButton.icon(
                onPressed: _enroll,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Enrol photo'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _people.length,
            itemBuilder: (_, i) => ListTile(
              title: Text(_people[i].name),
              subtitle: Text('Template ${(_people[i].templateB64.length / 1024).toStringAsFixed(1)} KB (b64)'),
            ),
          ),
        ),
      ],
    );
  }
}