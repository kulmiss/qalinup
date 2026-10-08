import 'package:flutter/material.dart';

import '../../Utils/app_routes.dart';
import '../../services/app_open_ad_manager.dart';
import '../../services/deep_link_service.dart';
import '../../services/notification_service.dart';
import '../../services/push_service.dart';
import '../../widgets/home_top_nav_bar.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/home_bottom_nav_bar.dart';
import '../study/collection_screen.dart';
import 'discover_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _currentIndex = 0;
  int _previousIndex = 0;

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

    // Open a shared link that arrived during startup/login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService.markReady();
      // App open ad on start, if one already loaded (free users).
      AppOpenAdManager.showIfReady();
    });

    _fade =
        AnimationController(vsync: this, duration: _fadeDuration, value: 1.0)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) setState(() {});
          });

    _fadeIn = CurvedAnimation(parent: _fade, curve: _fadeCurve);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    super.dispose();
  }

  /// Back in the app: someone may have liked your post meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.refreshUnread();
    }
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
    });
    _fade.forward(from: 0);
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
      },
      onProfileTap: () async {
        await AppRoutes.openProfile(context);
        // Notifications may have been read on the Profile page.
        NotificationService.refreshUnread();
      },
    );

    final barHeight =
        topBar.preferredSize.height + MediaQuery.paddingOf(context).top;

    Widget underBar(Widget child) => Padding(
      padding: EdgeInsets.only(top: barHeight),
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: child,
      ),
    );

    final pages = <Widget>[
      // Tab 0: Discover feed (other users' public posts + sets)
      underBar(const DiscoverScreen()),

      // Tab 1: Placeholder (handled by bottom sheet intercept)
      underBar(
        const Center(
          child: Text(
            'Create Screen',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),

      // Tab 2: Collection
      const SafeArea(bottom: false, child: CollectionScreen()),
    ];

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
                child: AnimatedOpacity(
                  opacity: showAppBar ? 1.0 : 0.0,
                  duration: _fadeDuration,
                  curve: _fadeCurve,
                  child: RepaintBoundary(child: topBar),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Banner above the tabs (free users only).
            const BannerAdBox(),
            HomeBottomNavBar(
              currentIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
            ),
          ],
        ),
      ),
    );
  }
}
