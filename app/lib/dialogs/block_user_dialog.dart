import 'package:flutter/material.dart';

import '../Utils/app_errors.dart';
import '../Utils/app_logger.dart';
import '../Utils/app_toast.dart';
import '../l10n/l10n.dart';
import '../services/block_service.dart';

/// Asks "Block Omar?", blocks, and tells how it went. Open screens drop the
/// person by themselves (see [BlockService.changed]).
Future<void> confirmBlockUser(
  BuildContext context, {
  required int userId,
  required String? name,
}) async {
  final who = (name ?? '').trim().isEmpty ? tr('Someone') : name!.trim();
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true, // long names and big text on small phones
      title: Text(trf('Block {0}?', [who])),
      content: Text(
        tr("You won't see each other's posts, sets or profile. They are not told. Classes you are both in keep working. You can unblock them in Settings."),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(tr('Cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          child: Text(tr('Block')),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return;

  // The post or profile may be gone when the answer comes, so the message
  // is shown from the navigator, which stays.
  final stays = Navigator.of(context, rootNavigator: true).context;
  try {
    await BlockService.block(userId);
    if (stays.mounted) AppToast.success(stays, trf('{0} is blocked', [who]));
  } catch (e) {
    AppLogger.e('Blocking $userId failed: $e', tag: 'BlockUser');
    if (stays.mounted) {
      AppToast.error(stays, tr("Couldn't block"), description: AppErrors.friendly(e));
    }
  }
}
