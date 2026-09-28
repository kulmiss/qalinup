import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../Utils/app_logger.dart';
import '../dialogs/set_options_dialog.dart';
import '../models/study_set.dart';
import '../services/api_service.dart';

/// Returned via Navigator.pop when a set was deleted from the editor.
class SetDeleted {
  final int id;

  const SetDeleted(this.id);
}

/// Create a new study set, or edit an existing one when [set] is given.
/// Pops with the saved [StudySet], a [SetDeleted], or null if cancelled.
class CreateSetScreen extends StatefulWidget {
  final StudySet? set;

  const CreateSetScreen({super.key, this.set});

  @override
  State<CreateSetScreen> createState() => _CreateSetScreenState();
}

class _CreateSetScreenState extends State<CreateSetScreen> {
  static const _tag = 'CreateSetScreen';

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _showDescription = false;
  String _visibleTo = 'Everyone';
  String _editableBy = 'Just me';
  bool _loadingCards = false;

  final List<FlashcardItem> _cards = [];

  bool get _isEdit => widget.set != null;

  /// 'just_me' -> 'Just me' (the labels SetOptionsDialog uses).
  static String _toLabel(String apiValue) {
    final s = apiValue.replaceAll('_', ' ');
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  /// 'Just me' -> 'just_me'
  static String _toApi(String label) =>
      label.toLowerCase().replaceAll(' ', '_');

  @override
  void initState() {
    super.initState();

    final set = widget.set;
    if (set == null) {
      _cards.addAll([FlashcardItem(), FlashcardItem()]);
      AppLogger.i('Create set opened', _tag);
      return;
    }

    AppLogger.i('Edit set opened for set ${set.id}', _tag);
    _titleController.text = set.title;
    if ((set.description ?? '').isNotEmpty) {
      _descriptionController.text = set.description!;
      _showDescription = true;
    }
    _visibleTo = _toLabel(set.visibleTo);
    _editableBy = _toLabel(set.editableBy);

    if (set.flashcards.isNotEmpty) {
      _fillCards(set.flashcards);
    } else {
      // The list endpoint doesn't include cards — fetch them.
      _loadCards(set.id);
    }
  }

  void _fillCards(List<Flashcard> cards) {
    for (final c in _cards) {
      c.dispose();
    }
    _cards
      ..clear()
      ..addAll(
        cards.map(
          (c) =>
              FlashcardItem(id: c.id, term: c.term, definition: c.definition),
        ),
      );
    // Keep the 2-card minimum even if the server had fewer.
    while (_cards.length < 2) {
      _cards.add(FlashcardItem());
    }
  }

  Future<void> _loadCards(int id) async {
    setState(() => _loadingCards = true);
    AppLogger.i('Loading cards for set $id', _tag);
    try {
      final res = await ApiService().get(
        'study-sets/$id',
        requireAuth: true,
        forceRefresh: true, // editing must start from the latest version
      );
      final full = StudySet.fromJson(Map<String, dynamic>.from(res));
      AppLogger.i('Loaded ${full.flashcards.length} cards for set $id', _tag);
      if (!mounted) return;
      setState(() {
        _fillCards(full.flashcards);
        _loadingCards = false;
      });
    } catch (e) {
      AppLogger.e('Loading cards for set $id failed: $e', tag: _tag);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Couldn't load the cards: $e"),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    for (final card in _cards) {
      card.dispose();
    }
    super.dispose();
  }

  void _addCard() {
    setState(() {
      _cards.add(FlashcardItem());
    });

    // Smooth scroll to the new card after the frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _removeCard(int index) {
    if (_cards.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A set must have at least 2 flashcards.')),
      );
      return;
    }

    setState(() {
      _cards[index].dispose();
      _cards.removeAt(index);
    });
  }

  Future<void> _saveSet() async {
    if (_loadingCards) return;
    if (!_formKey.currentState!.validate()) return;

    // Prepare flashcards — existing cards keep their id so they're updated
    // in place; cards without one are created; removed ones get deleted.
    final List<Map<String, dynamic>> flashcards = _cards.map((card) {
      return {
        if (card.id != null) 'id': card.id,
        'term': card.termController.text.trim(),
        'definition': card.definitionController.text.trim(),
      };
    }).toList();

    if (flashcards.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A set must have at least 2 flashcards.')),
      );
      return;
    }

    final body = {
      'title': _titleController.text.trim(),
      'description':
          _showDescription && _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      'visible_to': _toApi(_visibleTo),
      'editable_by': _toApi(_editableBy),
      'flashcards': flashcards,
    };

    AppLogger.i(
      '${_isEdit ? "Updating set ${widget.set!.id}" : "Creating set"} '
      '(${flashcards.length} cards, visible_to: ${body['visible_to']})',
      _tag,
    );

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final res = _isEdit
          ? await ApiService().put(
              'study-sets/${widget.set!.id}',
              body,
              requireAuth: true,
            )
          : await ApiService().post('study-sets', body, requireAuth: true);

      final saved = StudySet.fromJson(Map<String, dynamic>.from(res));
      AppLogger.i('Set ${saved.id} ${_isEdit ? "updated" : "created"}', _tag);

