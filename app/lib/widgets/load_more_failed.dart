import 'package:flutter/material.dart';

import '../Utils/app_theme.dart';
import '../l10n/l10n.dart';

/// Last row of a list whose next page didn't load. The list doesn't ask
/// again by itself: without internet it would, for every bit of scrolling.
class LoadMoreFailed extends StatelessWidget {
  final VoidCallback onRetry;

  const LoadMoreFailed({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Center(
      child: TextButton.icon(
        onPressed: onRetry,
        style: TextButton.styleFrom(foregroundColor: AppTheme.accentText(context)),
        icon: const Icon(Icons.refresh_rounded),
        label: Text(
          tr("Couldn't load more. Tap to retry"),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ),
  );
}
