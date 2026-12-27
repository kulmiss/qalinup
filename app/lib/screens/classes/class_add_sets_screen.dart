import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_toast.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../services/class_service.dart';
import '../../widgets/class_widgets.dart';
import '../../widgets/custom_app_bar.dart';

/// Teacher: pick which of my own sets are in the class. Saved at each tap.
class ClassAddSetsScreen extends StatefulWidget {
  final StudyClass studyClass;

  const ClassAddSetsScreen({super.key, required this.studyClass});

  @override
  State<ClassAddSetsScreen> createState() => _ClassAddSetsScreenState();
}

class _ClassAddSetsScreenState extends State<ClassAddSetsScreen> {
  late final Set<int> _inClass = {
    for (final s in widget.studyClass.sets) s.set.id,
  };
  final Set<int> _saving = {};
  List<StudySet>? _sets;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sets = await ClassService.mySets();
      if (mounted) setState(() => _sets = sets);
    } catch (e) {
      if (mounted) setState(() => _error = AppErrors.friendly(e));
    }
  }

  Future<void> _toggle(StudySet set, bool add) async {
    if (!_saving.add(set.id)) return;
    setState(() {});
    final id = widget.studyClass.id;
    try {
      await (add
          ? ClassService.addSet(id, set.id)
          : ClassService.removeSet(id, set.id));
      add ? _inClass.add(set.id) : _inClass.remove(set.id);
    } catch (e) {
      AppLogger.w('Set ${set.id} in class $id failed: $e', 'Class');
      if (mounted) AppToast.error(context, AppErrors.friendly(e));
    } finally {
      _saving.remove(set.id);
      if (mounted) setState(() {});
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
        title: Text(tr('Add sets')),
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
            title: tr("Couldn't load your sets"),
            text: _error,
            button: tr('Try again'),
            onPressed: () {
              setState(() => _error = null);
              _load();
            },
          ),
        ),
      );
    }
    final all = _sets;
    if (all == null) return const Center(child: CircularProgressIndicator());
    if (all.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: ClassMessage(
            icon: Icons.style_outlined,
            title: tr('You have no sets yet'),
            text: tr('Create a flashcard set first, then add it here.'),
          ),
        ),
      );
    }

    final q = _query.trim().toLowerCase();
    final sets = all.where((s) => s.title.toLowerCase().contains(q)).toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: sets.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) return _top(empty: sets.isEmpty);
        final set = sets[i - 1];
        final inClass = _inClass.contains(set.id);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ClassCard(
            padding: EdgeInsets.zero,
            child: CheckboxListTile(
              value: inClass,
              onChanged: _saving.contains(set.id)
                  ? null
                  : (v) => _toggle(set, v == true),
              title: Text(
                set.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: classTitle(context),
              ),
              subtitle: Text(
                [
                  cardsText(set.flashcardsCount),
                  if (set.visibleTo == 'just_me') tr('Private'),
                ].join(' · '),
                style: classSubtext(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _top({required bool empty}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: tr('Search'),
            prefixIcon: const Icon(Icons.search_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr('Your students can also open the private sets you add here. They can\'t change them.'),
          style: classSubtext(context),
        ),
        if (empty) ...[
          const SizedBox(height: 30),
          Text(
            tr('No matching sets'),
            textAlign: TextAlign.center,
            style: classSubtext(context),
          ),
        ],
      ],
    ),
  );
}
