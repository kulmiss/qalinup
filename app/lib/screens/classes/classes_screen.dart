import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../l10n/l10n.dart';
import '../../services/class_service.dart';
import '../../widgets/class_widgets.dart';
import '../../widgets/custom_app_bar.dart';

/// My classes: the ones I teach and the ones I joined.
class ClassesScreen extends StatefulWidget {
  /// From a class link (/c/CODE): opens "Join class" with the code filled
  /// in. The person still has to say yes.
  final String? joinCode;

  const ClassesScreen({super.key, this.joinCode});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  static const _tag = 'Classes';

  List<StudyClass>? _classes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.joinCode != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _join(widget.joinCode!);
      });
    }
  }

  Future<void> _load() async {
    try {
      final classes = await ClassService.all();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _error = null;
      });
    } catch (e) {
      AppLogger.w('Classes not loaded: $e', _tag);
      if (!mounted) return;
      if (_classes != null) {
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

  Future<void> _open(StudyClass c) async {
    await AppRoutes.openClass(context, c);
    if (mounted) _load(); // renamed, left, deleted, new numbers...
  }

  Future<void> _create() async {
    final made = await ClassTextSheet<StudyClass>(
      title: tr('Create class'),
      label: tr('Class name'),
      button: tr('Create class'),
      maxLength: ClassService.maxName,
      onSubmit: ClassService.create,
    ).show(context);
    if (made != null && mounted) _open(made);
  }

  Future<void> _join([String code = '']) async {
    final joined = await ClassTextSheet<StudyClass>(
      title: tr('Join class'),
      label: tr('Class code'),
      button: tr('Join class'),
      note: tr('Your teacher will see your name and what you study in this class.'),
      initial: code,
      maxLength: 32,
      isCode: true,
      onSubmit: ClassService.join,
    ).show(context);
    if (joined != null && mounted) _open(joined);
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(tr('Classes')),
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
            title: tr("Couldn't load your classes"),
            text: _error,
            button: tr('Try again'),
            onPressed: _retry,
          ),
        ),
      );
    }
    final classes = _classes;
    if (classes == null) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _button(Icons.login_rounded, tr('Join class'), _join),
          const SizedBox(height: 10),
          _button(Icons.add_rounded, tr('Create class'), _create),
          const SizedBox(height: 18),
          if (classes.isEmpty)
            ClassMessage(
              icon: Icons.school_rounded,
              title: tr('No classes yet'),
              text: tr('Join with the code from your teacher, or create a class and share the code with your students.'),
            ),
          for (final c in classes) ...[
            _tile(c),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _button(IconData icon, String label, VoidCallback onPressed) =>
      FilledButton.tonalIcon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: Icon(icon),
        label: Text(label),
      );

  Widget _tile(StudyClass c) => ClassCard(
    onTap: () => _open(c),
    child: Row(
      children: [
        ClassIcon(c.isOwner ? Icons.co_present_rounded : Icons.school_rounded),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: classTitle(context),
              ),
              const SizedBox(height: 2),
              Text(
                c.isOwner
                    ? tr('You are the teacher')
                    : trf('Teacher: {0}', [c.owner?.name ?? tr('Unknown')]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: classSubtext(context),
              ),
              Text(
                '${studentsText(c.membersCount)} · ${setsText(c.setsCount)}',
                style: classSubtext(context),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
