import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../l10n/l10n.dart';
import '../../models/post.dart';
import '../../models/study_set.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../services/config_service.dart';
import '../../widgets/home_bottom_nav_bar.dart';
import '../../widgets/post_card.dart';
import 'create_set_screen.dart';
import '../../widgets/auto_text.dart';
import '../../Utils/app_theme.dart';
import '../../l10n/counts.dart';
import '../../widgets/scroll_when_small.dart';

// ---------------- Palette (light + dark) ----------------
class _Pal {
  final Color bg,
      card,
      text,
      subtext,
      accent,
      pill,
      pillText,
      border,
      searchBg,
      track,
      tabBorder;

  const _Pal({
    required this.bg,
    required this.card,
    required this.text,
    required this.subtext,
    required this.accent,
    required this.pill,
    required this.pillText,
    required this.border,
    required this.searchBg,
    required this.track,
    required this.tabBorder,
  });

  static _Pal of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? const _Pal(
            bg: Color(0xFF0A092D),
            card: Color(0xFF2E3856),
            text: Colors.white,
            subtext: Color(0xFFB6BAD4),
            accent: Color(0xFF4255FF),
            pill: Color(0xFF3E4A6E),
            pillText: Color(0xFFE2E4F0),
            border: Color(0xFF2E3856),
            searchBg: Color(0xFF2E3856),
            track: Color(0xFF2E3856),
            tabBorder: Colors.white,
          )
        : const _Pal(
            bg: Color(0xFFF6F7FB),
            card: Colors.white,
            text: Color(0xFF282E3E),
            subtext: Color(0xFF586380),
            accent: Color(0xFF4255FF),
            pill: Color(0xFFEDEFFF),
            pillText: Color(0xFF2E3856),
            border: Color(0xFFD9DDE8),
            searchBg: Colors.white,
            track: Color(0xFFE3E6F0),
            tabBorder: Color(0xFF4255FF),
          );
  }
}

/// [item] back at its old place, also when the list was loaded again since.
List<T> _putBack<T>(List<T> list, int index, T item, bool Function(T) same) =>
    list.any(same) ? list : ([...list]..insert(index.clamp(0, list.length), item));

/// "Today", "This week", "This month" or "Older" for a date.
String _dateLabel(DateTime? date) {
  final d = date?.toLocal();
  if (d == null) return tr('Older');
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (!d.isBefore(today)) return tr('Today');
  if (today.difference(d).inDays < 7) return tr('This week');
  if (d.year == now.year && d.month == now.month) return tr('This month');
  return tr('Older');
}

