class UserSummary {
  final int id;
  final String name;
  final String? photo;

  const UserSummary({
    required this.id,
    required this.name,
    this.photo,
  });

  /// First letter for the avatar fallback.
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  bool get hasPhoto => photo != null && photo!.isNotEmpty;

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    return UserSummary(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? 'Unknown',
      photo: json['photo'] as String?,
    );
  }
}