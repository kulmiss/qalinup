import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../dialogs/set_options_dialog.dart';

class CreateSetScreen extends StatefulWidget {
  const CreateSetScreen({super.key});

  @override
  State<CreateSetScreen> createState() => _CreateSetScreenState();
}

class _CreateSetScreenState extends State<CreateSetScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _showDescription = false;
  String _visibleTo = 'Everyone';
  String _editableBy = 'Just me';

  final List<FlashcardItem> _cards = [FlashcardItem(), FlashcardItem()];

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

  void _saveSet() {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text;


      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Study set "$title" created successfully!')),
      );
      Navigator.pop(context);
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
      builder: (context) => AlertDialog(
        title: const Text('Discard Set?'),
        content: const Text(
          'Are you sure you want to discard this set? All progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close confirm
              Navigator.pop(context); // leave screen
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    const brandColor = Color(0xFF1F1D8B);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Create Study Set',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode
            ? theme.appBarTheme.backgroundColor
            : brandColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSetOptionsDialog,
            tooltip: 'Set Options',
          ),
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _saveSet,
            tooltip: 'Save Set',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // ── Title + Description section ──────────────────────────────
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
                          labelText: 'Title (e.g., Chapter 1: Vocabulary)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value == null || value.isEmpty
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
                              icon: const Icon(Icons.close_rounded, size: 18),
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

            // ── Section header ───────────────────────────────────────────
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

            // ── Cards (efficient SliverList) ─────────────────────────────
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
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: cardItem.definitionController,
                                decoration: const InputDecoration(
                                  labelText: 'Definition',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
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
      floatingActionButton: FloatingActionButton(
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
  final TextEditingController termController = TextEditingController();
  final TextEditingController definitionController = TextEditingController();

  void dispose() {
    termController.dispose();
    definitionController.dispose();
  }
}
