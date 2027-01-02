import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/picked_photo.dart';
import '../../models/post.dart';
import '../../models/topic.dart';
import '../../services/api_service.dart';
import '../../services/config_service.dart';
import '../../services/offline_queue.dart';
import '../../services/topic_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/post_card.dart';
import '../../widgets/topic_picker.dart';
import '../../l10n/l10n.dart';
import '../../Utils/app_theme.dart';

/// Create a new post, or edit an existing one when [post] is given.
/// Returns the saved [Post], or null if cancelled.
class CreatePostScreen extends StatefulWidget {
  final Post? post;

  const CreatePostScreen({super.key, this.post});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  static const _tag = 'CreatePostScreen';
  static const _maxChars = 1000;

  /// Fallback when the `post_max_images` config row is missing.
  static const _defaultMaxImages = 4;

  late final TextEditingController _textCtrl;
  final _picker = ImagePicker();

  /// Edit mode: photos already on the post that the user keeps (in order).
  late List<PostImage> _existing;

  /// Newly picked photos, appended after the kept ones.
  final List<File> _newImages = [];

  late String _visibility;
  late List<Topic> _topics;
  bool _posting = false;
  bool _submitted = false; // lets the screen close without the discard dialog

  /// Local draft (one per post, plus one for a new post).
  String get _draftKey =>
      _isEdit ? 'draft_post_${widget.post!.id}' : 'draft_new_post';
  Timer? _draftTimer;

  /// The id this post was sent with, and what it looked like then. Sent again
  /// unchanged (the answer got lost), it keeps its id, so the server knows it
  /// already has it and doesn't make a second post.
  String? _sentId;
  String? _sentAs;

  /// True once posted or discarded: stop autosaving.
  bool _draftDone = false;

  bool get _isEdit => widget.post != null;

  /// Photo limit from the configs table (key: post_max_images).
  int get _maxImages {
    final raw = ConfigService.all['post_max_images']?.toString();
    final n = int.tryParse(raw ?? '');
    return (n == null || n < 1) ? _defaultMaxImages : n;
  }

  int get _imageCount => _existing.length + _newImages.length;

  int get _remaining => (_maxImages - _imageCount).clamp(0, _maxImages);

  bool get _hasChanges {
    final text = _textCtrl.text.trim();
    if (!_isEdit) return text.isNotEmpty || _newImages.isNotEmpty;

    final p = widget.post!;
    final keptIds = _existing.map((i) => i.id).toList();
    final origIds = p.images.map((i) => i.id).toList();
    return text != (p.body ?? '') ||
        _newImages.isNotEmpty ||
        keptIds.join(',') != origIds.join(',') ||
        _visibility != p.visibleTo ||
        _topics.map((x) => x.slug).join(',') !=
            p.topics.map((x) => x.slug).join(',');
  }

