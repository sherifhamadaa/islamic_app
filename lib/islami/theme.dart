import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Islami {
  static bool dark = false;

  static Color _c(int light, int night) => Color(dark ? night : light);

  static Color get emerald => _c(0xFF173F35, 0xFF2F7A62);
  static Color get emeraldDeep => _c(0xFF0F2E26, 0xFF1B4A3D);
  static Color get emeraldSoft => _c(0xFFE6EDE8, 0xFF1E2E28);
  static Color get ivory => _c(0xFFF7F3EA, 0xFF111513);
  static Color get paper => _c(0xFFFFFDF8, 0xFF1A1F1C);
  static Color get mushafPaper => _c(0xFFFCF8EE, 0xFF1C1E19);
  static Color get mushafEdge => _c(0xFFE8DFC8, 0xFF2E2F27);
  static Color get mushafMuted => _c(0xFF7A6A45, 0xFFB3A27A);
  static Color get surahHeader => _c(0xFFF5EEDC, 0xFF26261F);
  static Color get quranInk => _c(0xFF2B2A22, 0xFFEAE4D3);
  static Color get sand => _c(0xFFEFE8D8, 0xFF232A26);
  static Color get gold => _c(0xFF866A33, 0xFFCDAE6A);
  static Color get goldSoft => _c(0xFFD9C79C, 0xFFD9C79C);
  static Color get ink => _c(0xFF24292A, 0xFFECE8DD);
  static Color get ink2 => _c(0xFF43483F, 0xFFC8C4B8);
  static Color get ink3 => _c(0xFF6B6C63, 0xFF9C998E);
  static Color get line => _c(0xFFE5DFD0, 0xFF2C3430);
  static Color get muted => _c(0xFFCFC7B3, 0xFF4A514C);
  static const onEmeraldMuted = Color(0xFFC3D3CA);
  static const success = Color(0xFF1E8C4E);

  static const ui = 'IBMPlexSansArabic';
  static const quran = 'KFGQPCHafs';
  static const naskh = 'Amiri';

  static const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  static String ar(Object n) => n.toString().split('').map((c) {
        final d = int.tryParse(c);
        return d == null ? c : arabicDigits[d];
      }).join();

  static ThemeData theme(Brightness brightness) {
    final saved = dark;
    dark = brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: ui,
      scaffoldBackgroundColor: ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF173F35),
        brightness: brightness,
        primary: emerald,
        surface: ivory,
      ),
    );
    final result = base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: ui, fontSize: 17, fontWeight: FontWeight.w700, color: ink),
      ),
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink, fontFamily: ui),
      dividerColor: line,
      listTileTheme: ListTileThemeData(textColor: ink, iconColor: gold),
    );
    dark = saved;
    return result;
  }
}

class ThemeController {
  static const _key = 'islami_theme_mode';
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.system);

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    mode.value = ThemeMode.values[p.getInt(_key) ?? ThemeMode.system.index];
  }

  static Future<void> set(ThemeMode m) async {
    mode.value = m;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_key, m.index);
  }
}

void rebuildAll(BuildContext context) {
  void visit(Element e) {
    e.markNeedsBuild();
    e.visitChildren(visit);
  }

  (context as Element).visitChildren(visit);
}

class Card2 extends StatelessWidget {
  const Card2({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap, this.color});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? Islami.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Islami.line)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}
