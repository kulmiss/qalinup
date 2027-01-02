import 'package:flutter/widgets.dart' show StringCharacters;

import '../l10n/l10n.dart';

class UserSummary {
  final int id;
  final String name;
  final String? photo;

  /// Ilays Plus member (shows the gold tick next to the name).
  final bool isPremium;

  const UserSummary({
    required this.id,
    required this.name,
    this.photo,
    this.isPremium = false,
  });

  /// First letter for the avatar fallback.
  /// The whole first character: half an emoji can't be drawn (it crashes).
  String get initial =>
      name.isNotEmpty ? name.characters.first.toUpperCase() : '?';

  bool get hasPhoto => photo != null && photo!.isNotEmpty;

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    return UserSummary(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? tr('Unknown'),
      photo: json['photo'] as String?,
      isPremium: json['is_premium'] == true || json['is_premium'] == 1,
    );
  }
}