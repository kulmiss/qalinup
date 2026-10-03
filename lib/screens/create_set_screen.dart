import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:image_picker/image_picker.dart';

import '../Utils/app_logger.dart';
import '../dialogs/set_options_dialog.dart';
import '../models/study_set.dart';
import '../models/topic.dart';
import '../services/api_service.dart';
import '../services/topic_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/topic_picker.dart';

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
  final _picker = ImagePicker();

  bool _showDescription = false;
  String _visibleTo = 'Everyone';
  String _editableBy = 'Just me';
  bool _loadingCards = false;

  /// Topic tags (#Biology, #ExamTips, …).
  List<Topic> _topics = [];

  final List<FlashcardItem> _cards = [];

  bool get _isEdit => widget.set != null;

  bool get _uploading => _cards.any((c) => c.uploading);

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
    TopicService.popular(); // warm the list so the picker opens instantly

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
    _topics = [...set.topics];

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
          (c) => FlashcardItem(
            id: c.id,
            term: c.term,
            definition: c.definition,
            imagePath: c.imagePath,
            imageUrl: c.imageUrl,
          ),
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
        // Latest topics too, in case the list copy was stale.
        _topics = [...full.topics];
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

  // ---------------------------------------------------------- card image

  /// Camera or gallery, then upload right away so saving stays fast.
  Future<void> _pickImage(FlashcardItem card) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            if (card.hasImage)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  'Remove image',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _removeImage(card);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    final XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
    } catch (e) {
      AppLogger.w('Image pick failed: $e', _tag);
      return;
    }
    if (picked == null || !mounted) return;

    final file = File(picked.path);
    setState(() {
      card.localImage = file; // preview while it uploads
      card.uploading = true;
    });
    AppLogger.i('Uploading card image', _tag);

    try {
      final res = await ApiService().postMultipart(
        'flashcards/images',
        files: {'image': file},
        requireAuth: true,
      );
      final data = Map<String, dynamic>.from(res);
      AppLogger.i('Card image uploaded: ${data['path']}', _tag);
      if (!mounted) return;
      setState(() {
        card.imagePath = '${data['path']}';
        card.imageUrl = '${data['url']}';
        card.uploading = false;
      });
    } catch (e) {
      AppLogger.e('Card image upload failed: $e', tag: _tag);
      if (!mounted) return;
      setState(() {
        card.localImage = null;
        card.uploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException ? e.message : "Couldn't upload the image",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage(FlashcardItem card) {
    AppLogger.i('Card image removed', _tag);
    setState(() {
      card.imagePath = null;
      card.imageUrl = null;
      card.localImage = null;
    });
  }

  // ----------------------------------------------------------------- save

  Future<void> _pickTopics() async {
    final picked = await showTopicPicker(
      context,
      selected: _topics,
      max: TopicService.maxPerPost,
    );
    if (picked != null && mounted) {
      AppLogger.i('Topics set: ${picked.map((x) => x.slug).join(",")}', _tag);
      setState(() => _topics = picked);
    }
  }

  Future<void> _saveSet() async {
    if (_loadingCards) return;
    if (_uploading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wait for the images to finish uploading'),
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    // Prepare flashcards — existing cards keep their id so they're updated
    // in place; cards without one are created; removed ones get deleted.
    final List<Map<String, dynamic>> flashcards = _cards.map((card) {
      return {
        if (card.id != null) 'id': card.id,
        'term': card.termController.text.trim(),
        'definition': card.definitionController.text.trim(),
        // null removes the card's image.
        'image_path': card.imagePath,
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
      // Names, not ids: the server creates topics that don't exist yet.
      // Always sent, so removing every topic also works on edit.
      'topics_sent': true,
      'topics': [for (final t in _topics) t.name],
    };

    AppLogger.i(
      '${_isEdit ? "Updating set ${widget.set!.id}" : "Creating set"} '
      '(${flashcards.length} cards, '
      '${_cards.where((c) => c.imagePath != null).length} images, '
      'visible_to: ${body['visible_to']}, '
      'topics: ${_topics.map((x) => x.slug).join(",")})',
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
    final scheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;
    final bg = theme.scaffoldBackgroundColor;
    // Accent for headings/links; follows the theme now that the bar isn't blue.
    final accent = isDarkMode ? Colors.white70 : scheme.primary;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(_isEdit ? 'Edit Study Set' : 'Create Study Set'),
        trailing: [
          AppBarCircularButton(
            icon: Icons.settings_outlined,
            iconSize: 20,
            tooltip: 'Set Options',
            onPressed: _loadingCards ? null : _openSetOptionsDialog,
          ),
          AppBarCircularButton(
            icon: Icons.check_rounded,
            iconSize: 22,
            tooltip: 'Save Set',
            // Save stands out in the brand colour.
            color: scheme.primary,
            dim: 0.12,
            onPressed: _loadingCards ? null : _saveSet,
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
                  // ── Title + Description + Topics ───────────────────────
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
                                  foregroundColor: accent,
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

                            // ---- Topics ----
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (final t in _topics)
                                  TopicChip(
                                    topic: t,
                                    selected: true,
                                    compact: true,
                                    onTap: _pickTopics,
                                  ),
                                ActionChip(
                                  onPressed: _pickTopics,
                                  avatar: Icon(
                                    Icons.tag_rounded,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  label: Text(
                                    _topics.isEmpty ? 'Add topics' : 'Edit',
                                  ),
                                  labelStyle: TextStyle(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                  backgroundColor: scheme.primary.withValues(
                                    alpha: 0.10,
                                  ),
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                              ],
                            ),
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
                          color: accent,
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
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: Icon(
                                                cardItem.hasImage
                                                    ? Icons.image_rounded
                                                    : Icons
                                                          .add_photo_alternate_outlined,
                                                color: scheme.primary,
                                              ),
                                              tooltip: cardItem.hasImage
                                                  ? 'Change image'
                                                  : 'Add image',
                                              onPressed: cardItem.uploading
                                                  ? null
                                                  : () => _pickImage(cardItem),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.redAccent,
                                              ),
                                              onPressed: () =>
                                                  _removeCard(index),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ],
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
                                    if (cardItem.hasImage) ...[
                                      const SizedBox(height: 12),
                                      _CardImagePreview(
                                        item: cardItem,
                                        onChange: () => _pickImage(cardItem),
                                        onRemove: () => _removeImage(cardItem),
                                      ),
                                    ],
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
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              elevation: 4,
              tooltip: 'Add Card',
              child: const Icon(Icons.add_rounded, size: 28),
            ),
    );
  }
}

/// The card's image under the definition: tap to change, ✕ to remove,
/// spinner while uploading.
class _CardImagePreview extends StatelessWidget {
  final FlashcardItem item;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  const _CardImagePreview({
    required this.item,
    required this.onChange,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soft = scheme.onSurface.withValues(alpha: 0.05);

    final Widget image = item.localImage != null
        ? Image.file(item.localImage!, fit: BoxFit.cover)
        : CachedNetworkImage(
            imageUrl: item.imageUrl!,
            fit: BoxFit.cover,
            placeholder: (_, __) => ColoredBox(color: soft),
            errorWidget: (_, __, ___) => ColoredBox(
              color: soft,
              child: const Icon(Icons.broken_image_outlined),
            ),
          );

    return GestureDetector(
      onTap: item.uploading ? null : onChange,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 160,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              if (item.uploading)
                const ColoredBox(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
              if (!item.uploading)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onRemove,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class FlashcardItem {
  /// Server id for existing cards; null for new ones.
  final int? id;
  final TextEditingController termController;
  final TextEditingController definitionController;

  /// Uploaded image (from POST flashcards/images); null = no image.
  String? imagePath;
  String? imageUrl;

  /// Picked file, shown while it uploads.
  File? localImage;
  bool uploading = false;

  FlashcardItem({
    this.id,
    String term = '',
    String definition = '',
    this.imagePath,
    this.imageUrl,
  }) : termController = TextEditingController(text: term),
       definitionController = TextEditingController(text: definition);

  bool get hasImage =>
      localImage != null || (imageUrl != null && imageUrl!.isNotEmpty);

  void dispose() {
    termController.dispose();
    definitionController.dispose();
  }
}