// ---------------- Screen ----------------
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  /// Bumped to make every Library tab reload quietly (keeps the list
  /// on screen, swaps in the fresh data when it arrives).
  static final ValueNotifier<int> refreshTick = ValueNotifier(0);

  /// Reload all tabs: after creating/editing/studying, or opening Library.
  static void refresh() => refreshTick.value++;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen>
    with SingleTickerProviderStateMixin {
  static const _tag = 'CollectionScreen';

  late final TabController _tabs;
  /// Read once, so the tab count can't change while the screen is open.
  final bool _postsOn = ConfigService.postsEnabled;
  final bool _setsOn = ConfigService.setsEnabled;

  late final List<String> _tabLabels = [
    if (_setsOn) ...[tr('Recent'), tr('Saved'), tr('Your flashcards')],
    if (_postsOn) tr('Your posts'),
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: _tabLabels.length, vsync: this)
      ..addListener(() {
        // Fires twice per switch; log only once it has settled.
        if (!_tabs.indexIsChanging) {
          AppLogger.i('Tab switched to "${_tabLabels[_tabs.index]}"', _tag);
        }
      });
    AppLogger.i('Collection screen opened', _tag);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    final anim = _tabs.animation!;

    return ColoredBox(
      color: p.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: AutoText(
                    tr('Your library'),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: p.text,
                    ),
                  ),
                ),
                // Same "Create" sheet as the bottom bar's +.
                IconButton(
                  tooltip: tr('Create'),
                  onPressed: () => HomeBottomNavBar.showCreateSheet(context),
                  icon: Icon(Icons.add, size: 30, color: p.text),
                ),
              ],
            ),
          ),
          // Sets and posts both turned off: nothing to list.
          if (_tabLabels.isEmpty)
            Expanded(child: Center(child: Text(tr('Nothing here yet'))))
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: SizedBox(
                height: 42,
                child: TabBar(
                  controller: _tabs,
                  // 4 tabs don't fit a phone width: scroll sideways.
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  // No sliding indicator — each tab draws its own border.
                  indicator: const BoxDecoration(),
                  labelPadding: EdgeInsets.zero,
                  dividerColor: Colors.transparent,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  labelColor: p.text,
                  unselectedLabelColor: p.subtext,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  tabs: [
                    for (var i = 0; i < _tabLabels.length; i++)
                      AnimatedBuilder(
                        animation: anim,
                        builder: (context, child) {
                          // Switches instantly — no fading, no sliding.
                          final selected = anim.value.round() == i;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? Colors.transparent : p.track,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: selected
                                    ? p.tabBorder
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: child,
                          );
                        },
                        child: Text(_tabLabels[i]),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  if (_setsOn) ...const [
                    _RecentSetsTab(),
                    _SavedSetsTab(),
                    _StudySetsTab(),
                  ],
                  if (_postsOn) const _PostsTab(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- Recents tab ----------------
/// A set you've studied, with when and whether it's yours.
class _RecentSet {
  final StudySet set;
  final DateTime? lastStudiedAt;
  final bool mine;

  const _RecentSet(this.set, this.lastStudiedAt, this.mine);

  factory _RecentSet.fromJson(Map<String, dynamic> json) => _RecentSet(
    StudySet.fromJson(json),
    DateTime.tryParse('${json['last_studied_at'] ?? ''}'),
    json['is_mine'] == true,
  );
}

class _RecentSetsTab extends StatefulWidget {
  const _RecentSetsTab();

  @override
  State<_RecentSetsTab> createState() => _RecentSetsTabState();
}

class _RecentSetsTabState extends State<_RecentSetsTab>
    with AutomaticKeepAliveClientMixin {
  static const _tag = 'RecentSetsTab';

  List<_RecentSet> _items = [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
    CollectionScreen.refreshTick.addListener(_onRefresh);
    BlockService.changed.addListener(_onRefresh);
  }

  @override
  void dispose() {
    CollectionScreen.refreshTick.removeListener(_onRefresh);
    BlockService.changed.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) _load(refresh: true);
  }

  int _requestId = 0; // an older answer can come later

  Future<void> _load({bool refresh = false}) async {
    final id = ++_requestId;
    refresh = refresh && !_loading; // the first load still shows its spinner
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    AppLogger.i(
      refresh ? 'Refreshing recent sets' : 'Loading recent sets',
      _tag,
    );

    try {
      final res = await ApiService().get(
        'study-sets/recent',
        requireAuth: true,
        forceRefresh: true,
      );
      final list = (res as List)
          .map((e) => _RecentSet.fromJson(e as Map<String, dynamic>))
          .toList();

      AppLogger.i('Loaded ${list.length} recent sets', _tag);

      if (mounted && id == _requestId) {
        setState(() {
          _items = list;
          _error = null;
        });
      }
    } catch (e) {
      AppLogger.e('Recent sets load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      if (refresh && _items.isNotEmpty) {
        AppToast.error(context, tr("Couldn't refresh"), description: tr('Check your connection and try again.'));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && id == _requestId && !refresh) {
        setState(() => _loading = false);
      }
    }
  }

  /// Open a set (Library reloads when it closes, so it moves to the top).
  Future<void> _open(_RecentSet item) async {
    AppLogger.i('Opening recent set ${item.set.id}', _tag);
    // Your own set: no "report"/"save" buttons.
    await AppRoutes.openStudySet(context, item.set, canReport: !item.mine);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final p = _Pal.of(context);

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: p.accent));
    }

    if (_error != null) {
      return _EmptyState(
        icon: Icons.wifi_off_rounded,
        title: tr('Couldn\'t load recent sets'),
        subtitle: _error!,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.accent),
          onPressed: _load,
          child: Text(tr('Try again')),
        ),
      );
    }

    final q = _query.toLowerCase();
    final filtered = _items
        .where((r) => q.isEmpty || r.set.title.toLowerCase().contains(q))
        .toList();

    // Already newest first, so groups come out in order.
    final groups = <String, List<_RecentSet>>{};
    for (final r in filtered) {
      groups.putIfAbsent(_dateLabel(r.lastStudiedAt), () => []).add(r);
    }

    return RefreshIndicator(
      color: p.accent,
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _SearchField(onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 12),
          if (_items.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 60),
              child: _EmptyState(
                icon: Icons.history_rounded,
                title: tr('Nothing studied yet'),
                subtitle: tr('Sets you start studying will show up here.'),
              ),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  tr('No matching sets'),
                  style: TextStyle(color: p.subtext),
                ),
              ),
            )
          else
            for (final entry in groups.entries) ...[
              _SectionHeader(entry.key),
              for (final r in entry.value) ...[
                _StudySetCard(set: r.set, onTap: () => _open(r)),
                const SizedBox(height: 4),
              ],
            ],
        ],
      ),
    );
  }
}

