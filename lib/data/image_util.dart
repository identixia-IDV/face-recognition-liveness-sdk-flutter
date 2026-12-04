import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Thin wrapper over image_picker that returns base64 image bytes, which is
/// exactly what every `IdentixiaFaceSdk` call consumes.
class ImageUtil {
  static final ImagePicker _picker = ImagePicker();

  static Future<PickedImage?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: 92,
      maxWidth: 1600,
    );
    if (file == null) return null;
    final bytes = await File(file.path).readAsBytes();
    return PickedImage(bytes: bytes, base64: base64Encode(bytes));
  }

  static Uint8List? decode(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    try {
      return base64Decode(b64);
    } catch (_) {
      return null;
    }
  }
}

class PickedImage {
  const PickedImage({required this.bytes, required this.base64});
  final Uint8List bytes;
  final String base64;
}
