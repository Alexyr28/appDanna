import 'package:flutter/material.dart';
import 'constants.dart';
import 'screens/home_screen.dart';
import 'screens/letter_screen.dart';
import 'screens/playlists_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/women_day_screen.dart';
import 'theme/app_motion.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_nav_bar.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppTexts.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Clamp the system font-scale so accessibility text sizing can't
      // break tightly-fit layouts (e.g. the nav bar) on phones that have
      // a large system font size configured.
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final clampedScale = mediaQuery.textScaler.scale(1).clamp(1.0, 1.3);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(clampedScale),
          ),
          child: child!,
        );
      },
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  void _goTo(int index) => setState(() => _currentIndex = index);

  late final List<Widget> _screens = [
    HomeScreen(onNavigate: _goTo),
    const TimelineScreen(),
    const PlaylistsScreen(),
    const LetterScreen(),
    const WomenDayScreen(),
  ];

  static const List<NavBarItemData> _navItems = [
    NavBarItemData(
      icon: Icons.favorite_border_rounded,
      selectedIcon: Icons.favorite_rounded,
      label: AppTexts.navHome,
    ),
    NavBarItemData(
      icon: Icons.photo_library_outlined,
      selectedIcon: Icons.photo_library_rounded,
      label: AppTexts.navTimeline,
    ),
    NavBarItemData(
      icon: Icons.music_note_outlined,
      selectedIcon: Icons.music_note_rounded,
      label: AppTexts.navPlaylists,
    ),
    NavBarItemData(
      icon: Icons.mail_outline_rounded,
      selectedIcon: Icons.mail_rounded,
      label: AppTexts.navLetter,
    ),
    NavBarItemData(
      icon: Icons.local_florist_outlined,
      selectedIcon: Icons.local_florist_rounded,
      label: AppTexts.navWomenDay,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Content scrolls under the translucent nav bar; each screen adds
      // AppSpacing.navBarClearance at the bottom of its scroll view.
      extendBody: true,
      body: AnimatedSwitcher(
        duration: AppMotion.base,
        switchInCurve: AppMotion.curve,
        switchOutCurve: AppMotion.curveOut,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.015),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: AnimatedNavBar(
        items: _navItems,
        currentIndex: _currentIndex,
        onTap: _goTo,
      ),
    );
  }
}