// ---------------- Study sets tab ----------------
class _StudySetsTab extends StatefulWidget {
  const _StudySetsTab();

  @override
  State<_StudySetsTab> createState() => _StudySetsTabState();
}

class _StudySetsTabState extends State<_StudySetsTab>
    with AutomaticKeepAliveClientMixin {
  static const _tag = 'StudySetsTab';

  List<StudySet> _sets = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  String _filter = 'all';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
    CollectionScreen.refreshTick.addListener(_onRefresh);
  }

  @override
  void dispose() {
    CollectionScreen.refreshTick.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) _load(refresh: true);
  }

  int _requestId = 0; // an older answer can come later

  Future<void> _load({bool refresh = false}) async {
    final id = ++_requestId;
    refresh = refresh && !_loading; // the first load still shows its spinner
    // Full-screen spinner only on first load; pull-to-refresh keeps the list.
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    AppLogger.i(refresh ? 'Refreshing study sets' : 'Loading study sets', _tag);

    try {
      // Always fresh: these are the user's own, editable sets, so a
      // 10-min cached list could show edits or deletions undone.
      // (ApiService still falls back to cache when offline.)
      final res = await ApiService().get(
        'study-sets',
        requireAuth: true,
        forceRefresh: true,
      );
      final list = (res as List)
          .map((e) => StudySet.fromJson(e as Map<String, dynamic>))
          .toList();

      AppLogger.i('Loaded ${list.length} study sets', _tag);

      if (mounted && id == _requestId) {
        setState(() {
          _sets = list;
          _error = null;
        });
      }
    } catch (e) {
      AppLogger.e('Study sets load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      if (refresh && _sets.isNotEmpty) {
        AppToast.error(context, tr("Couldn't refresh"), description: tr('Check your connection and try again.'));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && id == _requestId && !refresh) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _editSet(StudySet set) async {
    AppLogger.i('Opening editor for set ${set.id}', _tag);
    final result = await AppRoutes.openCreateSet(context, set: set);
    if (!mounted) return;

    if (result is StudySet) {
      AppLogger.i('Set ${result.id} updated in list', _tag);
      setState(() {
        _sets = [for (final s in _sets) s.id == result.id ? result : s];
      });
    } else if (result is SetDeleted) {
      AppLogger.i('Set ${result.id} deleted from editor', _tag);
      setState(() => _sets = _sets.where((s) => s.id != result.id).toList());
    }
  }

  Future<void> _deleteSet(StudySet set) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Delete set?')),
        content: Text(
          trf('"{0}" and all its flashcards will be deleted. This can\'t be undone.', [set.title]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              tr('Delete'),
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    // Optimistic: remove now, put it back if the server refuses.
    final index = _sets.indexWhere((s) => s.id == set.id);
    setState(() => _sets = _sets.where((s) => s.id != set.id).toList());
    AppLogger.i('Deleting set ${set.id}', _tag);

    try {
      await ApiService().deleteForGood('study-sets/${set.id}');
      AppLogger.i('Set ${set.id} deleted', _tag);
      if (!mounted) return;
      AppToast.success(context, tr('Study set deleted'));
    } catch (e) {
      AppLogger.e('Delete set ${set.id} failed: $e', tag: _tag);
      if (!mounted) return;
      setState(() => _sets = _putBack(_sets, index, set, (s) => s.id == set.id));
      AppToast.error(context, tr("Couldn't delete"), description: AppErrors.friendly(e));
    }
  }

  /// Groups sets under "Today", "This week", "This month", "Older".
  Map<String, List<StudySet>> _grouped(List<StudySet> sets) {
    final out = <String, List<StudySet>>{};
    for (final s in sets) {
      out.putIfAbsent(_dateLabel(s.createdAt), () => []).add(s);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final p = _Pal.of(context);

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: p.accent));
    }

    if (_error != null) {
      return _EmptyState(
        icon: Icons.wifi_off_rounded,
        title: tr('Couldn\'t load your sets'),
        subtitle: _error!,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.accent),
          onPressed: _load,
          child: Text(tr('Try again')),
        ),
      );
    }

    final q = _query.toLowerCase();
    final filtered = _sets
        .where((s) => _filter == 'all' || s.visibleTo == _filter)
        .where((s) => q.isEmpty || s.title.toLowerCase().contains(q))
        .toList();
    final groups = _grouped(filtered);

    return RefreshIndicator(
      color: p.accent,
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _FilterDropdown(
              value: _filter,
              onChanged: (v) {
                AppLogger.i('Filter changed to "$v"', _tag);
                setState(() => _filter = v);
              },
            ),
          ),
          const SizedBox(height: 16),
          _SearchField(onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 12),
          if (_sets.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 60),
              child: _EmptyState(
                icon: Icons.style_rounded,
                title: tr('No flashcard sets yet'),
                subtitle: tr('Sets you create will show up here.'),
              ),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  tr('No matching sets'),
                  style: TextStyle(color: p.subtext),
                ),
              ),
            )
          else
            for (final entry in groups.entries) ...[
              _SectionHeader(entry.key),
              for (final s in entry.value) ...[
                _StudySetCard(
                  set: s,
                  onEdit: () => _editSet(s),
                  onDelete: () => _deleteSet(s),
                ),
                const SizedBox(height: 4),
              ],
            ],
        ],
      ),
    );
  }
}

