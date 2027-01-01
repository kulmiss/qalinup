import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../Utils/app_logger.dart';
import '../Utils/picked_photo.dart';
import '../l10n/l10n.dart';
import 'api_service.dart';

/// This month's AI numbers for the signed-in user.
class AiUsage {
  final bool enabled;
  final int limit;
  final int remaining;
  final bool isPremium;

  const AiUsage({
    required this.enabled,
    required this.limit,
    required this.remaining,
    required this.isPremium,
  });

  /// null when the server sent something else (e.g. an older server).
  static AiUsage? fromJson(Object? json) {
    if (json is! Map || json['remaining_this_month'] == null) return null;
    int number(String key) => int.tryParse('${json[key]}') ?? 0;
    return AiUsage(
      enabled: json['enabled'] == true,
      limit: number('limit_per_month'),
      remaining: number('remaining_this_month'),
      isPremium: json['is_premium'] == true,
    );
  }

  bool get used => remaining <= 0;

  /// "2 of 3 free this month"
  String get label => isPremium
      ? trf('{0} of {1} left this month', [remaining, limit])
      : trf('{0} of {1} free this month', [remaining, limit]);
}

/// A card the AI suggests. Nothing is saved until the user saves the set.
typedef AiCard = ({String term, String definition});

/// Make cards from a photo or PDF.
class AiCardsService {
  AiCardsService._();

  static const _tag = 'AiCards';

  /// Same limits as the server.
  static const int maxPdfMb = 10;
  static const int maxTerm = 255;
  static const int maxDefinition = 5000;

  /// Last known numbers; null until the server has told us. The button
  /// only shows when this is there and [AiUsage.enabled].
  static final ValueNotifier<AiUsage?> usage = ValueNotifier(null);

  /// Quiet: an older server or no internet just leaves things as they are.
  static Future<void> refreshUsage() async {
    try {
      final data = await ApiService().get(
        'ai/cards',
        requireAuth: true,
        forceRefresh: true,
      );
      usage.value = AiUsage.fromJson(data);
    } catch (e) {
      AppLogger.w('AI usage not loaded: $e', _tag);
    }
  }

  /// Sends [file] and returns the suggested cards.
  /// [onProgress]: how much of the file is uploaded, 0 to 1.
  /// [id]: same file sent again (the answer got lost) = same id, so the
  /// server gives the cards it made and doesn't count them twice.
  static Future<List<AiCard>> makeCards(
    File file, {
    String? id,
    void Function(double sent)? onProgress,
  }) async {
    final isPdf = file.path.toLowerCase().endsWith('.pdf');
    // Checked here too, so nobody uploads 50 MB for nothing.
    if (isPdf && await file.length() > maxPdfMb * 1024 * 1024) {
      throw ApiException('The PDF must be 10 MB or smaller.', statusCode: 422);
    }

    try {
      final data = await ApiService().postMultipart(
        'ai/cards',
        fields: {'client_id': ?id},
        files: {'file': file},
        requireAuth: true,
        // Upload + the AI's reading time (the server stops after a minute).
        timeout: const Duration(minutes: 3),
        onProgress: onProgress,
        droppedMessage: 'Connection lost. Please try again.',
      );
      usage.value = AiUsage.fromJson(data) ?? usage.value;

      final cards = cardsFrom(data is Map ? data['cards'] : null);
      AppLogger.i('${cards.length} cards suggested', _tag);
      if (cards.isEmpty) {
        throw ApiException(
          "We couldn't find any text to turn into cards.",
          statusCode: 422,
        );
      }
      return cards;
    } on ApiException catch (e) {
      // "Limit reached" comes with the new numbers.
      usage.value = AiUsage.fromJson(e.body?['data']) ?? usage.value;
      rethrow;
    }
  }

  @visibleForTesting
  static List<AiCard> cardsFrom(Object? json) => [
    if (json is List)
      for (final c in json)
        if (c is Map && '${c['term'] ?? ''}'.trim().isNotEmpty)
          (term: '${c['term']}', definition: '${c['definition'] ?? ''}'),
  ];

  // ------------------------------------------------------------- picking

  /// Swapped in tests (the real ones open the phone's camera / files).
  @visibleForTesting
  static Future<File?> Function(ImageSource source) photoPicker = _photo;
  @visibleForTesting
  static Future<File?> Function() pdfPicker = _pdf;

  static Future<File?> pickPhoto(ImageSource source) => photoPicker(source);

  static Future<File?> pickPdf() => pdfPicker();

  static Future<File?> _photo(ImageSource source) async {
    // Big enough to read small handwriting; ImageCompressor does the rest.
    final x = await ImagePicker().pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 2400,
      maxHeight: 2400,
    );
    return x == null ? null : PickedPhoto.keep(x);
  }

  static Future<File?> _pdf() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (picked == null) return null;
    final path = picked.path;
    if (path != null && path.toLowerCase().endsWith('.pdf')) return File(path);

    // No plain file (e.g. from Google Drive): make our own copy.
    final copy = File(
      '${Directory.systemTemp.path}/notes_${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    return copy.writeAsBytes(await picked.readAsBytes());
  }
}
