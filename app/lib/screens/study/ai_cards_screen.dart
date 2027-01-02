import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../l10n/l10n.dart';
import '../../providers/user_provider.dart';
import '../../services/ai_cards_service.dart';
import '../../services/api_service.dart';
import '../../services/offline_queue.dart';
import '../../widgets/custom_app_bar.dart';
import '../../Utils/app_theme.dart';

/// Reads [file] with AI and shows the suggested cards to check and edit.
/// Pops with the kept cards (`List<AiCard>`), or null.
///
/// No [file]: the month's limit is already reached, only show that.
class AiCardsScreen extends StatefulWidget {
  final File? file;

  const AiCardsScreen({super.key, this.file});

  @override
  State<AiCardsScreen> createState() => _AiCardsScreenState();
}

class _Suggestion {
  final TextEditingController term;
  final TextEditingController definition;

  _Suggestion(AiCard card)
    : term = TextEditingController(text: card.term),
      definition = TextEditingController(text: card.definition);

  bool get complete =>
      term.text.trim().isNotEmpty && definition.text.trim().isNotEmpty;

  void dispose() {
    term.dispose();
    definition.dispose();
  }
}

class _AiCardsScreenState extends State<AiCardsScreen> {
  static const _tag = 'AiCardsScreen';

  /// This file's id for the server, the same for every try.
  final _id = OfflineQueue.newId();

  bool _working = false;
  double _sent = 0;

  String? _error;
  bool _limitReached = false;
  bool _canRetry = true;

  List<_Suggestion> _cards = [];

  /// Set after a try to add with empty fields: they turn red.
  bool _showEmpty = false;

  @override
  void initState() {
    super.initState();
    if (widget.file == null) {
      _limitReached = true;
    } else {
      _start();
    }
  }

  @override
  void dispose() {
    for (final c in _cards) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _working = true;
      _sent = 0;
      _error = null;
      _limitReached = false;
    });
    try {
      final cards = await AiCardsService.makeCards(
        widget.file!,
        id: _id,
        onProgress: (sent) {
          if (mounted) setState(() => _sent = sent);
        },
      );
      if (!mounted) return;
      setState(() {
        _cards = cards.map(_Suggestion.new).toList();
        _working = false;
      });
    } catch (e) {
      AppLogger.w('Making cards failed: $e', _tag);
      if (!mounted) return;
      final api = e is ApiException ? e : null;
      setState(() {
        _working = false;
        _error = AppErrors.friendly(e);
        _limitReached = api?.body?['limit_reached'] == true;
        // The same file gives the same answer: no point in trying again.
        _canRetry = api?.statusCode != 422 && api?.statusCode != 403;
      });
    }
  }

  /// Nothing to lose: leave. Else ask, because this one is already counted.
  Future<void> _leave() async {
    if (!_working && _cards.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Leave without adding?')),
        content: Text(tr('The suggested cards will be lost.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Stay')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: Text(tr('Leave')),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  void _remove(_Suggestion card) {
    if (!_cards.contains(card)) return; // tapped twice
    setState(() => _cards.remove(card));
    // After the frame: its text fields still use the controllers now.
    WidgetsBinding.instance.addPostFrameCallback((_) => card.dispose());
    if (_cards.isEmpty) Navigator.pop(context);
  }

  void _add() {
    if (_cards.any((c) => !c.complete)) {
      setState(() => _showEmpty = true);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(tr('Some cards are empty. Fill them in or delete them.')),
          ),
        );
      return;
    }
    Navigator.pop<List<AiCard>>(context, [
      for (final c in _cards)
        (term: c.term.text.trim(), definition: c.definition.text.trim()),
    ]);
  }

  Future<void> _getPlus() async {
    await AppRoutes.openPremium(context);
    if (!mounted || !context.read<UserProvider>().isPremium) return;
    // Just upgraded: go on with the same file.
    AiCardsService.refreshUsage();
    if (widget.file != null) {
      _start();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final hasCards = !_working && _cards.isNotEmpty;

    return PopScope(
      canPop: !_working && _cards.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: CustomAppBar(
          backgroundColor: bg,
          showBackButton: true,
          onBackPressed: _leave,
          title: Text(tr('Cards from your notes')),
        ),
        body: SafeArea(
          top: false,
          child: _working
              ? _progress()
              : hasCards
              ? _results()
              : _problem(),
        ),
        bottomNavigationBar: hasCards
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _wideButton(
                    _cards.length == 1
                        ? tr('Add 1 card to the set')
                        : trf('Add {0} cards to the set', [_cards.length]),
                    _add,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _wideButton(String text, VoidCallback onPressed) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );

  /// Icon, title and text in the middle of the screen (scrolls when small).
  Widget _message(IconData icon, String title, String? text, List<Widget> below) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppTheme.accentText(context)),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (text != null) ...[
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.65),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 24),
            ...below,
          ],
        ),
      ),
    );
  }

  Widget _progress() {
    final uploading = _sent < 1;
    return _message(
      Icons.auto_awesome_rounded,
      uploading ? tr('Uploading your notes…') : tr('Making your cards…'),
      uploading ? null : tr('This can take up to a minute.'),
      [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: uploading ? _sent : null,
          ),
        ),
      ],
    );
  }

  Widget _problem() {
    if (_limitReached) {
      final usage = AiCardsService.usage.value;
      final premium =
          usage?.isPremium ?? context.read<UserProvider>().isPremium;
      return _message(
        Icons.auto_awesome_rounded,
        tr("You've used them all this month"),
        _error ??
            (premium
                ? tr('You can make more cards with AI next month.')
                : tr('Get Plus to make more cards from photos and PDFs.')),
        [if (!premium) _wideButton(tr('Get Plus'), _getPlus)],
      );
    }
    return _message(
      Icons.image_search_rounded,
      tr("Couldn't make cards"),
      _error,
      [
        _canRetry
            ? _wideButton(tr('Try again'), _start)
            : _wideButton(tr('Choose another file'), () => Navigator.pop(context)),
      ],
    );
  }

  Widget _results() {
    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: _cards.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              tr('AI can make mistakes. Check the cards before you add them.'),
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.65),
                fontSize: 13,
              ),
            ),
          );
        }
        final card = _cards[i - 1];
        return Padding(
          key: ObjectKey(card),
          padding: const EdgeInsets.only(bottom: 12),
          child: _suggestion(card, i),
        );
      },
    );
  }

  Widget _suggestion(_Suggestion card, int number) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trf('Card {0}', [number]),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.hintColor,
                  ),
                ),
              ),
              IconButton(
                tooltip: tr('Delete card'),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                visualDensity: VisualDensity.compact,
                onPressed: () => _remove(card),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _field(card.term, tr('Term'), AiCardsService.maxTerm),
          const SizedBox(height: 12),
          _field(card.definition, tr('Definition'), AiCardsService.maxDefinition),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, int max) =>
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: TextField(
          controller: controller,
          minLines: 1,
          maxLines: 4,
          inputFormatters: [LengthLimitingTextInputFormatter(max)],
          onChanged: _showEmpty ? (_) => setState(() {}) : null,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: _showEmpty && controller.text.trim().isEmpty
                ? tr('Required')
                : null,
          ),
        ),
      );
}