// ---------------- Saved sets tab ----------------
class _SavedSetsTab extends StatefulWidget {
  const _SavedSetsTab();

  @override
  State<_SavedSetsTab> createState() => _SavedSetsTabState();
}

class _SavedSetsTabState extends State<_SavedSetsTab>
    with AutomaticKeepAliveClientMixin {
  static const _tag = 'SavedSetsTab';

  List<StudySet> _sets = [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
    CollectionScreen.refreshTick.addListener(_onRefresh);
    BlockService.changed.addListener(_onRefresh);
  }

  @override
  void dispose() {
    CollectionScreen.refreshTick.removeListener(_onRefresh);
    BlockService.changed.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) _load(refresh: true);
  }

  int _requestId = 0; // an older answer can come later

  Future<void> _load({bool refresh = false}) async {
    final id = ++_requestId;
    refresh = refresh && !_loading; // the first load still shows its spinner
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    AppLogger.i(refresh ? 'Refreshing saved sets' : 'Loading saved sets', _tag);

    try {
      final res = await ApiService().get(
        'study-sets/saved',
        requireAuth: true,
        forceRefresh: true,
      );
      final list = (res as List)
          .map((e) => StudySet.fromJson(e as Map<String, dynamic>))
          .toList();

      AppLogger.i('Loaded ${list.length} saved sets', _tag);

      if (mounted && id == _requestId) {
        setState(() {
          _sets = list;
          _error = null;
        });
      }
    } catch (e) {
      AppLogger.e('Saved sets load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      if (refresh && _sets.isNotEmpty) {
        AppToast.error(context, tr("Couldn't refresh"), description: tr('Check your connection and try again.'));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && id == _requestId && !refresh) {
        setState(() => _loading = false);
      }
    }
  }

  /// Open a set (Library reloads when it closes, in case it was unsaved).
  Future<void> _open(StudySet set) async {
    AppLogger.i('Opening saved set ${set.id}', _tag);
    await AppRoutes.openStudySet(context, set);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final p = _Pal.of(context);

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: p.accent));
    }

    if (_error != null) {
      return _EmptyState(
        icon: Icons.wifi_off_rounded,
        title: tr('Couldn\'t load saved sets'),
        subtitle: _error!,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.accent),
          onPressed: _load,
          child: Text(tr('Try again')),
        ),
      );
    }

    final q = _query.toLowerCase();
    final filtered = _sets
        .where((s) => q.isEmpty || s.title.toLowerCase().contains(q))
        .toList();

    return RefreshIndicator(
      color: p.accent,
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _SearchField(onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 12),
          if (_sets.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 60),
              child: _EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: tr('No saved sets yet'),
                subtitle: tr('Tap the bookmark on any set to keep it here.'),
              ),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  tr('No matching sets'),
                  style: TextStyle(color: p.subtext),
                ),
              ),
            )
          else
            for (final s in filtered) ...[
              _StudySetCard(set: s, onTap: () => _open(s)),
              const SizedBox(height: 4),
            ],
        ],
      ),
    );
  }
}

