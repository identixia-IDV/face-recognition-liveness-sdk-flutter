import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_state.dart';
import '../data/face_ops.dart';
import '../data/image_util.dart';
import '../data/people_store.dart';
import '../ui/components.dart';
import '../ui/scaffolds.dart';

class EnrollScreen extends StatefulWidget {
  const EnrollScreen({super.key});

  @override
  State<EnrollScreen> createState() => _EnrollScreenState();
}

class _EnrollScreenState extends State<EnrollScreen> {
  final _name = TextEditingController();
  PickedImage? _image;
  FaceObservation? _face;
  String _template = '';
  Candidate? _duplicate;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Capture with the SDK's own capture screen: the shutter stays disabled until
  /// the engine sees exactly one face, so an empty or two-person frame cannot be sent.
  Future<void> _captureNative() async {
    final app = AppScope.read(context);
    final flow = await IdentixiaFaceSdk.startCaptureFlow();
    if (!mounted || flow.isCancelled) return;
    if (flow.isFailure) {
      setState(() => _error = '${flow.error} · ${flow.message}');
      return;
    }
    final encoded = flow.imageBase64;
    if (encoded == null) return;
    await _process(PickedImage(bytes: base64Decode(encoded), base64: encoded), app);
  }

  Future<void> _capture(ImageSource source) async {
    final app = AppScope.read(context);
    final picked = await ImageUtil.pick(source);
    if (picked == null) return;
    await _process(picked, app);
  }

  Future<void> _process(PickedImage picked, AppState app) async {
    setState(() {
      _image = picked;
      _face = null;
      _template = '';
      _duplicate = null;
      _error = null;
      _busy = true;
    });

    try {
      final face = await IdentixiaFaceSdk.detectLargest(
        picked.base64,
        options: const DetectOptions(wantQuality: true, wantPose: true),
      );
      if (face == null) {
        setState(() {
          _error = 'No face found. Try a clearer, front-facing photo.';
          _busy = false;
        });
        return;
      }
      final template = await IdentixiaFaceSdk.extractTemplate(picked.base64);
      final candidates = await FaceOps.identify(
        probeImageBase64: picked.base64,
        people: app.people,
        matchThreshold: app.settings.matchThreshold,
        maxCandidates: 1,
      );
      setState(() {
        _face = face;
        _template = template;
        _duplicate = candidates.isEmpty ? null : candidates.first;
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _busy = false;
      });
    }
  }

  Future<void> _save() async {
    final app = AppScope.read(context);
    await app.addPerson(PersonRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      templateB64: _template,
      imageB64: _image?.base64,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Enrolled ${_name.text.trim()}')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _template.isNotEmpty && _name.text.trim().isNotEmpty && !_busy;

    return DetailScaffold(
      title: 'Enroll a face',
      subtitle: 'Detect a face, extract a template and check for duplicates before saving.',
      bottomBar: FilledButton(
        onPressed: canSave ? _save : null,
        child: const Text('Save to roster'),
      ),
      children: [
        ImageCard(bytes: _image?.bytes, label: 'No photo yet'),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _captureNative,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _capture(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Could not enroll', detail: _error),
        if (_face != null) ...[
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Detected face', eyebrow: 'Quality'),
                const SizedBox(height: 8),
                KeyValueRow(
                  label: 'Detection confidence',
                  value: _face!.detectionConfidence.toStringAsFixed(2),
                ),
                if (_face!.qualityScore != null)
                  KeyValueRow(label: 'Image quality', value: _face!.qualityScore!.toStringAsFixed(2)),
                if (_face!.yaw != null)
                  KeyValueRow(
                    label: 'Pose (yaw / pitch)',
                    value: '${_face!.yaw!.toStringAsFixed(0)}° / ${_face!.pitch?.toStringAsFixed(0) ?? '–'}°',
                  ),
                KeyValueRow(label: 'Template', value: '${_template.length} B (base64)'),
              ],
            ),
          ),
          if (_duplicate != null)
            VerdictBanner(
              verdict: Verdict.unknown,
              title: 'Possible duplicate',
              detail:
                  'Looks like ${_duplicate!.tag} · ${_duplicate!.similarity.toStringAsFixed(2)}. You can still save.',
            ),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'e.g. Jordan Reyes',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
        ],
      ],
    );
  }
}
