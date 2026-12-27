import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:provider/provider.dart';

import '../Utils/app_errors.dart';
import '../Utils/app_toast.dart';
import '../l10n/l10n.dart';
import '../services/api_service.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';

/// One DiceBear avatar: a style + a seed.
class DiceAvatar {
  final String style;
  final String seed;

  const DiceAvatar(this.style, this.seed);

  String get url =>
      'https://api.dicebear.com/9.x/$style/png?seed=$seed&size=256';
}

/// Bottom sheet to pick a DiceBear profile picture (140+ choices).
class AvatarPickerSheet extends StatefulWidget {
  /// System nav-bar height, read from the screen behind the sheet
  /// (the sheet's own MediaQuery has it removed).
  final double bottomInset;

  const AvatarPickerSheet({super.key, this.bottomInset = 0});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => AvatarPickerSheet(
      bottomInset: MediaQuery.viewPaddingOf(context).bottom,
    ),
  );

  @override
  State<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<AvatarPickerSheet> {
  /// style key -> label (must match the server's allow-list).
  static const _styles = {
    'adventurer': 'Adventurer',
    'avataaars': 'Cartoon',
    'big-smile': 'Smile',
    'lorelei': 'Lorelei',
    'micah': 'Micah',
    'notionists': 'Sketch',
    'open-peeps': 'Peeps',
    'personas': 'Personas',
    'miniavs': 'Mini',
    'adventurer-neutral': 'Faces',
    'fun-emoji': 'Emoji',
    'bottts': 'Robots',
    'pixel-art': 'Pixel',
    'thumbs': 'Thumbs',
  };

  static const _baseSeeds = [
    'Amina', 'Hodan', 'Bashir', 'Nasra', 'Farah',
    'Idil', 'Yusuf', 'Sagal', 'Abdi', 'Hibo',
  ];

  String? _style; // null = all styles
  List<String> _seeds = _baseSeeds;
  DiceAvatar? _picked;
  bool _saving = false;

  List<DiceAvatar> get _avatars => [
    for (final style in _style == null ? _styles.keys : [_style!])
      for (final seed in _seeds) DiceAvatar(style, seed),
  ];

  void _shuffle() {
    HapticFeedback.selectionClick();
    final r = Random();
    setState(() {
      _seeds = List.generate(10, (_) => 'u${r.nextInt(1 << 31)}');
      _picked = null;
    });
  }

  Future<void> _save() async {
    final a = _picked;
    if (a == null) return;
    setState(() => _saving = true);

    try {
      final res = await ApiService().post(
        'user/avatar',
        {'style': a.style, 'seed': a.seed},
        requireAuth: true,
      );
      if (res is Map && res['status'] == false) {
        throw Exception(res['message'] ?? 'Something went wrong.');
      }
      final photo = res is Map && res['data'] is Map
          ? '${res['data']['photo'] ?? a.url}'
          : a.url;

      if (!mounted) return;
      await context.read<UserProvider>().setPhoto(photo);
      if (!mounted) return;
      Navigator.pop(context);
      AppToast.success(context, tr('Profile picture updated'));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.error(
        context,
        tr("Couldn't update your picture"),
        description: AppErrors.friendly(e),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext = scheme.onSurface.withValues(alpha: 0.6);
    final avatars = _avatars;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- Title + shuffle ----
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('Choose your avatar'),
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        trf('{0} options · tap shuffle for more', [avatars.length]),
                        style: TextStyle(color: subtext, fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: tr('Shuffle'),
                  onPressed: _saving ? null : _shuffle,
                  icon: const Icon(Icons.shuffle_rounded),
                ),
              ],
            ),
          ),

          // ---- Style chips ----
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _chip(tr('All'), null),
                for (final e in _styles.entries) _chip(e.value, e.key),
              ],
            ),
          ),

          // ---- Grid ----
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: avatars.length,
              itemBuilder: (_, i) {
                final a = avatars[i];
                final selected =
                    _picked?.style == a.style && _picked?.seed == a.seed;
                return _AvatarTile(
                  avatar: a,
                  selected: selected,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _picked = a);
                  },
                );
              },
            ),
          ),

          // ---- Save ----
          Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 12 + widget.bottomInset),
            child: SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _picked == null || _saving ? null : _save,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : AutoText(
                        tr('Save picture'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String? style) {
    final scheme = Theme.of(context).colorScheme;
    final on = _style == style;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: on,
        showCheckmark: false,
        onSelected: (_) => setState(() => _style = style),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: on ? AppTheme.accentText(context) : scheme.onSurface,
        ),
        selectedColor: scheme.primary.withValues(alpha: 0.12),
        side: BorderSide(
          color: on ? scheme.primary : scheme.onSurface.withValues(alpha: 0.12),
        ),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _AvatarTile extends StatelessWidget {
  final DiceAvatar avatar;
  final bool selected;
  final VoidCallback onTap;

  const _AvatarTile({
    required this.avatar,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: ClipOval(
              child: Container(
                color: scheme.onSurface.withValues(alpha: 0.06),
                child: CachedNetworkImage(
                  imageUrl: avatar.url,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => const SizedBox.expand(),
                  errorWidget: (_, _, _) => Icon(
                    Icons.person_rounded,
                    color: scheme.onSurface.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),
          if (selected)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