// ---------------- Posts tab ----------------
class _PostsTab extends StatefulWidget {
  const _PostsTab();

  @override
  State<_PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends State<_PostsTab>
    with AutomaticKeepAliveClientMixin {
  static const _tag = 'PostsTab';

  List<Post> _posts = [];
  bool _loading = true;
  String? _error;
  String _filter = 'all';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
    CollectionScreen.refreshTick.addListener(_onRefresh);
  }

  @override
  void dispose() {
    CollectionScreen.refreshTick.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) _load(refresh: true);
  }

  int _requestId = 0; // an older answer can come later

  Future<void> _load({bool refresh = false}) async {
    final id = ++_requestId;
    refresh = refresh && !_loading; // the first load still shows its spinner
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    AppLogger.i(refresh ? 'Refreshing posts' : 'Loading posts', _tag);

    try {
      // Always fresh: these are the user's own, editable posts, so a
      // 10-min cached list could show edits or deletions undone.
      // (ApiService still falls back to cache when offline.)
      final res = await ApiService().get(
        'posts',
        requireAuth: true,
        forceRefresh: true,
      );
      final list = (res as List)
          .map((e) => Post.fromJson(e as Map<String, dynamic>))
          .toList();

      AppLogger.i('Loaded ${list.length} posts', _tag);

      if (mounted && id == _requestId) {
        setState(() {
          _posts = list;
          _error = null;
        });
      }
    } catch (e) {
      AppLogger.e('Posts load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      if (refresh && _posts.isNotEmpty) {
        AppToast.error(context, tr("Couldn't refresh"), description: tr('Check your connection and try again.'));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && id == _requestId && !refresh) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openComposer() async {
    AppLogger.i('Opening post composer', _tag);
    final post = await AppRoutes.openCreatePost(context);
    // Show the new post straight away, no refetch needed.
    if (post != null && mounted) {
      AppLogger.i('Post ${post.id} created, added to top of list', _tag);
      setState(() => _posts = [post, ..._posts.where((p) => p.id != post.id)]);
    } else {
      AppLogger.i('Post composer closed without posting', _tag);
    }
  }

  Future<void> _editPost(Post post) async {
    AppLogger.i('Opening editor for post ${post.id}', _tag);
    final updated = await AppRoutes.openCreatePost(context, post: post);
    if (updated != null && mounted) {
      AppLogger.i('Post ${updated.id} updated in list', _tag);
      setState(() {
        _posts = [for (final p in _posts) p.id == updated.id ? updated : p];
      });
    }
  }

  Future<void> _deletePost(Post post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Delete post?')),
        content: Text(tr('This can\'t be undone.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              tr('Delete'),
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    // Optimistic: remove now, put it back if the server refuses.
    final index = _posts.indexWhere((p) => p.id == post.id);
    setState(() => _posts = _posts.where((p) => p.id != post.id).toList());
    AppLogger.i('Deleting post ${post.id}', _tag);

    try {
      await ApiService().deleteForGood('posts/${post.id}');
      AppLogger.i('Post ${post.id} deleted', _tag);
      if (!mounted) return;
      AppToast.success(context, tr('Post deleted'));
    } catch (e) {
      AppLogger.e('Delete post ${post.id} failed: $e', tag: _tag);
      if (!mounted) return;
      setState(() => _posts = _putBack(_posts, index, post, (p) => p.id == post.id));
      AppToast.error(context, tr("Couldn't delete"), description: AppErrors.friendly(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final p = _Pal.of(context);

    if (_loading) {
      // Skeleton feed instead of a bare spinner.
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: const [
          PostCardSkeleton(),
          SizedBox(height: 14),
          PostCardSkeleton(withImage: false),
          SizedBox(height: 14),
          PostCardSkeleton(),
        ],
      );
    }

    if (_error != null) {
      return _EmptyState(
        icon: Icons.wifi_off_rounded,
        title: tr('Couldn\'t load your posts'),
        subtitle: _error!,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.accent),
          onPressed: _load,
          child: Text(tr('Try again')),
        ),
      );
    }

    final filtered = _filter == 'all'
        ? _posts
        : _posts.where((post) => post.visibleTo == _filter).toList();

    return RefreshIndicator(
      color: p.accent,
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _FilterDropdown(
              value: _filter,
              onChanged: (v) {
                AppLogger.i('Posts filter changed to "$v"', _tag);
                setState(() => _filter = v);
              },
            ),
          ),
          const SizedBox(height: 12),
          _ComposerPrompt(onTap: _openComposer),
          const SizedBox(height: 16),
          if (_posts.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 24),
              child: _EmptyState(
                icon: Icons.article_outlined,
                title: tr('No posts yet'),
                subtitle: tr('Share your first post with your class.'),
              ),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  tr('No matching posts'),
                  style: TextStyle(color: p.subtext),
                ),
              ),
            )
          else
            for (final post in filtered) ...[
              PostCard(
                key: ValueKey(post.id),
                post: post,
                onEdit: () => _editPost(post),
                onDelete: () => _deletePost(post),
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

/// "What's on your mind?" bar that opens the composer.
class _ComposerPrompt extends StatelessWidget {
  final VoidCallback onTap;

  const _ComposerPrompt({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);

    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.accent.withValues(alpha: 0.12),
                ),
                child: Icon(Icons.edit_rounded, color: AppTheme.accentText(context), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: p.track,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: AutoText(
                    tr('Share something with your class…'),
                    style: TextStyle(
                      color: p.subtext,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              IconButton(
  tooltip: tr('Add image'),
                onPressed: onTap,
                icon: Icon(Icons.image_outlined, color: AppTheme.accentText(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Pieces ----------------
class _SearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchField({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return TextField(
      onChanged: onChanged,
      style: TextStyle(color: p.text),
      decoration: InputDecoration(
        hintText: tr('Search'),
        hintStyle: TextStyle(color: p.subtext),
        prefixIcon: Icon(Icons.search_rounded, color: p.subtext),
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.subtext, width: 2.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.accent, width: 3),
        ),
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({required this.value, required this.onChanged});

  static const _options = {
    'all': 'All',
    'everyone': 'Public',
    'just_me': 'Only me',
    'people_with_link': 'Anyone with link',
  };

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);

    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      color: p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final e in _options.entries)
          PopupMenuItem(
            value: e.key,
            child: Text(
              e.value,
              style: TextStyle(
                color: p.text,
                fontWeight: e.key == value ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _options[value]!,
                style: TextStyle(
                  color: p.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.filter_list_rounded, color: p.subtext, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: p.subtext,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Divider(color: p.border, thickness: 1.5)),
        ],
      ),
    );
  }
}

class _StudySetCard extends StatelessWidget {
  final StudySet set;

  /// Null for sets that aren't yours — hides the edit/delete menu.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Overrides the default "open detail" tap.
  final VoidCallback? onTap;

  const _StudySetCard({
    required this.set,
    this.onEdit,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    // Grey while in progress, cyan when not started or fully mastered.
    final grey = set.inProgress;
    final terms = termsText(set.flashcardsCount);
    final meta = TextStyle(
      fontSize: 13,
      color: p.subtext,
      fontWeight: FontWeight.w700,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (onTap != null) return onTap!();
          AppLogger.i('Opening study set ${set.id}', 'StudySetCard');
          // Your own set: no "report"/"save" buttons.
          AppRoutes.openStudySet(context, set, canReport: false);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: grey
                      ? p.subtext.withValues(alpha: 0.12)
                      : p.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.style_outlined,
                  color: grey ? p.subtext : Colors.cyan,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      set.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    AutoText(
                      trf('Flashcard set · {0} · by {1}', [terms, set.authorName ?? tr('You')]),
                      style: meta,
                    ),
                  ],
                ),
              ),
              if (onEdit != null && onDelete != null)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: p.subtext),
                  color: p.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (v) => v == 'edit' ? onEdit!() : onDelete!(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: p.text),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(tr('Edit set'), style: TextStyle(color: p.text)),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Colors.redAccent,
                          ),
                          SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              tr('Delete set'),
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final p = _Pal.of(context);
    return ScrollWhenSmall(child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppTheme.accentText(context)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.subtext),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    ));
  }
}
