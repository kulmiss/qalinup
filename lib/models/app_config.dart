import '../l10n/l10n.dart';
class AppConfig {
  final String key;
  final String? value;

  AppConfig({
    required this.key,
    this.value,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      key: json['key'] ?? '',
      value: json['value']?.toString(),
    );
  }

  static List<AppConfig> listFromMap(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;

    return data.entries.map((entry) {
      return AppConfig(
        key: entry.key,
        value: entry.value?.toString(),
      );
    }).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'value': value,
    };
  }

  AppConfig copyWith({
    String? key,
    String? value,
  }) {
    return AppConfig(
      key: key ?? this.key,
      value: value ?? this.value,
    );
  }

  @override
  String toString() {
    return trf('AppConfig(key: {0}, value: {1})', [key, value]);
  }
}