import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../services/api_service.dart';
import '../../services/class_service.dart';
import '../../widgets/class_widgets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/post_card.dart';
import '../../widgets/auto_text.dart';

/// One class. Students see the sets; the teacher also gets the code, the
/// students and what each of them studied.
class ClassScreen extends StatefulWidget {
  /// From the list; the sets are loaded here.
  final StudyClass summary;

  const ClassScreen({super.key, required this.summary});

  @override
  State<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends State<ClassScreen> {
  static const _tag = 'Class';

  late StudyClass _class = widget.summary;
  List<ClassStudent> _students = const [];
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  int get _id => widget.summary.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final [c as StudyClass, students as List<ClassStudent>] = await Future.wait<Object>([
        ClassService.open(_id),
        if (widget.summary.isOwner)
          ClassService.students(_id)
        else
          Future.value(const <ClassStudent>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _class = c;
        _students = students;
        _loaded = true;
        _error = null;
      });
    } catch (e) {
      AppLogger.w('Class $_id not loaded: $e', _tag);
      if (!mounted) return;
      final gone = e is ApiException && e.statusCode == 404;
      if (_loaded && !gone) {
        AppToast.error(
          context,
          tr("Couldn't refresh"),
          description: AppErrors.friendly(e),
        );
      } else {
        // Also when it's gone: a removed student must not keep the old page.
        setState(() => _error = AppErrors.friendly(e));
      }
    }
  }

  /// Runs one change, then shows the class as the server has it now.
  Future<void> _do(Future<void> Function() change, {String? done}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await change();
      if (mounted && done != null) AppToast.success(context, done);
      await _load();
    } catch (e) {
      AppLogger.w('Class change failed: $e', _tag);
      if (mounted) AppToast.error(context, AppErrors.friendly(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ------------------------------------------------------------- the code

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _class.joinCode ?? ''));
    if (mounted) AppToast.info(context, tr('Copied'));
  }

