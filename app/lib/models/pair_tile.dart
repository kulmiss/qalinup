/// One tile of a matching game (Match, Memory): a card's term or definition.
class PairTile {
  /// The card this tile stands for. Can change, see [isPair].
  int cardId;
  final String text;
  final bool isTerm;

  PairTile(this.cardId, this.text, this.isTerm);

  /// Do tiles [a] and [b] belong together?
  ///
  /// Two cards can share a term or a definition ("bank", "noun"). Their
  /// tiles look the same, so either one is right: the look-alikes swap
  /// cards, and what's left on the board can still be matched.
  static bool isPair(List<PairTile> tiles, int a, int b) {
    if (tiles[a].isTerm == tiles[b].isTerm) return false;
    final term = tiles[a].isTerm ? tiles[a] : tiles[b];
    final definition = tiles[a].isTerm ? tiles[b] : tiles[a];
    if (term.cardId == definition.cardId) return true;

    for (final other in tiles) {
      // The term that belongs to this definition, or the other way around.
      final twin = other.isTerm ? term : definition;
      final wanted = other.isTerm ? definition : term;
      if (other.cardId != wanted.cardId || identical(other, wanted)) continue;
      if (other.text.trim() != twin.text.trim()) continue;
      final card = twin.cardId;
      twin.cardId = other.cardId;
      other.cardId = card;
      return true;
    }
    return false;
  }
}
