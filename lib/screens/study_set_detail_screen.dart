import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/study_set.dart';
import '../services/api_service.dart';

class StudySetDetailScreen extends StatefulWidget {
  /// The set from the list — shown instantly while the cards load.
  final StudySet set;

  const StudySetDetailScreen({super.key, required this.set});

  @override
  State<StudySetDetailScreen> createState() => _StudySetDetailScreenState();
}

class _StudySetDetailScreenState extends State<StudySetDetailScreen> {
  static const _tag = 'StudySetDetail';
  List<Flashcard> _cards = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    AppLogger.i('Loading cards for set ${widget.set.id}', _tag);
    try {
      final res = await ApiService().get(
        'study-sets/${widget.set.id}',
        requireAuth: true,
      );
      // ApiService auto-unwraps `data`, so this is the set object itself.
      final raw = (res as Map<String, dynamic>)['flashcards'] as List? ?? [];
      final cards = raw
          .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
          .toList();
      AppLogger.i(
        'Loaded ${cards.length} cards for set ${widget.set.id}',
        _tag,
      );
      if (mounted) setState(() => _cards = cards);
    } catch (e) {
      AppLogger.e('Cards load failed for set ${widget.set.id}: $e', tag: _tag);
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? const Color(0xFF0A092D) : const Color(0xFFF6F7FB);
    final card = dark ? const Color(0xFF2E3856) : Colors.white;
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);
    const accent = Color(0xFF4255FF);

    final set = widget.set;
    final terms =
        '${set.flashcardsCount} ${set.flashcardsCount == 1 ? 'term' : 'terms'}';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: RefreshIndicator(
        color: accent,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              set.title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Flashcard set · $terms · by ${set.authorName ?? 'You'}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: subtext,
              ),
            ),
            if ((set.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(set.description!, style: TextStyle(color: subtext)),
            ],
            const SizedBox(height: 24),
            Text(
              'Terms in this set',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: text,
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator(color: accent)),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  children: [
                    Text(
                      "Couldn't load the cards",
                      style: TextStyle(color: text),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: accent),
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else if (_cards.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(
                  child: Text(
                    'No cards in this set',
                    style: TextStyle(color: subtext),
                  ),
                ),
              )
            else
              for (final c in _cards)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.term,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: text,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Divider(color: subtext.withValues(alpha: 0.25)),
                      const SizedBox(height: 10),
                      Text(
                        c.definition,
                        style: TextStyle(fontSize: 15, color: text),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
