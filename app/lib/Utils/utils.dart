import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../l10n/l10n.dart';


class Utils {

  /// Build number (e.g. "366"), sent as X-App-Version. Every app version
  /// sends this, so the server's forced update compares build numbers.
  static Future<String> getAppVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.buildNumber;
    } catch (e) {
      return "0"; // Unknown: the server treats it as outdated
    }
  }

  /// Version name (e.g. "3.66.0"), sent as X-App-Version-Name, for when
  /// the minimum version in Nova is typed as a version instead of a build.
  static Future<String> getAppVersionName() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      return "0.0.0";
    }
  }

  static Color parseColor(String hex) {
    try {
      final buffer = StringBuffer();
      if (hex.length == 6 || hex.length == 7) buffer.write('ff');
      buffer.write(hex.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return const Color(0xFF4255FF);
    }
  }

  static String pointsFormaterWithLetters(num number) {
    if (number.abs() < 1000) {
      return number.toString();
    } else if (number.abs() < 1000000) {
      double value = number / 1000;
      return '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}k';
    } else if (number.abs() < 1000000000) {
      double value = number / 1000000;
      return '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}M';
    } else {
      double value = number / 1000000000;
      return '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}B';
    }
  }

  static String pointsFormaterWithComma(num? number) {
    if (number == null) return '0';
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  static String formatPhoneNumber(String phone) {
    if (phone.trim().isEmpty) return phone;

    // Keep only digits and the leading plus sign
    String cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');

    // Normalize different entry formats to international +252 format
    if (cleaned.startsWith('0')) {
      cleaned = '+252${cleaned.substring(1)}';
    } else if (cleaned.startsWith('252') && !cleaned.startsWith('+')) {
      cleaned = '+$cleaned';
    } else if (!cleaned.startsWith('+')) {
      cleaned = '+252$cleaned';
    }

    // Format standard Somali numbers (+252 XX XXX XXXX)
    if (cleaned.startsWith('+252') && cleaned.length >= 12) {
      try {
        final countryCode = cleaned.substring(0, 4); // +252
        final operatorCode = cleaned.substring(4, 6); // e.g., 61, 62, 65, 71

        if (cleaned.length >= 13) {
          final middle = cleaned.substring(6, 9);
          final end = cleaned.substring(9);
          return '$countryCode $operatorCode $middle $end';
        } else {
          // Fallback for slightly shorter variants
          final rest = cleaned.substring(4);
          return '$countryCode $rest';
        }
      } catch (_) {
        return cleaned;
      }
    }

    return cleaned;
  }

  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static Widget buildSessionExpiredDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // barrierDismissible: false blocks taps outside, but NOT the Android
    // back button -- PopScope closes that gap so the only way out is the
    // button, which is what the caller awaits before navigating.
    return PopScope(
      canPop: false,
      child: Dialog(
        // Use theme's surface color instead of hardcoded background
        backgroundColor: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Use primary or a semantic color from the theme
                Icon(
                  Icons.timer_off_rounded,
                  size: 48,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  tr("Session Expired"),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr("Your login session has timed out due to inactivity or a security update. To protect your data, we have safely logged you out of the application."),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    // Automatically switches between dark/light text
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr("Please log in again to continue your session."),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true).pop(),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(tr("Understand & Log In")),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
