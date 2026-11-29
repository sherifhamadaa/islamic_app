import 'package:flutter/material.dart';

import '../theme.dart';
import 'adhkar_screen.dart';
import 'hadith_screen.dart';
import 'qibla_screen.dart';
import 'tasbeeh_screen.dart'; // شاشة السبحة الجديدة

export 'tasbeeh_screen.dart'; // نعيد تصديرها ليبقى TasbeehScreen متاحًا لمن يستورد هذا الملف

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, Widget page) => ListTile(
          leading: Icon(icon, color: Islami.gold),
          title: Text(label),
          trailing: Icon(Icons.chevron_left_rounded, color: Islami.muted),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        );
    return Scaffold(
      appBar: AppBar(title: Text('المزيد')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, 8, 4, 6),
            child: Text('العبادات', style: TextStyle(color: Islami.ink3, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          Card2(
            padding: EdgeInsets.zero,
            child: Column(children: [
              item(Icons.wb_twilight_rounded, 'الأذكار والأدعية', AdhkarScreen()),
              item(Icons.article_outlined, 'الحديث', HadithScreen()),
              item(Icons.explore_outlined, 'القبلة', QiblaScreen()),
              item(Icons.radio_button_checked_rounded, 'التسبيح', TasbeehScreen()),
            ]),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(4, 18, 4, 6),
            child: Text('المظهر', style: TextStyle(color: Islami.ink3, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.mode,
            builder: (context, mode, _) => SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: Islami.emerald,
                selectedForegroundColor: Colors.white,
                foregroundColor: Islami.ink2,
                backgroundColor: Islami.paper,
                side: BorderSide(color: Islami.line),
              ),
              segments: [
                ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_rounded), label: Text('تلقائي')),
                ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_rounded), label: Text('فاتح')),
                ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_rounded), label: Text('ليلي')),
              ],
              selected: {mode},
              onSelectionChanged: (v) => ThemeController.set(v.first),
            ),
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(color: Islami.emerald, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('إسلامي مجاني وبدون إعلانات', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text('مفيش إعلانات ولا اشتراكات ولا بيع لبياناتك', style: TextStyle(color: Islami.onEmeraldMuted, fontSize: 12)),
            ]),
          ),
          SizedBox(height: 16),
          Text(
            'نص المصحف وخطه: مجمع الملك فهد لطباعة المصحف الشريف · التجويد: Quran.com و cpfair/quran-tajweed · الحديث: hadith-api و sunnah.com · الأذكار: حصن المسلم',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Islami.ink3, height: 1.7),
          ),
        ],
      ),
    );
  }
}
