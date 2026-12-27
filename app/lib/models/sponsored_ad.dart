import '../Utils/constants.dart';
import '../l10n/l10n.dart';

class SponsoredAd {
  final int id;
  final String advertiser;
  final String? logoUrl;
  final String title;
  final String? body;
  final String? imageUrl;
  final String ctaLabel;
  final String url;

  const SponsoredAd({
    required this.id,
    required this.advertiser,
    this.logoUrl,
    required this.title,
    this.body,
    this.imageUrl,
    required this.ctaLabel,
    required this.url,
  });

  /// Trimmed text, or null when missing or empty.
  static String? _str(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  /// Same host as post images: `<baseUrl>/storage/<path>`.
  static String? _img(dynamic v) {
    final s = _str(v);
    if (s == null) return null;

    // Server sends 'http://127.0.0.1:8000/storage/ads/x.png' (or just
    // 'ads/x.png'): keep only the path and use the app's base URL.
    final i = s.indexOf('/storage/');
    if (i >= 0) {
      return '${Constants.baseUrl}${s.substring(i)}';
    }
    if (s.startsWith('http')) return s; // external image, use as-is
    return '${Constants.baseUrl}/storage/${s.replaceFirst(RegExp(r'^/+'), '')}';
  }

  static SponsoredAd? fromJson(Map<String, dynamic> m) {
    final id = int.tryParse('${m['id']}');
    final url = _str(m['url']);
    final title = _str(m['title']);
    if (id == null || url == null || title == null) return null;

    return SponsoredAd(
      id: id,
      advertiser: _str(m['advertiser']) ?? 'Sponsored',
      logoUrl: _img(m['logo_url']),
      title: title,
      body: _str(m['body']),
      imageUrl: _img(m['image_url']),
      ctaLabel: _str(m['cta_label']) ?? tr('Learn more'),
      url: url,
    );
  }
}
