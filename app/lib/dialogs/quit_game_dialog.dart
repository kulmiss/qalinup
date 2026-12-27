import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// "Leave the game?" confirm, shown when back is pressed mid-game.
/// Returns true when the user chooses to leave.
Future<bool> confirmQuitGame(BuildContext context) async {
  final theme = Theme.of(context);

  final leave = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        Icons.logout_rounded,
        color: theme.colorScheme.error,
        size: 30,
      ),
      title: Text(tr('Leave the game?')),
      content: Text(tr('Your progress in this round will be lost.')),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(tr('Keep playing')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          child: Text(tr('Leave')),
        ),
      ],
    ),
  );

  return leave ?? false;
}
