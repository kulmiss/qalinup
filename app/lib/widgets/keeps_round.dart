import 'package:flutter/material.dart';

import '../services/offline_queue.dart';

/// For the longer study screens: their answers are saved when the screen
/// closes. If the phone closes the whole app in the background, that never
/// happens, so the open round is kept on the phone each time the app is left.
mixin KeepsRound<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _listener;

  /// What closing the screen would save now.
  List<StudyItem> get openRound;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onHide: () => OfflineQueue.keepRound(openRound));
  }

  @override
  void dispose() {
    _listener.dispose();
    OfflineQueue.dropRound();
    super.dispose();
  }
}
