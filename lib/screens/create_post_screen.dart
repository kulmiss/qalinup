import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../Utils/app_logger.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';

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

  late final TextEditingController _textCtrl;
  final _picker = ImagePicker();

  File? _image; // newly picked image
  bool _removeExisting = false; // edit mode: user removed the old image
  late String _visibility;
  bool _posting = false;
  bool _submitted = false; // lets the screen close without the discard dialog

  bool get _isEdit => widget.post != null;

  String? get _existingImageUrl =>
      _isEdit && !_removeExisting ? widget.post!.imageUrl : null;

  bool get _hasAnyImage => _image != null || _existingImageUrl != null;

  bool get _hasChanges {
    final text = _textCtrl.text.trim();
    if (!_isEdit) return text.isNotEmpty || _image != null;
    final p = widget.post!;
    return text != (p.body ?? '') ||
        _image != null ||
        _removeExisting ||
        _visibility != p.visibleTo;
  }

  bool get _canPost =>
      !_posting &&
      (_textCtrl.text.trim().isNotEmpty || _hasAnyImage) &&
      (!_isEdit || _hasChanges);

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.post?.body ?? '')
      ..addListener(() => setState(() {}));
    _visibility = widget.post?.visibleTo ?? 'everyone';
    AppLogger.i(
      _isEdit ? 'Editor opened for post ${widget.post!.id}' : 'Composer opened',
      _tag,
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    AppLogger.i('Picking image from ${source.name}', _tag);
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null) {
        AppLogger.i('Image pick cancelled', _tag);
      } else if (mounted) {
        AppLogger.i('Image picked: ${picked.path}', _tag);
        setState(() => _image = File(picked.path));
      }
    } catch (e) {
      AppLogger.e('Image pick failed (${source.name}): $e', tag: _tag);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Couldn't open the image: $e")));
    }
  }

  void _removeImage() {
    setState(() {
      if (_image != null) {
        _image = null; // drop the new pick (old one, if any, shows again)
      } else {
        _removeExisting = true;
      }
    });
    AppLogger.i('Image removed', _tag);
  }

  Future<void> _submit() async {
    if (!_canPost) return;
    FocusScope.of(context).unfocus();
    setState(() => _posting = true);

    final text = _textCtrl.text.trim();
    AppLogger.i(
      '${_isEdit ? "Updating post ${widget.post!.id}" : "Submitting post"} '
      '(chars: ${text.length}, new image: ${_image != null}, '
      'remove image: $_removeExisting, visibility: $_visibility)',
      _tag,
    );

    try {
      final res = await ApiService().postMultipart(
        _isEdit ? 'posts/${widget.post!.id}' : 'posts',
        fields: {
          // In edit mode always send body, so clearing the text works.
          if (_isEdit || text.isNotEmpty) 'body': text,
          'visible_to': _visibility,
          if (_isEdit && _removeExisting && _image == null) 'remove_image': '1',
        },
        files: {if (_image != null) 'image': _image!},
        requireAuth: true,
      );

      final post = Post.fromJson(Map<String, dynamic>.from(res));
      AppLogger.i('Post ${post.id} ${_isEdit ? "updated" : "created"}', _tag);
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _pickVisibility() async {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);
    const accent = Color(0xFF4255FF);

    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Who can see this post?',
                style: TextStyle(
                  color: text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final v in PostVisibility.options)
              ListTile(
                leading: Icon(PostCard.visibilityIcon(v), color: accent),
                title: Text(
                  PostVisibility.label(v),
                  style: TextStyle(color: text, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  PostVisibility.description(v),
                  style: TextStyle(color: subtext),
                ),
                trailing: v == _visibility
                    ? const Icon(Icons.check_circle_rounded, color: accent)
                    : null,
                onTap: () => Navigator.pop(ctx, v),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (picked != null && mounted) {
      AppLogger.i('Visibility set to $picked', _tag);
      setState(() => _visibility = picked);
    }
  }

  /// Ask before throwing away unsaved changes.
  Future<bool> _confirmDiscard() async {
    if (!_hasChanges) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_isEdit ? 'Discard changes?' : 'Discard post?'),
        content: Text(
          _isEdit
              ? 'Your edits will be lost.'
              : 'Your text and image will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Discard',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    AppLogger.i(
      'Discard dialog: ${discard == true ? "discarded" : "kept"}',
      _tag,
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? const Color(0xFF0A092D) : const Color(0xFFF6F7FB);
    final card = dark ? const Color(0xFF2E3856) : Colors.white;
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);
    final border = dark ? const Color(0xFF2E3856) : const Color(0xFFD9DDE8);
    const accent = Color(0xFF4255FF);

    final remaining = _maxChars - _textCtrl.text.length;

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
        appBar: AppBar(
          backgroundColor: bg,
          foregroundColor: text,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _posting ? null : () => Navigator.maybePop(context),
          ),
          title: Text(
            _isEdit ? 'Edit post' : 'New post',
            style: TextStyle(
              color: text,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                onPressed: _canPost ? _submit : null,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  disabledBackgroundColor: accent.withValues(alpha: 0.35),
                  disabledForegroundColor: Colors.white70,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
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
                        _isEdit ? 'Save' : 'Post',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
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
                      style: TextStyle(color: text, fontSize: 17, height: 1.4),
                      decoration: InputDecoration(
                        hintText: 'What do you want to share?',
                        hintStyle: TextStyle(color: subtext, fontSize: 17),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        counterText: '',
                      ),
                    ),
                    if (_hasAnyImage) ...[
                      const SizedBox(height: 12),
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _image != null
                                ? Image.file(
                                    _image!,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  )
                                : CachedNetworkImage(
                                    imageUrl: _existingImageUrl!,
                                    httpHeaders: const {
                                      'ngrok-skip-browser-warning': 'true',
                                    },
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => const ImageSkeleton(
                                      height: PostCard.imageHeight,
                                    ),
                                  ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Material(
                              color: Colors.black54,
                              shape: const CircleBorder(),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: _removeImage,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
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
                      tooltip: 'Photo',
                      icon: const Icon(Icons.image_outlined, color: accent),
                      onPressed: () => _pickImage(ImageSource.gallery),
                    ),
                    IconButton(
                      tooltip: 'Camera',
                      icon: const Icon(
                        Icons.photo_camera_outlined,
                        color: accent,
                      ),
                      onPressed: () => _pickImage(ImageSource.camera),
                    ),
                    const SizedBox(width: 4),
                    ActionChip(
                      onPressed: _pickVisibility,
                      avatar: Icon(
                        PostCard.visibilityIcon(_visibility),
                        size: 16,
                        color: accent,
                      ),
                      label: Text(PostVisibility.label(_visibility)),
                      labelStyle: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      backgroundColor: accent.withValues(alpha: 0.10),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$remaining',
                      style: TextStyle(
                        color: remaining < 50 ? Colors.redAccent : subtext,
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
