import 'package:flutter/material.dart';

import 'halqa/halqa_screens.dart';
import 'screens/home_screen.dart';
import 'screens/misc_screens.dart';
import 'screens/mushaf_index_screen.dart';
import 'screens/prayer_screen.dart';
import 'theme.dart';

class IslamiApp extends StatefulWidget {
  const IslamiApp({super.key});

  @override
  State<IslamiApp> createState() => _IslamiAppState();
}

class _IslamiAppState extends State<IslamiApp> {
  bool? _appliedDark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) => MaterialApp(
        title: 'إسلامي',
        debugShowCheckedModeBanner: false,
        theme: Islami.theme(Brightness.light),
        darkTheme: Islami.theme(Brightness.dark),
        themeMode: mode,
        themeAnimationDuration: Duration.zero,
        builder: (context, child) {
          final dark = mode == ThemeMode.dark ||
              (mode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);
          Islami.dark = dark;
          if (_appliedDark != null && _appliedDark != dark) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) rebuildAll(this.context);
            });
          }
          _appliedDark = dark;
          return Directionality(textDirection: TextDirection.rtl, child: child!);
        },
        home: IslamiShell(),
      ),
    );
  }
}

class IslamiShell extends StatefulWidget {
  const IslamiShell({super.key});

  @override
  State<IslamiShell> createState() => _IslamiShellState();
}

class _IslamiShellState extends State<IslamiShell> {
  int _index = 0;
  final _built = <int>{0}; // التبويبات التي فُتحت فعلًا (الباقي لا يُبنى)

  void _select(int i) {
    setState(() { _index = i; _built.add(i); });
  }

  Widget _page(int i) { // يبني التبويب عند أول فتح فقط لتسريع بدء التطبيق
    if (!_built.contains(i)) return const SizedBox.shrink(); // لم يُفتح بعد
    switch (i) {
      case 0: return IslamiHomeScreen(onTab: _select);
      case 1: return MushafIndexScreen();
      case 2: return HalqaScreen();
      case 3: return PrayerScreen();
      default: return MoreScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: [for (var i = 0; i < 5; i++) _page(i)]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        backgroundColor: Islami.paper,
        indicatorColor: Islami.emeraldSoft,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded, color: Islami.emerald), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded, color: Islami.emerald), label: 'المصحف'),
          NavigationDestination(icon: Icon(Icons.groups_2_outlined), selectedIcon: Icon(Icons.groups_2_rounded, color: Islami.emerald), label: 'الحلقة'),
          NavigationDestination(icon: Icon(Icons.mosque_outlined), selectedIcon: Icon(Icons.mosque_rounded, color: Islami.emerald), label: 'الصلاة'),
          NavigationDestination(icon: Icon(Icons.more_horiz_rounded), label: 'المزيد'),
        ],
      ),
    );
  }
}