      if (!mounted) return;
      Navigator.pop(context); // close loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Study set "${saved.title}" updated'
                : 'Study set "${saved.title}" created successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, saved); // go back with the saved set
    } on ApiException catch (e) {
      AppLogger.e('Save set failed: ${e.message}', tag: _tag);
      if (!mounted) return;
      Navigator.pop(context); // close loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      AppLogger.e('Save set failed: $e', tag: _tag);
      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _openSetOptionsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return SetOptionsDialog(
          initialVisibleTo: _visibleTo,
          initialEditableBy: _editableBy,
          onOptionsChanged: (newVisibleTo, newEditableBy) {
            AppLogger.i(
              'Options changed: visible "$newVisibleTo", editable "$newEditableBy"',
              _tag,
            );
            setState(() {
              _visibleTo = newVisibleTo;
              _editableBy = newEditableBy;
            });
          },
          onDelete: _confirmDeleteSet,
        );
      },
    );
  }

  void _confirmDeleteSet() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_isEdit ? 'Delete Set?' : 'Discard Set?'),
        content: Text(
          _isEdit
              ? 'This set and all its flashcards will be deleted. This can\'t be undone.'
              : 'Are you sure you want to discard this set? All progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // close confirm
              if (_isEdit) {
                _deleteSet();
              } else {
                AppLogger.i('New set discarded', _tag);
                Navigator.pop(context); // leave screen
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSet() async {
    final id = widget.set!.id;
    AppLogger.i('Deleting set $id from editor', _tag);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await ApiService().delete('study-sets/$id', requireAuth: true);
      AppLogger.i('Set $id deleted', _tag);
      if (!mounted) return;
      Navigator.pop(context); // close loading
      Navigator.pop(context, SetDeleted(id)); // leave editor
    } catch (e) {
      AppLogger.e('Delete set $id failed: $e', tag: _tag);
      if (!mounted) return;
      Navigator.pop(context); // close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Couldn't delete: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    const brandColor = Color(0xFF1F1D8B);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Study Set' : 'Create Study Set',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode
            ? theme.appBarTheme.backgroundColor
            : brandColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _loadingCards ? null : _openSetOptionsDialog,
            tooltip: 'Set Options',
          ),
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _loadingCards ? null : _saveSet,
            tooltip: 'Save Set',
          ),
        ],
      ),
      body: _loadingCards
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // ── Title + Description section ────────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDarkMode ? 0.2 : 0.04,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText:
                                    'Title (e.g., Chapter 1: Vocabulary)',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Please enter a title'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            if (!_showDescription)
                              TextButton.icon(
                                onPressed: () =>
                                    setState(() => _showDescription = true),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add description'),
                                style: TextButton.styleFrom(
                                  foregroundColor: isDarkMode
                                      ? Colors.white70
                                      : brandColor,
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.centerLeft,
                                ),
                              ),
                            if (_showDescription) ...[
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: _descriptionController,
                                decoration: InputDecoration(
                                  labelText: 'Description (optional)',
                                  border: const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                    tooltip: 'Remove description',
                                    onPressed: () {
                                      setState(() {
                                        _descriptionController.clear();
                                        _showDescription = false;
                                      });
                                    },
                                  ),
                                ),
                                maxLines: 2,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Section header ─────────────────────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Flashcards',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : brandColor,
                        ),
                      ),
                    ),
                  ),

                  // ── Cards (efficient SliverList) ───────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final cardItem = _cards[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Slidable(
                            key: ValueKey(cardItem), // stable key
                            endActionPane: ActionPane(
                              motion: const DrawerMotion(),
                              extentRatio: 0.25,
                              children: [
                                SlidableAction(
                                  onPressed: (_) => _removeCard(index),
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete_rounded,
                                  label: 'Delete',
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ],
                            ),
                            child: Card(
                              margin: EdgeInsets.zero,
                              color: theme.cardColor,
                              elevation: isDarkMode ? 1 : 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Card ${index + 1}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: theme.hintColor,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () => _removeCard(index),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: cardItem.termController,
                                      decoration: const InputDecoration(
                                        labelText: 'Term',
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) => v == null || v.isEmpty
                                          ? 'Required'
                                          : null,
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: cardItem.definitionController,
                                      decoration: const InputDecoration(
                                        labelText: 'Definition',
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) => v == null || v.isEmpty
                                          ? 'Required'
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }, childCount: _cards.length),
                    ),
                  ),

                  // Extra space so the FAB doesn't cover the last card
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
      floatingActionButton: _loadingCards
          ? null
          : FloatingActionButton(
              onPressed: _addCard,
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              elevation: 4,
              tooltip: 'Add Card',
              child: const Icon(Icons.add_rounded, size: 28),
            ),
    );
  }
}

class FlashcardItem {
  /// Server id for existing cards; null for new ones.
  final int? id;
  final TextEditingController termController;
  final TextEditingController definitionController;

  FlashcardItem({this.id, String term = '', String definition = ''})
    : termController = TextEditingController(text: term),
      definitionController = TextEditingController(text: definition);

  void dispose() {
    termController.dispose();
    definitionController.dispose();
  }
}
