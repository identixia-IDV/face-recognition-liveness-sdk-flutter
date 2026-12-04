import 'package:identixia_facesdk/identixia_facesdk.dart';

import 'people_store.dart';

/// A single 1:N candidate returned by the engine.
class Candidate {
  const Candidate({required this.subjectId, required this.tag, required this.similarity});

  final String subjectId;
  final String tag;
  final double similarity;

  factory Candidate.fromMap(Map m) => Candidate(
        subjectId: (m['subjectId'] ?? m['id'] ?? '').toString(),
        tag: (m['tag'] ?? m['name'] ?? '').toString(),
        similarity: (m['similarity'] ?? m['score'] ?? 0) is num
            ? ((m['similarity'] ?? m['score'] ?? 0) as num).toDouble()
            : 0,
      );
}

/// Helpers that adapt the roster to the SDK's gallery/identify shape.
class FaceOps {
  FaceOps._();

  static List<Map<String, dynamic>> galleryFrom(List<PersonRecord> people) {
    return people
        .map((p) => {
              'subjectId': p.id,
              'tag': p.name,
              'templates': [p.templateB64],
            })
        .toList();
  }

  static Future<List<Candidate>> identify({
    required String probeImageBase64,
    required List<PersonRecord> people,
    required double matchThreshold,
    int maxCandidates = 5,
  }) async {
    if (people.isEmpty) return const [];
    final result = await IdentixiaFaceSdk.identify(
      probeImageBase64: probeImageBase64,
      gallery: galleryFrom(people),
      matchThreshold: matchThreshold,
      maxCandidates: maxCandidates,
    );
    final raw = (result['candidates'] as List?) ?? const [];
    return raw.whereType<Map>().map(Candidate.fromMap).toList();
  }
}
