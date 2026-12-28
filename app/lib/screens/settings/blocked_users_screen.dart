import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_toast.dart';
import '../../l10n/l10n.dart';
import '../../models/user_summary.dart';
import '../../services/block_service.dart';
import '../../widgets/class_widgets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/post_card.dart';

/// Settings → Blocked people: everyone you blocked, with "Unblock".
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  static const _tag = 'BlockedUsers';

  List<UserSummary>? _people;
  String? _error;

  /// Being unblocked right now.
  final _busy = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final people = await BlockService.all();
      if (!mounted) return;
      setState(() {
        _people = people;
        _error = null;
      });
    } catch (e) {
      AppLogger.w('Blocked people not loaded: $e', _tag);
      if (!mounted) return;
      if (_people != null) {
        AppToast.error(context, tr("Couldn't refresh"), description: AppErrors.friendly(e));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  Future<void> _unblock(UserSummary user) async {
    setState(() => _busy.add(user.id));
    try {
      await BlockService.unblock(user.id);
      if (!mounted) return;
      setState(() => _people = [..._people!.where((u) => u.id != user.id)]);
      AppToast.success(context, trf('{0} is unblocked', [user.name]));
    } catch (e) {
      AppLogger.e('Unblocking ${user.id} failed: $e', tag: _tag);
      if (!mounted) return;
      AppToast.error(context, tr("Couldn't unblock"), description: AppErrors.friendly(e));
    } finally {
      if (mounted) setState(() => _busy.remove(user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(tr('Blocked people')),
      ),
      body: SafeArea(top: false, child: _body()),
    );
  }

  Widget _body() {
    if (_error != null) {
      return Center(
        child: SingleChildScrollView(
          child: ClassMessage(
            icon: Icons.cloud_off_rounded,
            title: tr("Couldn't load the list"),
            text: _error,
            button: tr('Try again'),
            onPressed: _retry,
          ),
        ),
      );
    }
    final people = _people;
    if (people == null) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: people.isEmpty ? 1 : people.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => people.isEmpty
            ? ClassMessage(
                icon: Icons.block_rounded,
                title: tr('Nobody is blocked'),
                text: tr('To block someone, open the menu on their profile or post.'),
              )
            : _tile(people[i]),
      ),
    );
  }

  Widget _tile(UserSummary user) => ClassCard(
    key: ValueKey(user.id),
    child: Row(
      children: [
        UserAvatar(user: user, radius: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            user.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: classTitle(context),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: _busy.contains(user.id) ? null : () => _unblock(user),
          child: Text(tr('Unblock')),
        ),
      ],
    ),
  );
}
