import 'dart:io';

import 'package:image_picker/image_picker.dart';

import 'app_logger.dart';

/// Photos picked with [ImagePicker].
class PickedPhoto {
  static const _tag = 'PICKED_PHOTO';

  static int _count = 0;

  /// Our own copy of a picked photo, under a name nobody else uses.
  ///
  /// Android saves every resized photo as "scaled_" and the name of the photo: a
  /// second photo with the same name (or the same photo again) replaces the
  /// first one, while that one is still waiting to be sent.
  static Future<File> keep(XFile picked) async {
    final file = File(picked.path);
    final name = picked.path.split(Platform.pathSeparator).last;
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot);
    try {
      return await file.copy(
        '${file.parent.path}${Platform.pathSeparator}'
        'picked_${DateTime.now().microsecondsSinceEpoch}_${_count++}$ext',
      );
    } catch (e) {
      AppLogger.w('Copy of a picked photo failed: $e', _tag);
      return file;
    }
  }
}
