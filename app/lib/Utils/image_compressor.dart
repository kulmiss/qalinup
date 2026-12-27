import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import 'app_logger.dart';
import '../l10n/l10n.dart';

/// Shrinks photos before they are uploaded (posts and flashcard images).
///
/// - Re-encodes to JPEG at [quality].
/// - Scales down so the short side is about [minSide] px (keeps ratio).
/// - Fixes rotation and strips EXIF (including GPS location).
/// - GIFs and non-images are sent as they are.
/// - If compression fails or makes the file bigger, the original is used.
class ImageCompressor {
  static const String _tag = 'IMAGE_COMPRESS';

  static const int quality = 75;
  static const int minSide = 1080;

  static const _imageExts = {'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif', 'bmp'};

  static bool isImage(String path) =>
      _imageExts.contains(path.split('.').last.toLowerCase());

  static Future<File> compress(File file) async {
    if (!isImage(file.path)) return file;

    try {
      final originalSize = await file.length();

      final target =
          '${Directory.systemTemp.path}/upload_${DateTime.now().microsecondsSinceEpoch}.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        target,
        quality: quality,
        minWidth: minSide,
        minHeight: minSide,
        format: CompressFormat.jpeg,
      );

      if (result == null) return file;

      final compressed = File(result.path);
      final newSize = await compressed.length();

      if (newSize >= originalSize) {
        AppLogger.d('Compressed file not smaller, using original', _tag);
        return file;
      }

      AppLogger.i(
        'Image compressed: ${_kb(originalSize)} -> ${_kb(newSize)}',
        _tag,
      );
      return compressed;
    } catch (e) {
      AppLogger.w('Compression failed, uploading original: $e', _tag);
      return file;
    }
  }

  static String _kb(int bytes) => trf('{0} KB', [(bytes / 1024).toStringAsFixed(0)]);
}
