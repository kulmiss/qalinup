import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:disk_space_plus/disk_space_plus.dart';
import 'package:flutter/foundation.dart';

import '../Utils/app_logger.dart';
import '../Utils/log_buffer.dart';
import 'device_info_service.dart';
import '../Utils/constants.dart';

/// Builds a diagnostics report the user chooses to send, so you can help
/// them later. Nothing here runs in the background: it is only gathered
/// when the user opens "Report a problem".
class DiagnosticsService {
  DiagnosticsService._();

  static const _tag = 'Diagnostics';

  /// The full report sent to the server (device info + live state + logs).
  static Future<Map<String, dynamic>> collect() async {
    // Reuse the same device/app details as the launch check-in.
    final device = await DeviceInfoService.collect();

    return {
      'device': device,
      'state': await _state(),
      'logs': LogBuffer.dump(),
    };
  }

  /// Live, right-now state that helps explain a problem.
  static Future<Map<String, dynamic>> _state() async {
    return {
      'battery': await _battery(),
      'storage': await _storage(),
      'connectivity': await _online(),
      'log_lines': LogBuffer.length,
      'captured_at': DateTime.now().toIso8601String(),
    };
  }

  static Future<Map<String, dynamic>> _battery() async {
    try {
      final b = Battery();
      return {
        'level': await b.batteryLevel,
        'state': (await b.batteryState).name,
        'save_mode': await b.isInBatterySaveMode,
      };
    } catch (e) {
      AppLogger.w('Battery read failed: $e', _tag);
      return const {};
    }
  }

  static Future<Map<String, dynamic>> _storage() async {
    try {
      final free = await DiskSpacePlus().getFreeDiskSpace; // MB
      final total = await DiskSpacePlus().getTotalDiskSpace; // MB
      return {
        'free_mb': free?.round(),
        'total_mb': total?.round(),
      };
    } catch (e) {
      AppLogger.w('Disk read failed: $e', _tag);
      return const {};
    }
  }

  /// Can we reach the internet right now? A quick DNS lookup, no packages.
  static Future<bool> _online() async {
    try {
      final r = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      return r.isNotEmpty && r.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// A plain-text version for the "Copy diagnostics" button (debugging
  /// your own phones) — never leaves the app unless you share it.
  static Future<String> asText() async {
    final report = await collect();
    final device = report['device'] as Map;
    final state = report['state'] as Map;
    final b = StringBuffer()
      ..writeln('=== ${Constants.appNameStill} diagnostics ===')
      ..writeln('When: ${state['captured_at']}')
      ..writeln()
      ..writeln('App:    ${device['app_version']} (${device['build_number']})')
      ..writeln('Phone:  ${device['manufacturer']} ${device['model']}')
      ..writeln('OS:     ${device['platform']} ${device['os_version']}')
      ..writeln('Locale: ${device['locale']}   TZ: ${device['timezone']}')
      ..writeln('Online: ${state['connectivity']}')
      ..writeln('Battery:${(state['battery'] as Map)['level']}%  '
          'Storage free: ${(state['storage'] as Map)['free_mb']} MB')
      ..writeln()
      ..writeln('--- Recent logs (${state['log_lines']}) ---')
      ..writeln(report['logs']);
    return b.toString();
  }

  static bool get isDebug => kDebugMode;
}