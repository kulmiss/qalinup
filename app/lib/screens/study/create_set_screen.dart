import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/picked_photo.dart';
import '../../dialogs/set_options_dialog.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../models/topic.dart';
import '../../providers/user_provider.dart';
import '../../services/ai_cards_service.dart';
import '../../services/api_service.dart';
import '../../services/topic_service.dart';
import '../../widgets/ai_cards_button.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/topic_picker.dart';
import '../../Utils/app_theme.dart';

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

  /// Local draft (one per set, plus one for a new set), so nothing is
  /// lost if the app closes.
  String get _draftKey =>
      _isEdit ? 'draft_set_${widget.set!.id}' : 'draft_new_set';

  /// Edit mode: the set as loaded, so an unchanged form saves no draft.
  String? _baseline;

  /// Edit mode: the cards of the set as loaded. The server gets told which
  /// ones were there and which were not touched, so this save doesn't undo
  /// what somebody else changed in the meantime.
  Map<int, Flashcard> _loaded = {};

  bool _isUnchanged(FlashcardItem c) {
    final was = _loaded[c.id];
    return was != null &&
        was.term == c.termController.text &&
        was.definition == c.definitionController.text &&
        was.imagePath == c.imagePath;
  }

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final _picker = ImagePicker();

  bool _showDescription = false;
  // Server values: everyone | people_with_link | just_me, just_me | everyone.
  String _visibleTo = 'everyone';
  String _editableBy = 'just_me';

  /// false when editing someone else's set they opened up for editing:
  /// options and delete stay with the owner.
  bool _isOwner = true;
  bool _loadingCards = false;

  /// Topic tags (#Biology, #ExamTips, …).
  List<Topic> _topics = [];

  final List<FlashcardItem> _cards = [];

  Timer? _draftTimer;

  /// True once the set is saved or discarded: stop autosaving.
  bool _draftDone = false;

  bool get _isEdit => widget.set != null;

  bool get _uploading => _cards.any((c) => c.uploading);

  /// New card whose typing triggers an autosave.
  FlashcardItem _newCard({
    int? id,
    String term = '',
    String definition = '',
    String? imagePath,
    String? imageUrl,
  }) {
    final item = FlashcardItem(
      id: id,
      term: term,
      definition: definition,
      imagePath: imagePath,
      imageUrl: imageUrl,
    );
    item.termController.addListener(_scheduleDraftSave);
    item.definitionController.addListener(_scheduleDraftSave);
    item.termController.addListener(_onTextChanged);
    item.definitionController.addListener(_onTextChanged);
    return item;
  }

  /// Nothing typed, no topics, no images: the Clear button is hidden.
  bool get _isBlank =>
      _titleController.text.trim().isEmpty &&
      _descriptionController.text.trim().isEmpty &&
      _topics.isEmpty &&
      _cards.every(
        (c) =>
            c.termController.text.trim().isEmpty &&
            c.definitionController.text.trim().isEmpty &&
            c.imagePath == null &&
            !c.hasImage,
      );

  /// What the app bar last showed, so typing only rebuilds when it flips.
  bool _shownBlank = true;

  void _onTextChanged() {
    if (mounted && _isBlank != _shownBlank) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    TopicService.popular(); // warm the list so the picker opens instantly
    AiCardsService.refreshUsage(); // shows the AI button when it's on

    final set = widget.set;
    if (set == null) {
      _cards.addAll([_newCard(), _newCard()]);
      AppLogger.i('Create set opened', _tag);
    } else {
      AppLogger.i('Edit set opened for set ${set.id}', _tag);
      _applySet(set);
    }

    // Listen after the initial text is in, so loading isn't a "change".
    _titleController.addListener(_scheduleDraftSave);
    _descriptionController.addListener(_scheduleDraftSave);
    _titleController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);

    if (set != null) {
      // Always the server's latest version: [set] can come without its
      // cards, or be older than the last edit.
      _loadCards(set.id);
    } else {
      _restoreDraft();
    }
  }

  /// Put a saved set into the form (edit mode).
  void _applySet(StudySet set) {
    _titleController.text = set.title;
    _descriptionController.text = set.description ?? '';
    _showDescription = (set.description ?? '').isNotEmpty;
    _visibleTo = SetOptionsDialog.normalizeVisible(set.visibleTo);
    _editableBy = SetOptionsDialog.normalizeEditable(set.editableBy);
    _topics = [...set.topics];
    if (set.flashcards.isNotEmpty) _fillCards(set.flashcards);
  }

  void _fillCards(List<Flashcard> cards) {
    _loaded = {for (final c in cards) c.id: c};
    for (final c in _cards) {
      c.dispose();
    }
    _cards
      ..clear()
      ..addAll(
        cards.map(
          (c) => _newCard(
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
      _cards.add(_newCard());
    }
  }

  Future<void> _loadCards(int id, {bool restoreDraft = true}) async {
    setState(() => _loadingCards = true);
    AppLogger.i('Loading cards for set $id', _tag);
    try {
      final res = await ApiService().get(
        'study-sets/$id',
        requireAuth: true,
        forceRefresh: true, // editing must start from the latest version
      );
      final full = StudySet.fromJson(Map<String, dynamic>.from(res));
      // Older servers don't send is_mine: then it's yours (the old rule).
      _isOwner = (res as Map)['is_mine'] != false;
      AppLogger.i('Loaded ${full.flashcards.length} cards for set $id', _tag);
      if (!mounted) return;
      setState(() {
        // Latest version of everything, in case the list copy was stale.
        _applySet(full);
        _loadingCards = false;
      });
      _baseline = _draftJson();
      if (restoreDraft) _restoreDraft();
    } catch (e) {
      AppLogger.e('Loading cards for set $id failed: $e', tag: _tag);
      if (!mounted) return;
      AppToast.error(context, tr("Couldn't load the cards"), description: AppErrors.friendly(e));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    // Last save on leaving (read now, before the controllers are disposed).
    if (!_draftDone && !_loadingCards) _writeDraft(_draftJson());

    _titleController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    for (final card in _cards) {
      card.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------- draft

  /// Save shortly after the last change.
  void _scheduleDraftSave() {
    if (_draftDone || _loadingCards) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted && !_draftDone) _writeDraft(_draftJson());
    });
  }

  /// The form as JSON, or null when there's nothing to keep
  /// (new set still empty, or edited set unchanged).
  String? _draftJson() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final cards = [
      for (final c in _cards)
        {
          'id': c.id,
          if (_isUnchanged(c)) 'unchanged': true,
          'term': c.termController.text,
          'definition': c.definitionController.text,
          'image_path': c.imagePath,
          'image_url': c.imageUrl,
        },
    ];
    final hasCards = cards.any(
      (c) =>
          '${c['term']}'.trim().isNotEmpty ||
          '${c['definition']}'.trim().isNotEmpty ||
          c['image_path'] != null,
    );
    if (!_isEdit &&
        title.isEmpty &&
        description.isEmpty &&
        _topics.isEmpty &&
        !hasCards) {
      return null;
    }

    final json = jsonEncode({
      'title': title,
      'description': description,
      'visible_to': _visibleTo,
      'editable_by': _editableBy,
      'topics': [
        for (final t in _topics) {'id': t.id, 'name': t.name, 'slug': t.slug},
      ],
      'cards': cards,
      if (_isEdit) 'loaded': [..._loaded.keys],
    });
    return _isEdit && json == _baseline ? null : json;
  }

  /// null clears the draft.
  Future<void> _writeDraft(String? json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (json == null) {
        await prefs.remove(_draftKey);
      } else {
        await prefs.setString(_draftKey, json);
      }
    } catch (e) {
      AppLogger.w('Draft save failed: $e', _tag);
    }
  }

  Future<void> _clearDraft() {
    _draftDone = true;
    _draftTimer?.cancel();
    return _writeDraft(null);
  }

  /// Bring back unsaved changes from last time.
  Future<void> _restoreDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_draftKey);
      if (raw == null || !mounted) return;

      final d = Map<String, dynamic>.from(jsonDecode(raw));
      final cards = [
        for (final c in _withNewsFromServer(d))
          _newCard(
            id: c['id'] as int?,
            term: '${c['term'] ?? ''}',
            definition: '${c['definition'] ?? ''}',
            imagePath: c['image_path'] as String?,
            imageUrl: c['image_url'] as String?,
          ),
      ];
      while (cards.length < 2) {
        cards.add(_newCard());
      }

      setState(() {
        _titleController.text = '${d['title'] ?? ''}';
        _descriptionController.text = '${d['description'] ?? ''}';
        _showDescription = _descriptionController.text.isNotEmpty;
        // Old drafts stored labels ("Everyone"): normalize handles both.
        _visibleTo = SetOptionsDialog.normalizeVisible('${d['visible_to'] ?? _visibleTo}');
        _editableBy = SetOptionsDialog.normalizeEditable('${d['editable_by'] ?? _editableBy}');
        _topics = [
          for (final t in (d['topics'] as List? ?? []))
            Topic.fromJson(Map<String, dynamic>.from(t)),
        ];
        for (final c in _cards) {
          c.dispose();
        }
        _cards
          ..clear()
          ..addAll(cards);
      });
      AppLogger.i('Draft restored (${cards.length} cards)', _tag);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // Goes away by itself. With a button, Flutter keeps it for good.
          persist: false,
          content: Text(
            _isEdit ? tr('Unsaved changes restored') : tr('Unsaved set restored'),
          ),
          action: SnackBarAction(label: tr('Discard'), onPressed: _discardDraft),
        ),
      );
    } catch (e) {
      AppLogger.w('Draft restore failed: $e', _tag);
    }
  }

  /// The cards of a draft, with what changed on the server since it was
  /// written: the draft can be days old, and others can edit the set too.
  List<Map<String, dynamic>> _withNewsFromServer(Map<String, dynamic> draft) {
    final cards = [
      for (final c in (draft['cards'] as List? ?? []))
        Map<String, dynamic>.from(c as Map),
    ];
    final known = draft['loaded'];
    if (!_isEdit || known is! List) return cards; // draft of an older app

    Map<String, dynamic> json(Flashcard c) => {
      'id': c.id,
      'term': c.term,
      'definition': c.definition,
      'image_path': c.imagePath,
      'image_url': c.imageUrl,
    };
    final added = {
      for (final c in _loaded.values)
        if (!known.contains(c.id)) c.id: c,
    };

    final result = <Map<String, dynamic>>[];
    for (final c in cards) {
      if (c['unchanged'] == true) {
        // Not touched here: the newest text, or gone if it was removed.
        final now = _loaded[c['id']];
        if (now != null) result.add(json(now));
        continue;
      }
      if (c['id'] == null) {
        // Saved before, but the answer got lost: this is that card.
        final same = added.values
            .where((a) => a.term == '${c['term']}'.trim() && a.definition == '${c['definition']}'.trim())
            .firstOrNull;
        if (same != null) {
          added.remove(same.id);
          c['id'] = same.id;
        }
      }
      result.add(c);
    }
    return [...result, for (final c in added.values) json(c)];
  }

  /// Drop the draft: empty form (new) or the saved version (edit).
  void _discardDraft() {
    AppLogger.i('Draft discarded', _tag);
    _writeDraft(null);
    if (!mounted) return; // tapped just after leaving the screen

    final set = widget.set;
    if (set != null) {
      _loadCards(set.id, restoreDraft: false);
      return;
    }

    setState(() {
      _visibleTo = 'everyone';
      _editableBy = 'just_me';
      _emptyForm();
    });
  }

  /// Blank title, description, topics and 2 empty cards (call in setState).
  void _emptyForm() {
    _titleController.clear();
    _descriptionController.clear();
    _showDescription = false;
    _topics = [];
    for (final c in _cards) {
      c.dispose();
    }
    _cards
      ..clear()
      ..addAll([_newCard(), _newCard()]);
  }

  /// App bar "Clear": confirm, then empty the form.
  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Clear everything?')),
        content: Text(
          tr('The title, description, topics and all cards will be cleared.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: Text(tr('Clear')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    AppLogger.i('Form cleared', _tag);
    setState(_emptyForm);
    _scheduleDraftSave();
  }

  // ---------------------------------------------------------- cards

  void _addCard() {
    setState(() {
      _cards.add(_newCard());
    });
    _scheduleDraftSave();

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

  void _removeCard(FlashcardItem card) {
    if (!_cards.contains(card)) return; // tapped twice
    if (_cards.length <= 2) {
      AppToast.warning(context, tr('A set needs at least 2 flashcards'));
      return;
    }

    setState(() => _cards.remove(card));
    // After the frame: its text fields still use the controllers now.
    WidgetsBinding.instance.addPostFrameCallback((_) => card.dispose());
    _scheduleDraftSave();
  }

  // ---------------------------------------------------------- AI cards

  /// Suggested cards the user checked: they fill the empty cards first,
  /// the rest go at the end. Saving works as always.
  void _addAiCards(List<AiCard> cards) {
    AppLogger.i('${cards.length} AI cards added to the form', _tag);
    setState(() {
      final blank = _cards.where(
        (c) =>
            c.id == null &&
            !c.uploading &&
            !c.hasImage &&
            c.imagePath == null &&
            c.termController.text.trim().isEmpty &&
            c.definitionController.text.trim().isEmpty,
      ).toList();
      for (final c in blank) {
        _cards.remove(c);
      }
      for (final c in cards) {
        _cards.add(_newCard(term: c.term, definition: c.definition));
      }
      while (_cards.length < 2) {
        _cards.add(_newCard());
      }
      // Their text fields may still be on screen until the next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final c in blank) {
          c.dispose();
        }
      });
    });
    _scheduleDraftSave();
    AppToast.success(
      context,
      cards.length == 1
          ? tr('1 card added')
          : trf('{0} cards added', [cards.length]),
      description: tr('Save the set when you are ready.'),
    );
  }

  // ---------------------------------------------------------- card image

  /// Card images are an Ilays Plus feature: free users go straight to
  /// the Premium screen (they can still remove an image already there).
  Future<void> _imagesLocked() async {
    AppLogger.i('Card image tapped (free user) -> Premium', _tag);
    await AppRoutes.openPremium(context);
    if (mounted) setState(() {}); // just upgraded: images work right away
  }

  /// Camera or gallery, then upload right away so saving stays fast.
  Future<void> _pickImage(FlashcardItem card) async {
    if (!context.read<UserProvider>().isPremium) {
      await _imagesLocked();
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(tr('Choose from gallery')),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(tr('Take a photo')),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            if (card.hasImage)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
                title: Text(
                  tr('Remove image'),
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _removeImage(card);
                },
              ),
            const SizedBox(height: 8),
          ],
        )),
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
      if (!mounted) return;
      AppToast.error(
        context,
        source == ImageSource.camera ? tr("Couldn't open the camera") : tr("Couldn't open the gallery"),
        description: AppErrors.friendly(e),
      );
      return;
    }
    if (picked == null || !mounted) return;

    final file = await PickedPhoto.keep(picked);
    if (!mounted) return;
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
      _scheduleDraftSave();
    } catch (e) {
      AppLogger.e('Card image upload failed: $e', tag: _tag);
      if (!mounted) return;
      setState(() {
        card.localImage = null;
        card.uploading = false;
      });
      AppToast.error(context, tr("Couldn't upload the image"), description: AppErrors.friendly(e));
    }
  }

  void _removeImage(FlashcardItem card) {
    AppLogger.i('Card image removed', _tag);
    setState(() {
      card.imagePath = null;
      card.imageUrl = null;
      card.localImage = null;
    });
    _scheduleDraftSave();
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
      _scheduleDraftSave();
    }
  }

  /// Everything filled in? If not, scrolls to the first empty field and
  /// shows what is missing. The form alone can't do this: only the cards near
  /// the screen exist, so it doesn't know about the others.
  Future<bool> _checkForm() async {
    final valid = _formKey.currentState!.validate();
    if (_titleController.text.trim().isEmpty) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      final card = _cards.indexWhere((c) => c.isIncomplete);
      if (card < 0) return valid;
      await _showCard(card);
    }
    if (mounted) _formKey.currentState?.validate();
    return false;
  }

  /// Scrolls until card [index] is on the screen.
  Future<void> _showCard(int index) async {
    final key = _cards[index].key;
    // Cards differ in height, so there is no way to know where it is: go a
    // screen at a time until it exists.
    while (mounted && key.currentContext == null) {
      final position = _scrollController.position;
      final built = _cards.indexWhere((c) => c.key.currentContext != null);
      final step = position.viewportDimension * (built < 0 || built < index ? 1 : -1);
      final to = (position.pixels + step).clamp(0.0, position.maxScrollExtent);
      if (to == position.pixels) return;
      position.jumpTo(to);
      await WidgetsBinding.instance.endOfFrame;
    }
    final card = key.currentContext;
    if (card == null || !card.mounted) return;
    await Scrollable.ensureVisible(
      card,
      alignment: 0.1,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  /// The last save got no answer (slow internet): it may be on the server.
  bool _maybeSaved = false;

  Future<void> _saveSet() async {
    if (_loadingCards) return;
    if (_uploading) {
      AppToast.warning(context, tr('Images are still uploading'), description: tr('Wait a moment, then save again.'));
      return;
    }
    if (!await _checkForm() || !mounted) return;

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
      AppToast.warning(context, tr('A set needs at least 2 flashcards'));
      return;
    }

    final body = {
      'title': _titleController.text.trim(),
      'description':
          _showDescription && _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      'visible_to': _visibleTo,
      'editable_by': _editableBy,
      'flashcards': flashcards,
      if (_isEdit) ...{
        'loaded_card_ids': [..._loaded.keys],
        'unchanged_card_ids': [
          for (final c in _cards)
            if (_isUnchanged(c)) c.id,
        ],
      },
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

    _showWaiting();

    try {
      final res = _isEdit
          ? await ApiService().put(
              'study-sets/${widget.set!.id}',
              body,
              requireAuth: true,
            )
          : await _createSet(body);

      final saved = StudySet.fromJson(Map<String, dynamic>.from(res));
      AppLogger.i('Set ${saved.id} ${_isEdit ? "updated" : "created"}', _tag);

      // Saved on the server: the local draft is no longer needed.
      await _clearDraft();

      if (!mounted) return;
      Navigator.pop(context); // close loading

      AppToast.success(context, _isEdit ? tr('Set updated') : tr('Set created'), description: saved.title);

      Navigator.pop(context, saved); // go back with the saved set
    } on ApiException catch (e) {
      _maybeSaved = e.statusCode == null;
      AppLogger.e('Save set failed: ${e.message}', tag: _tag);
      if (!mounted) return;
      Navigator.pop(context); // close loading

      AppToast.error(context, tr("Couldn't save the set"), description: AppErrors.friendly(e));
    } catch (e) {
      AppLogger.e('Save set failed: $e', tag: _tag);
      if (!mounted) return;
      Navigator.pop(context);

      AppToast.error(context, tr("Couldn't save the set"), description: AppErrors.friendly(e));
    }
  }

  Future<dynamic> _createSet(Map<String, dynamic> body) async {
    try {
      return await ApiService().post('study-sets', body, requireAuth: true);
    } on ApiException catch (e) {
      // "You already have this set", after a save without an answer: that one
      // did arrive, and this is it.
      final data = e.body?['data'];
      final id = data is Map ? data['existing_id'] : null;
      if (!_maybeSaved || e.body?['duplicate'] != true || id == null) rethrow;
      return ApiService().get('study-sets/$id', requireAuth: true, forceRefresh: true);
    }
  }

  /// Spinner over the form while saving or deleting. The back button must
  /// not close it: the pop that closes it would close this screen instead.
  void _showWaiting() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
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
            _scheduleDraftSave();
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
        title: Text(_isEdit ? tr('Delete Set?') : tr('Discard Set?')),
        content: Text(
          _isEdit
              ? tr('This set and all its flashcards will be deleted. This can\'t be undone.')
              : tr('Are you sure you want to discard this set? All progress will be lost.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // close confirm
              if (_isEdit) {
                _deleteSet();
              } else {
                AppLogger.i('New set discarded', _tag);
                _clearDraft();
                Navigator.pop(context); // leave screen
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: Text(tr('Delete')),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSet() async {
    final id = widget.set!.id;
    AppLogger.i('Deleting set $id from editor', _tag);

    _showWaiting();

    try {
      await ApiService().deleteForGood('study-sets/$id');
      AppLogger.i('Set $id deleted', _tag);
      await _clearDraft();
      if (!mounted) return;
      Navigator.pop(context); // close loading
      Navigator.pop(context, SetDeleted(id)); // leave editor
    } catch (e) {
      AppLogger.e('Delete set $id failed: $e', tag: _tag);
      if (!mounted) return;
      Navigator.pop(context); // close loading
      AppToast.error(context, tr("Couldn't delete"), description: AppErrors.friendly(e));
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
    _shownBlank = _isBlank;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(_isEdit ? tr('Edit Study Set') : tr('Create Set')),
        trailing: [
          // Nothing to clear on an empty form.
          if (!_shownBlank)
            AppBarCircularButton(
              icon: Icons.cleaning_services_outlined,
              iconSize: 20,
              tooltip: tr('Clear'),
              onPressed: _loadingCards ? null : _confirmClear,
            ),
          // Visibility, editing and delete: the owner only.
          if (_isOwner)
            AppBarCircularButton(
              icon: Icons.settings_outlined,
              iconSize: 20,
              tooltip: tr('Set Options'),
              onPressed: _loadingCards ? null : _openSetOptionsDialog,
            ),
          AppBarCircularButton(
            icon: Icons.check_rounded,
            iconSize: 22,
            tooltip: tr('Save Set'),
            // Save stands out in the brand colour.
            color: AppTheme.accentText(context),
            dim: 0.12,
            onPressed: _loadingCards ? null : _saveSet,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loadingCards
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
                              decoration: InputDecoration(
                                labelText:
                                    tr('Title (e.g., Chapter 1: Vocabulary)'),
                                border: OutlineInputBorder(),
                              ),
                              // Spaces only = empty (the saved text is trimmed).
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? tr('Please enter a title')
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            if (!_showDescription)
                              TextButton.icon(
                                onPressed: () =>
                                    setState(() => _showDescription = true),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(tr('Add description')),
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
                                  labelText: tr('Description (optional)'),
                                  border: const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                    tooltip: tr('Remove description'),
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
                                    color: AppTheme.accentText(context),
                                  ),
                                  label: Text(
                                    _topics.isEmpty ? tr('Add topics') : tr('Edit'),
                                  ),
                                  labelStyle: TextStyle(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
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

                  // ── Cards from a photo or PDF ──────────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: AiCardsButton(onCards: _addAiCards),
                    ),
                  ),

                  // ── Section header ─────────────────────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        tr('Flashcards'),
                        style: TextStyle(
                          fontSize: 16,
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
                          key: cardItem.key,
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Slidable(
                            key: ValueKey(cardItem), // stable key
                            endActionPane: ActionPane(
                              motion: const DrawerMotion(),
                              extentRatio: 0.25,
                              children: [
                                SlidableAction(
                                  onPressed: (_) => _removeCard(cardItem),
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete_rounded,
                                  label: tr('Delete'),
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
                                          trf('Card {0}', [index + 1]),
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
                                                color: AppTheme.accentText(context),
                                              ),
                                              tooltip: cardItem.hasImage
                                                  ? tr('Change image')
                                                  : tr('Add image'),
                                              onPressed: cardItem.uploading
                                                  ? null
                                                  : () => _pickImage(cardItem),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            IconButton(
  tooltip: tr('Delete card'),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.redAccent,
                                              ),
                                              onPressed: () =>
                                                  _removeCard(cardItem),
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
                                      decoration: InputDecoration(
                                        labelText: tr('Term'),
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) => v == null || v.trim().isEmpty
                                          ? tr('Required')
                                          : null,
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: cardItem.definitionController,
                                      decoration: InputDecoration(
                                        labelText: tr('Definition'),
                                        border: OutlineInputBorder(),
                                      ),
                                      validator: (v) => v == null || v.trim().isEmpty
                                          ? tr('Required')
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
      ),
      floatingActionButton: _loadingCards
          ? null
          : FloatingActionButton(
              onPressed: _addCard,
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              elevation: 4,
              tooltip: tr('Add Card'),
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
            placeholder: (_, _) => ColoredBox(color: soft),
            errorWidget: (_, _, _) => ColoredBox(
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
  /// Finds the card in the list, to scroll to it.
  final key = GlobalKey();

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

  bool get isIncomplete =>
      termController.text.trim().isEmpty || definitionController.text.trim().isEmpty;

  bool get hasImage =>
      localImage != null || (imageUrl != null && imageUrl!.isNotEmpty);

  void dispose() {
    termController.dispose();
    definitionController.dispose();
  }
}
