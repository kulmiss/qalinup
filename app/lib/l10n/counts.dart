import 'l10n.dart';

// "1 card" / "8 cards", in the user's language.

String termsText(int n) => n == 1 ? tr('1 term') : trf('{0} terms', [n]);

String cardsText(int n) => n == 1 ? tr('1 card') : trf('{0} cards', [n]);

String setsText(int n) => n == 1 ? tr('1 set') : trf('{0} sets', [n]);

String postsText(int n) => n == 1 ? tr('1 post') : trf('{0} posts', [n]);

String questionsText(int n) => n == 1 ? tr('1 question') : trf('{0} questions', [n]);
