import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/study_set_widgets.dart';
import '../../Utils/app_theme.dart';
import '../../l10n/counts.dart';

const _wrongRed = Color(0xFFFF4D67);

/// Hard cap on questions per test, whatever the set size.
const kMaxTestQuestions = 30;

/// Question types you can turn on in Test options.
enum QType {
  multipleChoice(
    'Multiple choice',
    'Pick the right definition',
    Icons.list_rounded,
  ),
  trueFalse(
    'True / False',
    'Is this the right definition?',
    Icons.rule_rounded,
  ),
  written('Written', 'Type the definition yourself', Icons.edit_rounded);

  final String label;
  final String subtitle;
  final IconData icon;

  const QType(this.label, this.subtitle, this.icon);
}

/// Test options, remembered for the session.
class TestSettings {
  final Set<QType> types;

  /// Number of questions; null = all cards.
  final int? count;

  const TestSettings({required this.types, this.count});

  static TestSettings last = const TestSettings(
    types: {QType.multipleChoice, QType.trueFalse, QType.written},
  );
}


// =====================================================================
// Test options screen
// =====================================================================
class TestOptionsScreen extends StatefulWidget {
  final TestSettings current;
  final int maxQuestions;

  const TestOptionsScreen({
    super.key,
    required this.current,
    required this.maxQuestions,
  });

  @override
  State<TestOptionsScreen> createState() => _TestOptionsScreenState();
}

class _TestOptionsScreenState extends State<TestOptionsScreen> {
  late final Set<QType> _types = {...widget.current.types};
  late int _count = (widget.current.count ?? _max).clamp(1, _max);

  /// Set size, capped at [kMaxTestQuestions].
  int get _max => widget.maxQuestions.clamp(1, kMaxTestQuestions);

  /// True when the cap leaves some cards out.
  bool get _capped => widget.maxQuestions > kMaxTestQuestions;

  /// Quick picks shown as chips (only the ones that fit this set).
  List<int> get _presets =>
      [5, 10, 20].where((n) => n < _max).toList()..add(_max);

  void _setCount(int n) {
    HapticFeedback.selectionClick();
    setState(() => _count = n.clamp(1, _max));
  }

  void _toggle(QType t, bool on) {
    HapticFeedback.selectionClick();
    setState(() => on ? _types.add(t) : _types.remove(t));
  }

  void _startTest() {
    Navigator.pop(
      context,
      TestSettings(
        types: _types,
        count: _count == _max && !_capped ? null : _count,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final subtext = subtextOf(theme);

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        leading: AppBarCircularButton(
          icon: Icons.close_rounded,
          iconSize: 20,
          tooltip: tr('Close'),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr('Test options'),
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Text(
                    tr('Set up your test'),
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr('Choose how many questions and which kinds.'),
                    style: TextStyle(color: subtext, fontSize: 15),
                  ),
                  const SizedBox(height: 28),

                  // ---- Number of questions ----
                  _SectionLabel(tr('Questions'), subtext),
                  _Panel(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr('Number of questions'),
                                      style: TextStyle(
                                        color: scheme.onSurface,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      _capped
                                          ? trf('max {0} per test', [_max])
                                          : trf('max {0}', [_max]),
                                      style: TextStyle(
                                        color: subtext,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.filledTonal(
  tooltip: tr('Fewer questions'),
                                onPressed: _count > 1
                                    ? () => _setCount(_count - 1)
                                    : null,
                                icon: const Icon(Icons.remove_rounded),
                              ),
                              SizedBox(
                                width: 48,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 150),
                                  transitionBuilder: (c, a) =>
                                      ScaleTransition(scale: a, child: c),
                                  child: Text(
                                    '$_count',
                                    key: ValueKey(_count),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: scheme.onSurface,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton.filledTonal(
  tooltip: tr('More questions'),
                                onPressed: _count < _max
                                    ? () => _setCount(_count + 1)
                                    : null,
                                icon: const Icon(Icons.add_rounded),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: borderOf(theme)),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              for (final n in _presets) ...[
                                if (n != _presets.first)
                                  const SizedBox(width: 8),
                                Expanded(
                                  child: _CountChip(
                                    label: n == _max && !_capped ? tr('All') : '$n',
                                    selected: _count == n,
                                    onTap: () => _setCount(n),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ---- Question types ----
                  _SectionLabel(tr('Question types'), subtext),
                  _Panel(
                    child: Column(
                      children: [
                        for (var i = 0; i < QType.values.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              indent: 66,
                              color: borderOf(theme),
                            ),
                          _TypeSwitch(
                            type: QType.values[i],
                            on: _types.contains(QType.values[i]),
                            onChanged: (v) => _toggle(QType.values[i], v),
                          ),
                        ],
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    child: _types.isEmpty
                        ? Padding(
                            padding: EdgeInsets.only(top: 10, left: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 18,
                                  color: _wrongRed,
                                ),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    tr('Turn on at least one question type'),
                                    style: TextStyle(
                                      color: _wrongRed,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),

            // ---- Start (pinned to the bottom) ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _types.isEmpty ? null : _startTest,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: AutoText(
                    trf('Start test · {0}', [questionsText(_count)]),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Pieces
// =====================================================================
class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Text(
      text,
      style: TextStyle(color: color, fontWeight: FontWeight.w800),
    ),
  );
}

/// Rounded card around a group of options.
class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: cardColorOf(theme),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderOf(theme)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Quick pick for the number of questions: 5 · 10 · 20 · All.
class _CountChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CountChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.12)
          : scheme.onSurface.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppTheme.accentText(context) : scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeSwitch extends StatelessWidget {
  final QType type;
  final bool on;
  final ValueChanged<bool> onChanged;

  const _TypeSwitch({
    required this.type,
    required this.on,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Merged: a screen reader says "Written, on" instead of a nameless switch.
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!on),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: on
                      ? scheme.primary.withValues(alpha: 0.12)
                      : scheme.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  type.icon,
                  size: 20,
                  color: on ? AppTheme.accentText(context) : subtextOf(theme),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(type.label),
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      tr(type.subtitle),
                      style: TextStyle(color: subtextOf(theme), fontSize: 13),
                    ),
                  ],
                ),
              ),
              Switch(value: on, onChanged: onChanged),
            ],
          ),
        ),
        ),
    );
  }
}
