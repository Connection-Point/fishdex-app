import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

enum PhotoOrigin { camera, gallery }

/// A photo ready to upload: resized JPEG in the app's private folder, no EXIF/GPS.
class PreparedPhoto {
  const PreparedPhoto(this.path, this.takenAt);
  final String path;
  final DateTime takenAt;
}

abstract class PhotoSource {
  /// Returns null when the user cancels.
  Future<PreparedPhoto?> pick(PhotoOrigin origin);
}

/// Camera / gallery via the system picker, then resized to keep uploads small:
/// the backend works at ≤ 1600 px anyway, and serverless hosts cap request bodies (~4.5 MB on Vercel).
class DevicePhotoSource implements PhotoSource {
  DevicePhotoSource({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const maxSide = 1600;
  static const quality = 85;

  @override
  Future<PreparedPhoto?> pick(PhotoOrigin origin) async {
    final picked = await _picker.pickImage(
      source: origin == PhotoOrigin.camera ? ImageSource.camera : ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (picked == null) return null;

    final takenAt = origin == PhotoOrigin.camera ? DateTime.now() : await File(picked.path).lastModified();
    final dir = await Directory('${(await getApplicationDocumentsDirectory()).path}/scan_photos').create(recursive: true);
    final target = '${dir.path}/${const Uuid().v4()}.jpg';

    final out = await FlutterImageCompress.compressAndGetFile(
      picked.path,
      target,
      minWidth: maxSide,
      minHeight: maxSide,
      quality: quality,
      keepExif: false, // never send the photo's GPS/EXIF data
      format: CompressFormat.jpeg,
    );

    // Unsupported format on this device: fall back to a plain copy (server still validates/re-encodes).
    final path = out?.path ?? (await File(picked.path).copy(target)).path;
    return PreparedPhoto(path, takenAt);
  }
}
