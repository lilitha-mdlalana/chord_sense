import 'package:flutter/material.dart';
import 'package:chord_sense/screens/find_screen.dart';
import 'package:chord_sense/screens/progressions_screen.dart';
import 'package:chord_sense/screens/saved_screen.dart';
import 'package:chord_sense/screens/today_screen.dart';
import 'package:chord_sense/theme/stage.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _screens = [TodayScreen(), FindScreen(), ProgressionsScreen(), SavedScreen()];

  static const _dest = [
    (Icons.today_outlined, Icons.today_rounded, 'Today'),
    (Icons.search_rounded, Icons.manage_search_rounded, 'Find'),
    (Icons.queue_music_outlined, Icons.queue_music_rounded, 'Progressions'),
    (Icons.bookmarks_outlined, Icons.bookmarks_rounded, 'Saved'),
  ];

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(index: _index, children: _screens);
    void go(int i) => setState(() => _index = i);

    // Expanded width (tablets, landscape): navigation rail on the left.
    if (MediaQuery.sizeOf(context).width >= 840) {
      final s = Stage.of(context);
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: s.floorRaised,
              selectedIndex: _index,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              groupAlignment: -.85,
              indicatorColor: s.tape,
              selectedIconTheme: IconThemeData(color: s.onTape),
              unselectedIconTheme: IconThemeData(color: s.onFloorMuted),
              selectedLabelTextStyle: hand(13, weight: 700, color: s.onFloor),
              unselectedLabelTextStyle: hand(13, weight: 500, color: s.onFloorMuted),
              destinations: [
                for (final (icon, sel, label) in _dest)
                  NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(sel), label: Text(label)),
              ],
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    // Nav labels cap at 115% text so 'Progressions' stays on one line in a
    // quarter of a phone width; the screens themselves scale fully.
    return Scaffold(
      body: body,
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: go,
        destinations: [
          for (final (icon, sel, label) in _dest)
            NavigationDestination(icon: Icon(icon), selectedIcon: Icon(sel), label: label),
        ],
        ),
      ),
    );
  }
}
