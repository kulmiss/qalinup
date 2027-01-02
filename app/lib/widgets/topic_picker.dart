import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/topic.dart';
import '../services/topic_service.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';

/// Bottom sheet to choose up to [max] topics: pick popular ones, search,
/// or create a new one by typing it. Returns the selection, or null.
Future<List<Topic>?> showTopicPicker(
  BuildContext context, {
  required List<Topic> selected,
  required int max,
}) {
  return showModalBottomSheet<List<Topic>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _TopicPicker(selected: selected, max: max),
  );
}

class _TopicPicker extends StatefulWidget {
  final List<Topic> selected;
  final int max;

  const _TopicPicker({required this.selected, required this.max});

  @override
  State<_TopicPicker> createState() => _TopicPickerState();
}

class _TopicPickerState extends State<_TopicPicker> {
  late final List<Topic> _picked = [...widget.selected];
  final _search = TextEditingController();
  Timer? _debounce;

  List<Topic>? _results; // null = loading
  String _query = '';
  int _requestId = 0;

  bool get _full => _picked.length >= widget.max;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    setState(() => _query = q.trim());
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _load(_query));
  }

  Future<void> _load(String q) async {
    final id = ++_requestId;
    setState(() => _results = null);
    final list = q.isEmpty
        ? await TopicService.popular()
        : await TopicService.search(q);
    if (mounted && id == _requestId) setState(() => _results = list);
  }

  void _toggle(Topic t) {
    setState(() {
      if (_picked.contains(t)) {
        _picked.remove(t);
      } else if (!_full) {
        _picked.add(t);
      }
    });
  }

  /// Letters, numbers and spaces only; 2..maxLength characters.
  String? _validNewName(String q) {
    final clean = q.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.length < 2 || clean.length > TopicService.maxLength) return null;
    if (!RegExp(r'^(?:[\p{L}\p{N} ]\p{M}{0,3})+$', unicode: true).hasMatch(clean)) {
      return null;
    }
    return clean;
  }

  void _create() {
    final name = _validNewName(_query);
    if (name == null || _full) return;
    final draft = Topic.draft(name);
    setState(() {
      if (!_picked.contains(draft)) _picked.add(draft);
      _search.clear();
      _query = '';
    });
    _load('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    final results = _results;
    final newName = _validNewName(_query);
    // Offer "Create" when the typed topic isn't already in the results.
    final canCreate =
        newName != null &&
        results != null &&
        !results.any((t) => t.slug == Topic.slugify(newName)) &&
        !_picked.any((t) => t.slug == Topic.slugify(newName));

    return Padding(
      // Rise above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // All of it scrolls: with the keyboard open on a small
                // phone there is little room, and "Done" must stay.
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr('Topics'),
                                style: TextStyle(
                                  color: scheme.onSurface,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${_picked.length}/${widget.max}',
                              style: TextStyle(
                                color: _full ? AppTheme.accentText(context) : subtext,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr('Add topics so people interested in them find your post.'),
                          style: TextStyle(color: subtext),
                        ),
                        const SizedBox(height: 12),

                        // Selected
                        if (_picked.isNotEmpty) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final t in _picked)
                                TopicChip(
                                  topic: t,
                                  selected: true,
                                  removable: true,
                                  onTap: () => _toggle(t),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Search / create
                        TextField(
                          controller: _search,
                          onChanged: _onQueryChanged,
                          onSubmitted: (_) => canCreate ? _create() : null,
                          maxLength: TopicService.maxLength,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            hintText: _full
                                ? tr('Limit reached — remove one to add another')
                                : tr('Search or create a topic'),
                            prefixIcon: const Icon(Icons.tag_rounded),
                            counterText: '',
                            enabled: !_full,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Text(
                          _query.isEmpty ? tr('Popular topics') : tr('Results'),
                          style: TextStyle(
                            color: subtext,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (results == null)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (canCreate)
                                ActionChip(
                                  onPressed: _full ? null : _create,
                                  avatar: Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                    color: AppTheme.accentText(context),
                                  ),
                                  label: Text(
                                    trf('Create {0}', [Topic.draft(newName).hashtag]),
                                  ),
                                  labelStyle: TextStyle(
                                    color: AppTheme.accentText(context),
                                    fontWeight: FontWeight.w700,
                                  ),
                                  side: BorderSide(color: scheme.primary),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              for (final t in results)
                                if (!_picked.contains(t))
                                  TopicChip(
                                    topic: t,
                                    enabled: !_full,
                                    showCount: true,
                                    onTap: () => _toggle(t),
                                  ),
                              if (results.isEmpty && !canCreate)
                                Text(
                                  _query.isEmpty
                                      ? tr('No topics yet — type one to create it.')
                                      : trf('Use letters and numbers only (2–{0}).', [TopicService.maxLength]),
                                  style: TextStyle(color: subtext),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, _picked),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: AutoText(
                      tr('Done'),
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill for a topic. Used in the picker, on post cards and as feed filters.
/// [topic] null means "All".
class TopicChip extends StatelessWidget {
  final Topic? topic;
  final bool selected;
  final bool enabled;
  final bool compact;
  final bool removable;
  final bool showCount;
  final VoidCallback? onTap;

  const TopicChip({
    super.key,
    required this.topic,
    this.selected = false,
    this.enabled = true,
    this.compact = false,
    this.removable = false,
    this.showCount = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    final fg = selected
        ? (dark ? Colors.white : scheme.primary)
        : (enabled ? scheme.onSurface : subtext.withValues(alpha: 0.5));
    final bg = selected
        ? scheme.primary.withValues(alpha: dark ? 0.35 : 0.12)
        : (theme.cardTheme.color ?? scheme.surface);
    final border = selected
        ? scheme.primary
        : (theme.dividerTheme.color ?? scheme.outlineVariant);

    final t = topic;
    final count = showCount && t != null && t.usage > 0 ? ' · ${t.usage}' : '';

    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Material(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: border, width: 1.2)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 14,
              vertical: compact ? 7 : 8, // tall enough to tap
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    t == null ? tr('All') : '${t.hashtag}$count',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 12 : 13,
                    ),
                  ),
                ),
                if (removable) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.close_rounded, size: 16, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
