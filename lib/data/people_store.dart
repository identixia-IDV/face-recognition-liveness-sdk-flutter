import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PersonRecord {
  PersonRecord({required this.id, required this.name, required this.templateB64});

  final String id;
  final String name;
  final String templateB64;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'template': templateB64};

  factory PersonRecord.fromJson(Map<String, dynamic> j) => PersonRecord(
        id: j['id'] as String,
        name: j['name'] as String,
        templateB64: j['template'] as String,
      );
}

class PeopleStore {
  static const _key = 'facesdk_people_v1';

  Future<List<PersonRecord>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => PersonRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> save(List<PersonRecord> people) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(people.map((p) => p.toJson()).toList()));
  }
}