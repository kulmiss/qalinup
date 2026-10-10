import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../Providers/user_provider.dart';
import '../Utils/app_logger.dart';
import '../services/ad_service.dart';

/// Adaptive banner (full width) for free users. Takes no space for
/// Ilays Plus members, before it loads, or if it fails.
class BannerAdBox extends StatefulWidget {
  const BannerAdBox({super.key});

  @override
  State<BannerAdBox> createState() => _BannerAdBoxState();
}

class _BannerAdBoxState extends State<BannerAdBox> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    await AdService.init(); // wait for AdMob if it's still starting
    if (!mounted || !AdService.adsEnabled) return;
    // Standard 320x50 banner: slim, so it never takes over the screen.
    _ad = BannerAd(
      adUnitId: AdService.bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, e) {
          AppLogger.w('Banner failed: ${e.message}', 'Ads');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hides right away if they upgrade while it's on screen.
    final premium = context.watch<UserProvider>().isPremium;
    final ad = _ad;
    // No ad: an empty strip the height of the phone's navigation bar.
    // As the Scaffold's bottomNavigationBar it must keep that gap, or the
    // page slides under the system buttons.
    if (premium || ad == null || !_loaded) {
      return const SafeArea(
        top: false,
        child: SizedBox(width: double.infinity),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        height: ad.size.height.toDouble(),
        alignment: Alignment.center,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }
}

/// Native ad as a card in a list (Google's medium template, styled to
/// match the app's light/dark theme). Takes no space until loaded.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key});

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    await AdService.init(); // wait for AdMob if it's still starting
    if (!mounted || !AdService.adsEnabled) return;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final card = theme.cardTheme.color ?? scheme.surface;
    final text = scheme.onSurface;
    final subtext = scheme.onSurfaceVariant;

    _ad = NativeAd(
      adUnitId: AdService.nativeId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: card,
        cornerRadius: 12,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
          style: NativeTemplateFontStyle.bold,
          size: 15,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: text,
          style: NativeTemplateFontStyle.bold,
          size: 16,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: subtext,
          size: 13,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: dark ? Colors.white70 : Colors.black54,
          size: 13,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, e) {
          AppLogger.w('Native ad failed: ${e.message}', 'Ads');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<UserProvider>().isPremium;
    final ad = _ad;
    if (premium || ad == null || !_loaded) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final border =
        theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        // Medium template needs roughly this much room.
        constraints: const BoxConstraints(minHeight: 320, maxHeight: 360),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
