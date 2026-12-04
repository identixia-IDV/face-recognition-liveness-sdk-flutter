import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One enrolled person: a stable id, a display name, the recognition
/// template and (optionally) a small face thumbnail captured at enrolment.
class PersonRecord {
  PersonRecord({
    required this.id,
    required this.name,
    required this.templateB64,
    this.imageB64,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String name;
  final String templateB64;

  /// JPEG/PNG bytes (base64) of the enrolment crop, for the roster UI.
  final String? imageB64;
  final DateTime createdAt;

  PersonRecord copyWith({String? name}) => PersonRecord(
        id: id,
        name: name ?? this.name,
        templateB64: templateB64,
        imageB64: imageB64,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'template': templateB64,
        if (imageB64 != null) 'image': imageB64,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory PersonRecord.fromJson(Map<String, dynamic> j) => PersonRecord(
        id: j['id'] as String,
        name: j['name'] as String,
        templateB64: j['template'] as String,
        imageB64: j['image'] as String?,
        createdAt: j['createdAt'] is num
            ? DateTime.fromMillisecondsSinceEpoch((j['createdAt'] as num).toInt())
            : DateTime.now(),
      );
}

/// Persists the enrolled roster in shared preferences. Everything stays on
/// device — nothing is sent to Identixia.
class PeopleStore {
  static const _key = 'facesdk_people_v2';

  Future<List<PersonRecord>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => PersonRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> save(List<PersonRecord> people) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(people.map((p) => p.toJson()).toList()));
  }
}