  bool get _canPost =>
      !_posting &&
      (_textCtrl.text.trim().isNotEmpty || _imageCount > 0) &&
      (!_isEdit || _hasChanges);

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.post?.body ?? '')
      ..addListener(() {
        setState(() {});
        _scheduleDraftSave();
      });
    _existing = [...?widget.post?.images];
    _visibility = widget.post?.visibleTo ?? 'everyone';
    _topics = [...?widget.post?.topics];
    TopicService.popular(); // warm the list so the picker opens instantly
    AppLogger.i(
      _isEdit
          ? 'Editor opened for post ${widget.post!.id} '
                '(${_existing.length} photos, max $_maxImages)'
          : 'Composer opened (max $_maxImages photos)',
      _tag,
    );
    _restoreDraft().then((_) => _restoreLostPhotos());
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    // Last save on leaving (read now, before the controller is disposed).
    if (!_draftDone) _writeDraft(_draftJson());
    _textCtrl.dispose();
    super.dispose();
  }

  // ---------------- Draft ----------------

  /// Save shortly after the last change.
  void _scheduleDraftSave() {
    if (_draftDone) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted && !_draftDone) _writeDraft(_draftJson());
    });
  }

  /// The form as JSON, or null when nothing changed.
  String? _draftJson() {
    if (!_hasChanges) return null;
    return jsonEncode({..._formJson(), 'sent_id': ?_sentId, 'sent_as': ?_sentAs});
  }

  Map<String, dynamic> _formJson() => {
    'body': _textCtrl.text,
    'visible_to': _visibility,
    'topics': [
      for (final t in _topics) {'id': t.id, 'name': t.name, 'slug': t.slug},
    ],
    'keep_image_ids': [for (final i in _existing) i.id],
    'new_images': [for (final f in _newImages) f.path],
  };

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
      final keepIds = [
        for (final id in (d['keep_image_ids'] as List? ?? [])) '$id',
      ];
      final original = widget.post?.images ?? const <PostImage>[];
      final kept = [
        for (final id in keepIds) ...original.where((i) => '${i.id}' == id),
      ];
      // Picked photos live in the app cache; skip any that were cleaned up.
      final files = [
        for (final p in (d['new_images'] as List? ?? []))
          if (File('$p').existsSync()) File('$p'),
      ].take((_maxImages - kept.length).clamp(0, _maxImages)).toList();

      setState(() {
        _sentId = d['sent_id'] as String?;
        _sentAs = d['sent_as'] as String?;
        _textCtrl.text = '${d['body'] ?? ''}';
        _visibility = '${d['visible_to'] ?? _visibility}';
        _topics = [
          for (final t in (d['topics'] as List? ?? []))
            Topic.fromJson(Map<String, dynamic>.from(t)),
        ];
        _existing = kept;
        _newImages
          ..clear()
          ..addAll(files);
      });
      AppLogger.i(
        'Draft restored (${kept.length} kept, ${files.length} new photos)',
        _tag,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // Goes away by itself. With a button, Flutter keeps it for good.
          persist: false,
          content: Text(
            _isEdit ? tr('Unsaved changes restored') : tr('Unsaved post restored'),
          ),
          action: SnackBarAction(label: tr('Discard'), onPressed: _discardDraft),
        ),
      );
    } catch (e) {
      AppLogger.w('Draft restore failed: $e', _tag);
    }
  }

  /// Set while the camera or gallery is open for this post.
  String get _askedKey => '${_draftKey}_photo';

  /// Opens the camera or gallery. Small phones close our app behind it, so
  /// everything typed is saved first.
  Future<T> _whilePicking<T>(Future<T> Function() pick) async {
    _draftTimer?.cancel();
    await _writeDraft(_draftJson());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_askedKey, true);
    try {
      return await pick();
    } finally {
      await prefs.remove(_askedKey);
    }
  }

  /// The photos of a pick during which Android closed the app.
  Future<void> _restoreLostPhotos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_askedKey) != true) return;
      await prefs.remove(_askedKey);
      if (!mounted || defaultTargetPlatform != TargetPlatform.android) return;

      final lost = (await _picker.retrieveLostData()).files ?? const [];
      if (lost.isEmpty) return;
      AppLogger.i('${lost.length} photo(s) back after a restart', _tag);
      await _addPicked(lost);
    } catch (e) {
      AppLogger.w('Lost photos not restored: $e', _tag);
    }
  }

  /// Returns how many fitted.
  Future<int> _addPicked(List<XFile> picked) async {
    final files = [for (final x in picked.take(_remaining)) await PickedPhoto.keep(x)];
    if (!mounted) return 0;
    setState(() => _newImages.addAll(files));
    _scheduleDraftSave();
    return files.length;
  }

  /// Back to an empty post (new) or the saved version (edit).
  void _discardDraft() {
    AppLogger.i('Draft discarded', _tag);
    _writeDraft(null);
    if (!mounted) return; // tapped just after leaving the screen
    setState(() {
      _textCtrl.text = widget.post?.body ?? '';
      _existing = [...?widget.post?.images];
      _newImages.clear();
      _visibility = widget.post?.visibleTo ?? 'everyone';
      _topics = [...?widget.post?.topics];
    });
  }

  // ---------------- Photos ----------------

  void _limitReached() {
    AppToast.warning(context, trf('You can add up to {0} photos.', [_maxImages]));
  }

  Future<void> _pickFromGallery() async {
    if (_remaining == 0) return _limitReached();
    AppLogger.i('Picking up to $_remaining photos from gallery', _tag);

    try {
      // pickMultiImage's `limit` must be >= 2, so one slot uses pickImage.
      final picked = _remaining == 1
          ? [
              ?await _whilePicking(
                () => _picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                  maxWidth: 1600,
                ),
              ),
            ]
          : await _whilePicking(
              () => _picker.pickMultiImage(
                imageQuality: 80,
                maxWidth: 1600,
                limit: _remaining,
              ),
            );

      if (picked.isEmpty) {
        AppLogger.i('Photo pick cancelled', _tag);
        return;
      }
      if (!mounted) return;

      final added = await _addPicked(picked);
      if (!mounted) return;
      AppLogger.i('Added $added photo(s), now $_imageCount', _tag);

      if (picked.length > added) _limitReached();
    } catch (e) {
      AppLogger.e('Gallery pick failed: $e', tag: _tag);
      if (!mounted) return;
      AppToast.error(context, tr("Couldn't open the gallery"), description: AppErrors.friendly(e));
    }
  }

  Future<void> _pickFromCamera() async {
    if (_remaining == 0) return _limitReached();
    AppLogger.i('Opening camera', _tag);

    try {
      final shot = await _whilePicking(
        () => _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
          maxWidth: 1600,
        ),
      );
      if (shot == null || !mounted) return;
      await _addPicked([shot]);
      AppLogger.i('Camera photo added, now $_imageCount', _tag);
    } catch (e) {
      AppLogger.e('Camera failed: $e', tag: _tag);
      if (!mounted) return;
      AppToast.error(context, tr("Couldn't open the camera"), description: AppErrors.friendly(e));
    }
  }

  // ---------------- Submit ----------------

  Future<void> _submit() async {
    if (!_canPost) return;
    FocusScope.of(context).unfocus();
    setState(() => _posting = true);

    final text = _textCtrl.text.trim();
    AppLogger.i(
      '${_isEdit ? "Updating post ${widget.post!.id}" : "Submitting post"} '
      '(chars: ${text.length}, kept: ${_existing.length}, '
      'new: ${_newImages.length}, visibility: $_visibility, '
      'topics: ${_topics.map((x) => x.slug).join(",")})',
      _tag,
    );

    final form = jsonEncode(_formJson());
    if (_sentAs != form) {
      _sentId = OfflineQueue.newId();
      _sentAs = form;
    }
    _scheduleDraftSave(); // the draft remembers it too

    try {
      final res = await ApiService().postMultipart(
        _isEdit ? 'posts/${widget.post!.id}' : 'posts',
        fields: {
          // In edit mode always send body, so clearing the text works.
          if (_isEdit || text.isNotEmpty) 'body': text,
          'visible_to': _visibility,
          if (!_isEdit) 'client_id': _sentId!,
          // Always sent, so removing every tag also works on edit.
          // Names, not ids: new topics are created by the server.
          'topics_sent': '1',
          for (var i = 0; i < _topics.length; i++)
            'topics[$i]': _topics[i].name,
          // Edit: which existing photos to keep, in order.
          if (_isEdit) 'keep_images_sent': '1',
          if (_isEdit)
            for (var i = 0; i < _existing.length; i++)
              'keep_image_ids[$i]': '${_existing[i].id}',
        },
        // Indexed keys -> Laravel receives an images[] array.
        files: {
          for (var i = 0; i < _newImages.length; i++)
            'images[$i]': _newImages[i],
        },
        requireAuth: true,
        // Several photos can take a while on slow networks.
        timeout: Duration(seconds: 60 + 20 * _newImages.length),
      );

      final post = Post.fromJson(Map<String, dynamic>.from(res));
      AppLogger.i('Post ${post.id} ${_isEdit ? "updated" : "created"}', _tag);

      // Saved on the server: the local draft is no longer needed.
      await _clearDraft();
      if (!mounted) return;

      // Rebuild with canPop = true first, then close with the saved post.
      setState(() => _submitted = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context, post);
      });
    } catch (e) {
      AppLogger.e(
        'Post ${_isEdit ? "update" : "submit"} failed: $e',
        tag: _tag,
      );
      if (!mounted) return;
      setState(() => _posting = false);
      AppToast.error(context, tr("Couldn't save your post"), description: AppErrors.friendly(e));
    }
  }

  // ---------------- Visibility ----------------

  Future<void> _pickVisibility() async {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                tr('Who can see this post?'),
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final v in PostVisibility.options)
              ListTile(
                leading: Icon(
                  PostCard.visibilityIcon(v),
                  color: AppTheme.accentText(context),
                ),
                title: Text(
                  PostVisibility.label(v),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  PostVisibility.description(v),
                  style: TextStyle(color: subtext),
                ),
                trailing: v == _visibility
                    ? Icon(Icons.check_circle_rounded, color: AppTheme.accentText(context))
                    : null,
                onTap: () => Navigator.pop(ctx, v),
              ),
            const SizedBox(height: 8),
          ],
        )),
      ),
    );

    if (picked != null && mounted) {
      AppLogger.i('Visibility set to $picked', _tag);
      setState(() => _visibility = picked);
      _scheduleDraftSave();
    }
  }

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

  /// Leaving with changes: keep the draft, discard it, or stay.
  /// Returns true when the screen should close.
  Future<bool> _confirmDiscard() async {
    if (!_hasChanges) return true;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true, // the keyboard may still be open
        title: Text(_isEdit ? tr('Leave without saving?') : tr('Leave this post?')),
        content: Text(
          _isEdit
              ? tr('Keep your edits as a draft, or discard them.')
              : tr('Keep it as a draft for later, or discard it.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'stay'),
            child: Text(tr('Keep editing')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: Text(
              tr('Discard'),
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'draft'),
            child: Text(tr('Save draft')),
          ),
        ],
      ),
    );
    AppLogger.i('Leave dialog: ${choice ?? "dismissed"}', _tag);

    if (choice == 'discard') {
      await _clearDraft();
      return true;
    }
    return choice == 'draft'; // dispose() writes the draft
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final card = theme.cardTheme.color ?? scheme.surface;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final accent = scheme.primary;

    final remainingChars = _maxChars - _textCtrl.text.length;

    return PopScope(
      canPop: _submitted || (!_hasChanges && !_posting),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _posting) return;
        if (await _confirmDiscard() && context.mounted) {
          setState(() => _submitted = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) Navigator.pop(context);
          });
        }
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: CustomAppBar(
          backgroundColor: bg,
          // ✕ instead of a back arrow: this is a composer.
          leading: AppBarCircularButton(
            icon: Icons.close_rounded,
            iconSize: 20,
            tooltip: tr('Close'),
            onPressed: _posting ? null : () => Navigator.maybePop(context),
          ),
          title: Text(_isEdit ? tr('Edit post') : tr('New post')),
          trailing: [
            FilledButton(
              onPressed: _canPost ? _submit : null,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: scheme.onPrimary,
                disabledBackgroundColor: accent.withValues(alpha: 0.35),
                disabledForegroundColor: Colors.white70,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                minimumSize: const Size(0, 38),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _posting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _isEdit ? tr('Save') : tr('Post'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
        body: AbsorbPointer(
          absorbing: _posting, // freeze the form while saving
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    TextField(
                      controller: _textCtrl,
                      autofocus: !_isEdit,
                      maxLines: null,
                      minLines: 5,
                      maxLength: _maxChars,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(color: text, fontSize: 15, height: 1.4),
                      decoration: InputDecoration(
                        hintText: tr('What do you want to share?'),
                        hintStyle: TextStyle(color: subtext, fontSize: 15),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        counterText: '',
                      ),
                    ),

                    // ---- Topic tags ----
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
                          label: Text(_topics.isEmpty ? tr('Add topics') : tr('Edit')),
                          labelStyle: TextStyle(
                            color: text,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          backgroundColor: accent.withValues(alpha: 0.10),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ],
                    ),

                    // ---- Photos ----
                    if (_imageCount > 0) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr('Photos'),
                              style: TextStyle(
                                color: text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$_imageCount/$_maxImages',
                            style: TextStyle(
                              color: _remaining == 0
                                  ? Colors.redAccent
                                  : subtext,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 116,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (var i = 0; i < _existing.length; i++)
                              _Thumb(
                                key: ValueKey('e${_existing[i].id}'),
                                image: CachedNetworkImage(
                                  imageUrl: _existing[i].url,
                                  httpHeaders: const {
                                    'ngrok-skip-browser-warning': 'true',
                                  },
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) =>
                                      const ImageSkeleton(showIcon: false),
                                ),
                                onRemove: () {
                                  setState(() => _existing.removeAt(i));
                                  _scheduleDraftSave();
                                },
                              ),
                            for (var i = 0; i < _newImages.length; i++)
                              _Thumb(
                                key: ValueKey(_newImages[i].path),
                                image: Image.file(
                                  _newImages[i],
                                  fit: BoxFit.cover,
                                ),
                                onRemove: () {
                                  setState(() => _newImages.removeAt(i));
                                  _scheduleDraftSave();
                                },
                              ),
                            // "Add more" tile while there's room.
                            if (_remaining > 0)
                              _AddTile(
                                border: border,
                                color: subtext,
                                onTap: _pickFromGallery,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // ---- Bottom toolbar ----
              Container(
                decoration: BoxDecoration(
                  color: card,
                  border: Border(top: BorderSide(color: border)),
                ),
                padding: EdgeInsets.fromLTRB(
                  8,
                  6,
                  16,
                  6 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: tr('Photos'),
                      icon: Icon(
                        Icons.photo_library_outlined,
                        color: _remaining == 0 ? subtext : AppTheme.accentText(context),
                      ),
                      onPressed: _pickFromGallery,
                    ),
                    IconButton(
                      tooltip: tr('Camera'),
                      icon: Icon(
                        Icons.photo_camera_outlined,
                        color: _remaining == 0 ? subtext : AppTheme.accentText(context),
                      ),
                      onPressed: _pickFromCamera,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ActionChip(
                          onPressed: _pickVisibility,
                          avatar: Icon(
                            PostCard.visibilityIcon(_visibility),
                            size: 16,
                            color: AppTheme.accentText(context),
                          ),
                          label: Text(
                            PostVisibility.label(_visibility),
                            overflow: TextOverflow.ellipsis,
                          ),
                          labelStyle: TextStyle(
                            color: text,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          backgroundColor: accent.withValues(alpha: 0.10),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$remainingChars',
                      style: TextStyle(
                        color: remainingChars < 50 ? Colors.redAccent : subtext,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A square photo preview with a remove (✕) button.
class _Thumb extends StatelessWidget {
  final Widget image;
  final VoidCallback onRemove;

  const _Thumb({super.key, required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 116, height: 116, child: image),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dashed-style "+" tile to add more photos.
class _AddTile extends StatelessWidget {
  final Color border;
  final Color color;
  final VoidCallback onTap;

  const _AddTile({
    required this.border,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 116,
        height: 116,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              tr('Add'),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
