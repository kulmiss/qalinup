import 'package:flutter/foundation.dart';

/// Tells open screens that study results were just saved, so numbers like
/// "cards to review" and today's goal can refresh.
class StudyEvents {
  StudyEvents._();

  /// Goes up by one after every save. Listen to it; the value means nothing.
  static final saved = ValueNotifier<int>(0);

  static void notifySaved() => saved.value++;
}
