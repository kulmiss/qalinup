import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_toast.dart';
import '../Utils/nav.dart';
import '../l10n/l10n.dart';

/// Google Play in-app updates (Android, Play-installed builds only).
///
/// Every update is full-page (Play's "immediate" update screen): the
/// user updates right away and the app restarts on the new version.
/// If Play doesn't allow a full-page update for this release, it falls
/// back to a background download with a "Tap to restart" toast.
class AppUpdateService {
  AppUpdateService._();

  static const _tag = 'AppUpdate';

  static bool _checked = false;
  static StreamSubscription<InstallStatus>? _sub;

  /// Once per app start. Safe to call anywhere; never throws.
  static Future<void> check() async {
    if (_checked ||
        kDebugMode ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    _checked = true;

    try {
      final info = await InAppUpdate.checkForUpdate();
      AppLogger.i(
        'Update check: ${info.updateAvailability.name}, '
        'code ${info.availableVersionCode}, '
        'immediate ${info.immediateUpdateAllowed}, '
        'flexible ${info.flexibleUpdateAllowed}',
        _tag,
      );

      final available =
          info.updateAvailability == UpdateAvailability.updateAvailable ||
          // A full-page update was interrupted: resume it.
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress;
      if (!available) return;

      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }

      // Fallback when Play only allows a background download.
      if (info.flexibleUpdateAllowed) {
        _sub ??= InAppUpdate.installUpdateListener.listen(_onStatus);
        await InAppUpdate.startFlexibleUpdate();
      }
    } catch (e) {
      // Not installed from Play, no network, user closed it, etc.
      AppLogger.w('Update check failed: $e', _tag);
    }
  }

  /// Background download finished: offer to restart.
  static void _onStatus(InstallStatus status) {
    if (status != InstallStatus.downloaded) return;
    AppLogger.i('Update downloaded, waiting for restart', _tag);

    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return; // installs on the next app start
    AppToast.show(
      ctx,
      tr('Update ready'),
      description: tr('Tap to restart and install the new version'),
      icon: Icons.system_update_rounded,
      duration: const Duration(seconds: 15),
      onTap: InAppUpdate.completeFlexibleUpdate,
    );
  }
}
