import 'package:flutter/material.dart';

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
      title: const Text('Leave the game?'),
      content: const Text('Your progress in this round will be lost.'),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Keep playing'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          child: const Text('Leave'),
        ),
      ],
    ),
  );

  return leave ?? false;
}
