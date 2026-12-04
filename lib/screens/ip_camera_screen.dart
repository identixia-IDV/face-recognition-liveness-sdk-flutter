import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:identixia_facesdk/identixia_facesdk.dart';

import '../ui/components.dart';
import '../ui/scaffolds.dart';

/// Pulls JPEG snapshots from a network camera over HTTP(S) and runs detection
/// on each frame. Many IP cameras expose a still-image URL (e.g.
/// `http://host/snapshot.jpg` or an MJPEG snapshot endpoint).
class IpCameraScreen extends StatefulWidget {
  const IpCameraScreen({super.key});

  @override
  State<IpCameraScreen> createState() => _IpCameraScreenState();
}

class _IpCameraScreenState extends State<IpCameraScreen> {
  final _url = TextEditingController();
  final _client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  Timer? _timer;
  bool _running = false;
  bool _fetching = false;
  Uint8List? _frame;
  int _faces = 0;
  double _confidence = 0;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _client.close(force: true);
    _url.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    final url = _url.text.trim();
    if (url.isEmpty || Uri.tryParse(url)?.hasAbsolutePath != true) {
      setState(() => _error = 'Enter a valid http(s) snapshot URL.');
      return;
    }
    setState(() {
      _running = true;
      _error = null;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 700), (_) => _poll(url));
  }

  Future<void> _poll(String url) async {
    if (_fetching || !_running) return;
    _fetching = true;
    try {
      final req = await _client.getUrl(Uri.parse(url));
      final resp = await req.close();
      if (resp.statusCode != 200) {
        throw HttpException('HTTP ${resp.statusCode}');
      }
      final bytes = await consolidateHttpClientResponseBytes(resp);
      final face = await IdentixiaFaceSdk.detectLargest(
        base64Encode(bytes),
        options: const DetectOptions(wantQuality: true),
      );
      if (!mounted) return;
      setState(() {
        _frame = bytes;
        _faces = face == null ? 0 : 1;
        _confidence = face?.detectionConfidence ?? 0;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      _fetching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'IP camera',
      subtitle: 'Run detection on JPEG snapshots pulled from a network camera over HTTP(S).',
      children: [
        ImageCard(bytes: _frame, label: 'No frames yet'),
        TextField(
          controller: _url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Snapshot URL',
            hintText: 'http://192.168.1.50/snapshot.jpg',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        FilledButton.icon(
          onPressed: _toggle,
          icon: Icon(_running ? Icons.stop : Icons.play_arrow, size: 18),
          label: Text(_running ? 'Stop' : 'Start stream'),
        ),
        if (_error != null)
          VerdictBanner(verdict: Verdict.fail, title: 'Stream problem', detail: _error),
        if (_frame != null)
          SurfaceCard(
            child: Column(
              children: [
                KeyValueRow(label: 'Faces in frame', value: '$_faces'),
                KeyValueRow(label: 'Detection confidence', value: _confidence.toStringAsFixed(2)),
              ],
            ),
          ),
      ],
    );
  }
}
