import 'package:flutter/material.dart';

import '../../Utils/app_routes.dart';
import '../../l10n/l10n.dart';
import '../../services/app_open_ad_manager.dart';
import '../../services/app_update_service.dart';
import '../../services/deep_link_service.dart';
import '../../services/notification_service.dart';
import '../../services/offline_queue.dart';
import '../../services/push_service.dart';
import '../../widgets/home_bottom_nav_bar.dart';
import '../../widgets/home_top_nav_bar.dart';
import '../study/collection_screen.dart';
import 'discover_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  int _currentIndex = 0;
  int _previousIndex = 0;

  /// Home's top bar follows the finger: it slides up as you scroll down
  /// the feed and back down as you scroll up, then snaps fully open or
  /// closed when the scroll stops. 0 = shown, 1 = hidden.
  late final AnimationController _bar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  /// Bar height incl. status bar (set in build).
  double _barMax = 1;

  static const _fadeDuration = Duration(milliseconds: 400);
  static const _fadeCurve = Curves.easeOut;

  late final AnimationController _fade;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();

    // Push: permission + save this phone's token (once per session).
    PushService.init();

    // Unread count for the dot on the profile picture.
    WidgetsBinding.instance.addObserver(this);
    NotificationService.refreshUnread();

    // App start or login: send what was studied without internet.
    OfflineQueue.flush();

    // Open a shared link that arrived during startup/login.
    DeepLinkService.homeOpened();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService.markReady();
      // App open ad on start, if one already loaded (free users).
      AppOpenAdManager.showIfReady();
    });

    // Play in-app update check, a moment after Home appears.
    Future.delayed(const Duration(seconds: 3), AppUpdateService.check);

    _fade =
        AnimationController(vsync: this, duration: _fadeDuration, value: 1.0)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) setState(() {});
          });

    _fadeIn = CurvedAnimation(parent: _fade, curve: _fadeCurve);
  }

  @override
  void dispose() {
    // Logout / session expired: links now wait for the next login.
    DeepLinkService.homeClosed();
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    _bar.dispose();
    super.dispose();
  }

  /// Back in the app: someone may have liked your post meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.refreshUnread();
      OfflineQueue.flush();
    }
  }

  /// Only the feed's own vertical scroll (not the sideways rows).
  bool _onFeedScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final pixels = n.metrics.pixels;

    if (n is ScrollUpdateNotification && n.scrollDelta != null) {
      // Move with the finger: same distance as the feed scrolled.
      if (pixels <= 0) {
        _bar.value = 0; // at the top: always open
      } else {
        _bar.stop();
        _bar.value = (_bar.value + n.scrollDelta! / _barMax).clamp(0.0, 1.0);
      }
    } else if (n is ScrollEndNotification) {
      // Stopped half-way: finish the move smoothly (open near the top).
      final open = pixels <= _barMax || _bar.value < 0.5;
      _bar.animateTo(open ? 0 : 1, curve: Curves.easeOutCubic);
    }
    return false;
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
    });
    _bar.animateTo(0, curve: Curves.easeOutCubic);
    _fade.forward(from: 0);
    // Library: fetch the latest sets/posts each time it's opened.
    if (index == 2) CollectionScreen.refresh();
  }

  // ---------------- Fade-stack (keeps state like IndexedStack) ----------------
  Widget _buildFadeStack(List<Widget> pages) {
    final bg = Theme.of(context).scaffoldBackgroundColor;

    final order = [
      for (var i = 0; i < pages.length; i++)
        if (i != _currentIndex) i,
      _currentIndex,
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        for (final i in order)
          KeyedSubtree(key: ValueKey(i), child: _buildPage(i, pages[i], bg)),
      ],
    );
  }

  Widget _buildPage(int i, Widget page, Color bg) {
    final isCurrent = i == _currentIndex;
    final isPrevious = i == _previousIndex && _fade.isAnimating;

    return Offstage(
      offstage: !isCurrent && !isPrevious,
      child: TickerMode(
        enabled: isCurrent,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: FadeTransition(
            opacity: isCurrent ? _fadeIn : kAlwaysCompleteAnimation,
            child: RepaintBoundary(
              child: ColoredBox(color: bg, child: page),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topBar = HomeTopNavBar(
      onSearchTap: () {
        AppRoutes.openSearch(context);
        // AppRoutes.replaceWithPremiumWelcome(context, planName: 'plan.title', result: true);
      },
      onProfileTap: () async {
        await AppRoutes.openProfile(context);
        // Notifications may have been read on the Profile page.
        NotificationService.refreshUnread();
      },
    );

    final barHeight =
        topBar.preferredSize.height + MediaQuery.paddingOf(context).top;
    _barMax = barHeight;

    Widget underBar(Widget child) => Padding(
      padding: EdgeInsets.only(top: barHeight),
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: child,
      ),
    );

    final pages = <Widget>[
      // Tab 0: Discover feed. It scrolls under the floating top bar.
      NotificationListener<ScrollNotification>(
        onNotification: _onFeedScroll,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: DiscoverScreen(topInset: barHeight),
        ),
      ),

      // Tab 1: Placeholder (handled by bottom sheet intercept)
      underBar(
        Center(
          child: Text(
            tr('Create Screen'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),

      // Tab 2: Collection
      const SafeArea(bottom: false, child: CollectionScreen()),
    ];

    // No bar on the Library tab.
    final showAppBar = _currentIndex != 2;


    // Back on any other tab goes to Home first; back on Home leaves the app.
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onTabSelected(0);
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: _buildFadeStack(pages)),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !showAppBar,
                // Only this rebuilds while scrolling, not the whole screen.
                child: AnimatedBuilder(
                  animation: _bar,
                  builder: (context, child) {
                    final hidden = _currentIndex == 0 ? _bar.value : 0.0;
                    return Transform.translate(
                      offset: Offset(0, -hidden * barHeight),
                      child: IgnorePointer(
                        ignoring: hidden > 0.98,
                        child: child,
                      ),
                    );
                  },
                  child: AnimatedOpacity(
                    opacity: showAppBar ? 1.0 : 0.0,
                    duration: _fadeDuration,
                    curve: _fadeCurve,
                    // Solid background: the feed scrolls underneath.
                    child: RepaintBoundary(
                      child: ColoredBox(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: topBar,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: HomeBottomNavBar(
          currentIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
        ),
      ),
    );
  }
}