  Future<void> _shareCode(BuildContext buttonContext) async {
    // iPad needs to know where the share popover should point.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final text = trf('Join my class "{0}" on {3}. Code: {1}\n{2}', [
      _class.name,
      _class.joinCode ?? '',
      _class.joinUrl ?? '',
      Constants.appNameStill,
    ]);
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: origin),
      );
    } catch (e) {
      AppLogger.w('Sharing the class failed: $e', _tag);
      await _copyCode();
    }
  }

  // ------------------------------------------------------------- the menu

  Future<void> _rename() async {
    final renamed = await ClassTextSheet<StudyClass>(
      title: tr('Rename class'),
      label: tr('Class name'),
      button: tr('Save'),
      initial: _class.name,
      maxLength: ClassService.maxName,
      onSubmit: (name) => ClassService.rename(_id, name),
    ).show(context);
    if (renamed != null && mounted) _load();
  }

  Future<void> _newCode() async {
    final yes = await confirmClassAction(
      context,
      title: tr('Make a new code?'),
      text: tr('The old code and link stop working. Students who already joined stay in the class.'),
      button: tr('New code'),
    );
    if (yes) await _do(() => ClassService.newCode(_id), done: tr('New class code'));
  }

  /// Delete (teacher) or leave (student), then back to the list.
  Future<void> _end() async {
    final owner = _class.isOwner;
    final yes = await confirmClassAction(
      context,
      title: owner ? tr('Delete class?') : tr('Leave class?'),
      text: owner
          ? tr('Students lose the class and its private sets. Your sets are not deleted.')
          : tr('You will lose access to the private sets of this class.'),
      button: owner ? tr('Delete') : tr('Leave'),
    );
    if (!yes || _busy || !mounted) return;
    setState(() => _busy = true);
    try {
      await (owner ? ClassService.delete(_id) : ClassService.leave(_id));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      AppLogger.w('Ending class $_id failed: $e', _tag);
      if (!mounted) return;
      setState(() => _busy = false);
      AppToast.error(context, AppErrors.friendly(e));
    }
  }

  // ------------------------------------------------------- sets, students

  Future<void> _addSets() async {
    await AppRoutes.openClassAddSets(context, _class);
    if (mounted) _load();
  }

  Future<void> _openSet(ClassSet s) async {
    await AppRoutes.openStudySet(context, s.set, canReport: !s.isMine);
    if (mounted) _load();
  }

  Future<void> _removeSet(StudySet set) async {
    final yes = await confirmClassAction(
      context,
      title: tr('Remove from class?'),
      text: trf('"{0}" is only taken out of this class. The set itself is not deleted.', [set.title]),
      button: tr('Remove'),
    );
    if (yes) await _do(() => ClassService.removeSet(_id, set.id));
  }

  Future<void> _removeStudent(ClassStudent s) async {
    final yes = await confirmClassAction(
      context,
      title: trf('Remove {0}?', [s.user.name]),
      text: tr('They lose access to the class. They can join again with the code, unless you make a new code.'),
      button: tr('Remove'),
    );
    if (yes) await _do(() => ClassService.removeStudent(_id, s.user.id));
  }

  // ------------------------------------------------------------- the page

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(_class.name),
        trailing: [if (_loaded && _error == null) _menu()],
      ),
      body: SafeArea(top: false, child: _body()),
    );
  }

  Widget _menu() => PopupMenuButton<VoidCallback>(
    enabled: !_busy,
    tooltip: tr('More'),
    icon: const Icon(Icons.more_vert_rounded),
    onSelected: (action) => action(),
    itemBuilder: (_) => [
      if (_class.isOwner) ...[
        PopupMenuItem(value: _rename, child: Text(tr('Rename class'))),
        PopupMenuItem(value: _newCode, child: Text(tr('New code'))),
      ],
      PopupMenuItem(
        value: _end,
        child: Text(
          _class.isOwner ? tr('Delete class') : tr('Leave class'),
          style: const TextStyle(color: Colors.redAccent),
        ),
      ),
    ],
  );

  Widget _body() {
    if (_error != null) {
      return Center(
        child: SingleChildScrollView(
          child: ClassMessage(
            icon: Icons.school_rounded,
            title: tr("Couldn't open the class"),
            text: _error,
            button: tr('Try again'),
            onPressed: () {
              setState(() {
                _error = null;
                _loaded = false;
              });
              _load();
            },
          ),
        ),
      );
    }
    if (!_loaded) return const Center(child: CircularProgressIndicator());

    final owner = _class.isOwner;
    final sets = _class.sets;
    const side = EdgeInsets.symmetric(horizontal: 16);

    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(child: owner ? _codeCard() : _teacher()),
          ),
          _header(
            '${tr('Sets')} (${sets.length})',
            owner
                ? TextButton.icon(
                    onPressed: _busy ? null : _addSets,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(tr('Add sets')),
                  )
                : null,
          ),
          if (sets.isEmpty)
            SliverToBoxAdapter(
              child: ClassMessage(
                icon: Icons.style_outlined,
                title: tr('No sets yet'),
                text: owner
                    ? tr('Add your flashcard sets, so your students can study them.')
                    : tr('Your teacher has not added any sets yet.'),
              ),
            ),
          SliverPadding(
            padding: side,
            sliver: SliverList.builder(
              itemCount: sets.length,
              itemBuilder: (_, i) => _setTile(sets[i]),
            ),
          ),
          if (owner) ...[
            _header('${tr('Students')} (${_students.length})', null),
            if (_students.isEmpty)
              SliverToBoxAdapter(
                child: ClassMessage(
                  icon: Icons.group_add_rounded,
                  title: tr('No students yet'),
                  text: tr('Share the class code. Students enter it under Classes.'),
                ),
              ),
            SliverPadding(
              padding: side,
              sliver: SliverList.builder(
                itemCount: _students.length,
                itemBuilder: (_, i) => _studentTile(_students[i]),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _header(String text, Widget? action) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(20, 18, 12, 6),
    sliver: SliverToBoxAdapter(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: FitWords(
                text,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    ),
  );

  Widget _teacher() => ClassCard(
    child: Row(
      children: [
        UserAvatar(user: _class.owner, radius: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trf('Teacher: {0}', [_class.owner?.name ?? tr('Unknown')]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: classTitle(context),
              ),
              Text(studentsText(_class.membersCount), style: classSubtext(context)),
            ],
          ),
        ),
      ],
    ),
  );

  /// Less than usual, so two buttons with an icon fit next to each other.
  static const _codeButtonPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 14);

  Widget _codeCard() => ClassCard(
    child: Column(
      children: [
        Text(tr('Class code'), style: classSubtext(context)),
        const SizedBox(height: 4),
        FittedBox(
          child: SelectableText(
            _class.joinCode ?? '',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: 5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _copyCode,
                style: OutlinedButton.styleFrom(padding: _codeButtonPadding),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: AutoText(tr('Copy')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Builder(
                builder: (ctx) => FilledButton.icon(
                  onPressed: () => _shareCode(ctx),
                  style: FilledButton.styleFrom(padding: _codeButtonPadding),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: AutoText(tr('Share')),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _setTile(ClassSet s) {
    final set = s.set;
    final percent = masteredPercent(set.masteredCount, set.flashcardsCount);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClassCard(
        onTap: () => _openSet(s),
        child: Row(
          children: [
            const ClassIcon(Icons.style_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    set.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: classTitle(context),
                  ),
                  Text(
                    [
                      cardsText(set.flashcardsCount),
                      if (set.studiedCount > 0) trf('{0}% mastered', [percent]),
                    ].join(' · '),
                    style: classSubtext(context),
                  ),
                ],
              ),
            ),
            if (_class.isOwner)
              IconButton(
                tooltip: tr('Remove from class'),
                onPressed: _busy ? null : () => _removeSet(set),
                icon: const Icon(Icons.close_rounded, size: 20),
              )
            else
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  /// One line per student; opens to one line per set.
  Widget _studentTile(ClassStudent s) {
    final sets = _class.sets;
    final total = sets.fold(0, (sum, c) => sum + c.set.flashcardsCount);
    final started = sets.where((c) => s.sets.containsKey(c.set.id)).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClassCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          key: PageStorageKey('student-${s.user.id}'),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: UserAvatar(user: s.user, radius: 20),
          title: Text(
            s.user.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: classTitle(context),
          ),
          subtitle: Text(
            started == 0
                ? tr('Not started yet')
                : [
                    trf('{0} of {1} sets', [started, sets.length]),
                    trf('{0}% mastered', [masteredPercent(s.mastered, total)]),
                    PostCard.ago(s.lastStudiedAt),
                  ].where((t) => t.isNotEmpty).join(' · '),
            style: classSubtext(context),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in sets) _progressRow(c.set, s.sets[c.set.id]),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _busy ? null : () => _removeStudent(s),
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                child: Text(tr('Remove student')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(StudySet set, StudentSetProgress? p) {
    final percent = masteredPercent(p?.mastered ?? 0, set.flashcardsCount);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  set.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                p == null ? '–' : trf('{0}% mastered', [percent]),
                style: classSubtext(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(minHeight: 6, value: percent / 100),
          ),
          const SizedBox(height: 4),
          Text(
            p == null
                ? tr('Not started yet')
                : [
                    p.sessions == 1
                        ? tr('1 session')
                        : trf('{0} sessions', [p.sessions]),
                    trf('{0} cards studied', [p.cardsStudied]),
                    trf('{0} still learning', [p.learning]),
                    PostCard.ago(p.lastStudiedAt),
                  ].where((t) => t.isNotEmpty).join(' · '),
            style: classSubtext(context).copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
