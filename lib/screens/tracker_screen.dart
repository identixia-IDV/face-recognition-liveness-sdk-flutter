import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import '../data/app_state.dart';
import '../ui/components.dart';
import '../ui/live_camera.dart';
import '../ui/scaffolds.dart';

class _Track {
  _Track({required this.id, required this.rect, required this.name});
  final int id;
  final Rect rect;
  String name;
}

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  String _trackerId = '';
  List<_Track> _tracks = const [];
  Size _frameSize = const Size(0, 0);
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _create();
  }

  @override
  void dispose() {
    if (_trackerId.isNotEmpty) {
      IdentixiaFaceSdk.trackerClose(_trackerId);
    }
    super.dispose();
  }

  Future<void> _create() async {
    try {
      final id = await IdentixiaFaceSdk.trackerCreate();
      if (mounted) setState(() => _trackerId = id);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _onFrame(CamFrame frame) async {
    if (_trackerId.isEmpty) return;
    try {
      final raw = await IdentixiaFaceSdk.trackerFeed(trackerId: _trackerId, imageBase64: frame.base64);
      if (!mounted) return;
      setState(() {
        _frameSize = frame.size;
        _tracks = raw.map(_parseTrack).toList();
      });
    } catch (_) {}
  }

  _Track _parseTrack(Map m) {
    final id = (m['trackId'] ?? m['id'] ?? m['track'] ?? 0);
    final trackId = id is num ? id.toInt() : 0;
    final b = m['bounds'] ?? m['rect'] ?? m['box'];
    Rect rect = Rect.zero;
    if (b is Map) {
      num n(String k) => (b[k] is num) ? b[k] as num : 0;
      if (b.containsKey('right')) {
        rect = Rect.fromLTRB(
            n('left').toDouble(), n('top').toDouble(), n('right').toDouble(), n('bottom').toDouble());
      } else {
        rect = Rect.fromLTWH(
            n('x').toDouble(), n('y').toDouble(), n('width').toDouble(), n('height').toDouble());
      }
    }
    return _Track(id: trackId, rect: rect, name: (m['name'] ?? '').toString());
  }

  Future<void> _rename(_Track track) async {
    final controller = TextEditingController(text: track.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Name track #${track.id}'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (name == null) return;
    try {
      await IdentixiaFaceSdk.trackerSetName(trackerId: _trackerId, trackId: track.id, name: name);
      if (mounted) setState(() => track.name = name);
    } catch (e) {
      _toast('$e');
    }
  }

  Future<void> _match(_Track track) async {
    final app = AppScope.read(context);
    if (app.people.isEmpty) {
      _toast('No one enrolled to match against.');
      return;
    }
    setState(() => _busy = true);
    try {
      final tpl = await IdentixiaFaceSdk.trackerTemplateFor(trackerId: _trackerId, trackId: track.id);
      if (tpl.isEmpty) {
        _toast('No template for this track yet.');
        return;
      }
      String bestName = '';
      double best = 0;
      for (final p in app.people) {
        final sim = await IdentixiaFaceSdk.compare(tpl, p.templateB64);
        if (sim > best) {
          best = sim;
          bestName = p.name;
        }
      }
      if (best >= app.settings.matchThreshold && bestName.isNotEmpty) {
        await IdentixiaFaceSdk.trackerSetName(trackerId: _trackerId, trackId: track.id, name: bestName);
        if (mounted) setState(() => track.name = bestName);
        _toast('Matched: $bestName (${best.toStringAsFixed(2)})');
      } else {
        _toast('No match (best ${best.toStringAsFixed(2)})');
      }
    } catch (e) {
      _toast('$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _purge(_Track track) async {
    try {
      await IdentixiaFaceSdk.trackerPurge(trackerId: _trackerId, trackId: track.id);
      if (mounted) setState(() => _tracks = _tracks.where((t) => t.id != track.id).toList());
    } catch (e) {
      _toast('$e');
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DetailScaffold(
      title: 'Tracker',
      subtitle: 'Follow every face across frames. Name a track or match it to the roster.',
      children: [
        LiveCameraView(
          display: CameraDisplay.frames,
          onFrame: _onFrame,
          aspectRatio: 3 / 4,
          overlayBuilder: (context) => CustomPaint(
            painter: _BoxPainter(tracks: _tracks, imageSize: _frameSize, color: scheme.secondary),
          ),
        ),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Tracker error', detail: _error),
        Row(
          children: [
            Tag('${_tracks.length} ${_tracks.length == 1 ? 'face' : 'faces'} tracked',
                icon: Icons.track_changes),
            if (_busy) ...[
              const SizedBox(width: 12),
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ],
        ),
        if (_tracks.isEmpty)
          SurfaceCard(
            child: Text('Point the camera at one or more faces.',
                style: TextStyle(color: scheme.onSurfaceVariant)),
          )
        else
          for (final track in _tracks)
            SurfaceCard(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: scheme.primaryContainer,
                    child: Text('${track.id}',
                        style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      track.name.isEmpty ? 'Unnamed track' : track.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Match',
                    icon: const Icon(Icons.person_search_outlined),
                    onPressed: _busy ? null : () => _match(track),
                  ),
                  IconButton(
                    tooltip: 'Rename',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _rename(track),
                  ),
                  IconButton(
                    tooltip: 'Purge',
                    icon: const Icon(Icons.close),
                    onPressed: () => _purge(track),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter({required this.tracks, required this.imageSize, required this.color});
  final List<_Track> tracks;
  final Size imageSize;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize.width == 0 || imageSize.height == 0) return;
    // BoxFit.cover mapping from image pixels to the display box.
    final scale = (size.width / imageSize.width) > (size.height / imageSize.height)
        ? size.width / imageSize.width
        : size.height / imageSize.height;
    final dx = (size.width - imageSize.width * scale) / 2;
    final dy = (size.height - imageSize.height * scale) / 2;

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color;

    for (final t in tracks) {
      final r = Rect.fromLTRB(
        dx + t.rect.left * scale,
        dy + t.rect.top * scale,
        dx + t.rect.right * scale,
        dy + t.rect.bottom * scale,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), stroke);
      final label = t.name.isEmpty ? '#${t.id}' : t.name;
      final tp = TextPainter(
        text: TextSpan(
            text: ' $label ',
            style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, backgroundColor: Colors.black54)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(r.left, (r.top - 20).clamp(0, size.height)));
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) => true;
}
