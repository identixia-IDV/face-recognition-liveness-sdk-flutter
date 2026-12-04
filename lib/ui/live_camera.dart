import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../app/theme.dart';

/// One processed camera frame handed to a screen.
class CamFrame {
  const CamFrame({
    required this.base64,
    required this.bytes,
    required this.width,
    required this.height,
  });

  final String base64;
  final Uint8List bytes;
  final int width;
  final int height;

  Size get size => Size(width.toDouble(), height.toDouble());
}

/// How the live view renders: a smooth camera [preview], or the last captured
/// [frames] (so overlays painted in frame-pixel space line up exactly — used
/// by the tracker, where the front-camera preview would otherwise be mirrored).
enum CameraDisplay { preview, frames }

/// A live camera preview that grabs frames on an interval and hands each one
/// to [onFrame] as base64 (exactly what the SDK consumes). Manages the
/// controller lifecycle, lens flip, permission/error states and back-pressure
/// (only one frame is ever in flight). An optional [overlayBuilder] is drawn
/// over the preview and rebuilt after every processed frame.
class LiveCameraView extends StatefulWidget {
  const LiveCameraView({
    super.key,
    required this.onFrame,
    this.active = true,
    this.interval = const Duration(milliseconds: 450),
    this.initialLens = CameraLensDirection.front,
    this.overlayBuilder,
    this.aspectRatio = 3 / 4,
    this.display = CameraDisplay.preview,
  });

  final Future<void> Function(CamFrame frame) onFrame;
  final bool active;
  final Duration interval;
  final CameraLensDirection initialLens;
  final WidgetBuilder? overlayBuilder;
  final double aspectRatio;
  final CameraDisplay display;

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  CameraLensDirection _lens = CameraLensDirection.front;
  String? _error;
  bool _processing = false;
  bool _disposed = false;
  Uint8List? _lastFrameBytes;

  @override
  void initState() {
    super.initState();
    _lens = widget.initialLens;
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      c.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _init();
    }
  }

  Future<void> _init() async {
    try {
      if (_cameras.isEmpty) _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'No camera available on this device.');
        return;
      }
      final desc = _cameras.firstWhere(
        (c) => c.lensDirection == _lens,
        orElse: () => _cameras.first,
      );
      final controller = CameraController(
        desc,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (_disposed) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _error = null;
      });
      _scheduleTick();
    } catch (e) {
      if (!_disposed) setState(() => _error = 'Camera error: $e');
    }
  }

  void _scheduleTick() {
    Future.delayed(widget.interval, _tick);
  }

  Future<void> _tick() async {
    if (_disposed) return;
    final c = _controller;
    if (c == null || !c.value.isInitialized || !widget.active || _processing) {
      _scheduleTick();
      return;
    }
    _processing = true;
    try {
      final file = await c.takePicture();
      final bytes = await File(file.path).readAsBytes();
      final size = await _decodeSize(bytes);
      try {
        await File(file.path).delete();
      } catch (_) {}
      if (_disposed) return;
      _lastFrameBytes = bytes;
      await widget.onFrame(CamFrame(
        base64: base64Encode(bytes),
        bytes: bytes,
        width: size.width.round(),
        height: size.height.round(),
      ));
      if (mounted) setState(() {}); // rebuild overlay with new results
    } catch (_) {
      // Transient capture failure — just try again next tick.
    } finally {
      _processing = false;
      _scheduleTick();
    }
  }

  Future<Size> _decodeSize(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final size = Size(img.width.toDouble(), img.height.toDouble());
      img.dispose();
      return size;
    } catch (_) {
      return const Size(0, 0);
    }
  }

  Future<void> _flip() async {
    _lens = _lens == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    await _controller?.dispose();
    _controller = null;
    setState(() {});
    await _init();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppShapes.large),
        child: Container(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_error != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.videocam_off_outlined, color: Colors.white70, size: 36),
                        const SizedBox(height: 10),
                        Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                )
              else if (widget.display == CameraDisplay.frames)
                (_lastFrameBytes != null
                    ? Image.memory(_lastFrameBytes!, fit: BoxFit.cover, gaplessPlayback: true)
                    : const Center(child: CircularProgressIndicator(color: Colors.white)))
              else if (_controller?.value.isInitialized ?? false)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.previewSize?.height ?? 720,
                    height: _controller!.value.previewSize?.width ?? 960,
                    child: CameraPreview(_controller!),
                  ),
                )
              else
                const Center(child: CircularProgressIndicator(color: Colors.white)),
              if (widget.overlayBuilder != null && (_controller?.value.isInitialized ?? false))
                Positioned.fill(child: widget.overlayBuilder!(context)),
              Positioned(
                right: 12,
                bottom: 12,
                child: Material(
                  color: scheme.surface.withValues(alpha: 0.85),
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: const Icon(Icons.cameraswitch_outlined),
                    onPressed: _error != null ? null : _flip,
                    tooltip: 'Flip camera',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
