import 'dart:async';

import 'package:flutter/material.dart';

import '../data/hijri_util.dart'; // أدوات التاريخ الهجري
import '../data/quran_data.dart';
import '../theme.dart';
import '../widgets/islami_pattern.dart'; // طبقة الزخرفة النجمية
import 'adhkar_screen.dart';
import 'hadith_screen.dart';
import 'hijri_calendar_screen.dart'; // شاشة التقويم الهجري
import 'misc_screens.dart';
import 'mushaf_screen.dart' show LastRead;
import 'prayer_screen.dart';
import '../services/adhan_service.dart'; // الأذان التلقائي
import '../services/widget_service.dart'; // تحديث ودجت الشاشة الرئيسية
import 'qibla_screen.dart';

class IslamiHomeScreen extends StatefulWidget {
  const IslamiHomeScreen({super.key, required this.onTab});

  final ValueChanged<int> onTab;

  @override
  State<IslamiHomeScreen> createState() => _IslamiHomeScreenState();
}

class _IslamiHomeScreenState extends State<IslamiHomeScreen> {
  PrayerState? _prayer;
  int _lastPage = 1;
  String _lastSurah = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(Duration(minutes: 1), (_) => _load());
  }

  bool _first = true; // أول تحميل بعد فتح التطبيق
  int _pushedDay = 0; // آخر يوم أرسلنا فيه بيانات الودجت
  Ayah? _verse; // آية اليوم
  String _verseSurah = ''; // اسم سورة آية اليوم

  // آيات قصيرة (سورة، آية) تتبدل يوميًا بالترتيب
  static const _verseRefs = <List<int>>[
    [13, 28], [94, 5], [94, 6], [2, 152], [2, 153], [3, 139], [3, 173], [12, 18], [14, 7], [15, 99],
    [16, 128], [29, 69], [39, 10], [40, 60], [65, 3], [93, 3], [93, 5], [20, 46], [57, 4], [9, 51],
    [10, 62], [11, 115], [33, 3], [48, 4], [64, 11], [4, 28], [2, 286], [55, 13], [47, 7], [51, 56],
  ];

  Ayah? _pickVerse(QuranData d) { // يختار آية اليوم: قصيرة ومختلفة كل يوم
    final day = DateTime.now().difference(DateTime(2024)).inDays; // رقم اليوم
    for (var k = 0; k < _verseRefs.length; k++) { // نجرّب بدءًا من آية اليوم
      final r = _verseRefs[(day + k) % _verseRefs.length]; // المرجع
      final a = d.find(r[0], r[1]); // الآية
      if (a != null && a.text.length <= 110) return a; // قصيرة بما يكفي
    } // نهاية الحلقة
    return null; // لم نجد
  } // نهاية الدالة

  Future<void> _load() async {
    final p = await PrayerController.load();
    final page = await LastRead.get();
    if (!mounted) return;
    setState(() { _prayer = p; _lastPage = page; }); // نعرض المواقيت فورًا
    AdhanService.reschedule(); // نجدول الأذان لأسبوع (مرة في الجلسة)
    if (_first) { // نؤخر قراءة ملف القرآن الكبير حتى يستقر أول إطار
      _first = false;
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
    }
    final data = await QuranData.load();
    final ayat = data.page(page);
    if (!mounted) return;
    final v = _pickVerse(data); // آية اليوم
    setState(() {
      _lastSurah = ayat.isEmpty ? '' : data.surah(ayat.first.surah).name;
      _verse = v;
      _verseSurah = v == null ? '' : data.surah(v.surah).name;
    });
    final today = DateTime.now().day; // اليوم الحالي
    if (_pushedDay != today) { _pushedDay = today; IslamiWidget.push(); } // نحدّث الودجت مرة في اليوم فقط
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    return h < 12 ? 'صباح الخير' : 'مساء الخير';
  }

  String _date() {
    final days = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    final months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    final d = DateTime.now();
    return '${days[d.weekday - 1]}، ${Islami.ar(d.day)} ${months[d.month - 1]}';
  }

  Widget _hijriCard() { // كارت التاريخ الهجري: يتغير عند منتصف الليل ويفتح التقويم عند الضغط
    final h = hijriOf(DateTime.now()); // التاريخ الهجري لليوم الحالي (بدون ربطه بالمغرب)
    return Material( // مادة لتفعيل تأثير الضغط
      color: Islami.sand, // لون الخلفية
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: Islami.line)), // الشكل والإطار
      clipBehavior: Clip.antiAlias, // قص تأثير الضغط على الحواف
      child: InkWell( // منطقة قابلة للضغط
        onTap: () => _push(const HijriCalendarScreen()), // الضغط يفتح شاشة التقويم الهجري
        child: Padding( // هوامش داخلية
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // مقاس الهوامش
          child: Row(children: [ // أيقونة ونص وسهم
            Icon(Icons.nightlight_round, color: Islami.gold, size: 22), // أيقونة الهلال
            const SizedBox(width: 12), // مسافة
            Expanded( // النص يأخذ المساحة المتبقية
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ // سطران
                Text('التاريخ الهجري', style: TextStyle(fontSize: 12, color: Islami.ink3)), // العنوان الصغير
                Text('${Islami.ar(h.hDay)} ${hijriMonthNames[h.hMonth - 1]} ${Islami.ar(h.hYear)} هـ', // اليوم والشهر والسنة بأسماء صحيحة
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Islami.ink)), // نمط النص
              ]), // نهاية العمود
            ), // نهاية Expanded
            Icon(Icons.calendar_month_rounded, color: Islami.ink3, size: 20), // أيقونة تدل على التقويم
          ]), // نهاية الصف
        ), // نهاية الهوامش
      ), // نهاية InkWell
    ); // نهاية Material
  } // نهاية الدالة

  void _push(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) => _load());

  @override
  Widget build(BuildContext context) {
    final next = _prayer?.day.next;
    final done = _prayer?.day.entries.where((e) => e.nameAr != 'الشروق' && e.time.isBefore(DateTime.now())).length ?? 0;
    return Stack(children: [ // طبقات: الزخرفة خلف المحتوى
      Positioned.fill(child: IslamiPattern()), // الزخرفة النجمية الخافتة
      SafeArea(
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_date(), style: TextStyle(fontSize: 13, color: Islami.ink3)),
                Text(_greeting(), style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
              ]),
            ),
            Text('إسلامي', style: TextStyle(fontFamily: Islami.naskh, fontSize: 26, color: Islami.emerald, fontWeight: FontWeight.w700)),
          ]),
          SizedBox(height: 14),
          InkWell(
            onTap: () => widget.onTab(3),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: Islami.emerald, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Icon(Icons.wb_sunny_outlined, color: Islami.goldSoft),
                SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('الصلاة الجاية', style: TextStyle(fontSize: 12, color: Islami.onEmeraldMuted)),
                  Text(next?.nameAr ?? '—', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                ]),
                Spacer(),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(next == null ? '' : formatTime(next.time),
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
                  Text(_prayer?.day.remaining == null ? '' : formatRemaining(_prayer!.day.remaining!),
                      style: TextStyle(fontSize: 12, color: Islami.goldSoft)),
                ]),
              ]),
            ),
          ),
          SizedBox(height: 10),
          _hijriCard(),
          SizedBox(height: 18),
          Text('الأقسام', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: _BigTile(
                icon: Icons.menu_book_rounded,
                title: 'المصحف',
                subtitle: _lastSurah.isEmpty ? (_lastPage > 1 ? 'تابع القراءة' : 'ابدأ القراءة') : 'آخر قراءة: $_lastSurah ${Islami.ar(_lastPage)}',
                onTap: () => widget.onTab(1),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _BigTile(icon: Icons.groups_2_outlined, title: 'الحلقة', subtitle: 'ختمة جماعية', onTap: () => widget.onTab(2)),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _BigTile(
                icon: Icons.mosque_outlined,
                title: 'الصلاة',
                subtitle: 'صليت ${Islami.ar(done)} من ٥',
                onTap: () => widget.onTab(3),
              ),
            ),
          ]),
          SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _SmallTile(icon: Icons.article_outlined, label: 'الحديث', onTap: () => _push(HadithScreen())),
            _SmallTile(icon: Icons.wb_twilight_rounded, label: 'الأذكار', onTap: () => _push(AdhkarScreen())),
            _SmallTile(icon: Icons.explore_outlined, label: 'القبلة', onTap: () => _push(QiblaScreen())),
            _SmallTile(icon: Icons.radio_button_checked_rounded, label: 'التسبيح', onTap: () => _push(TasbeehScreen())),
          ]),
          SizedBox(height: 18),
          Divider(),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_verse?.text ?? 'أَلَا بِذِكۡرِ ٱللَّهِ تَطۡمَئِنُّ ٱلۡقُلُوبُ',
                  style: TextStyle(fontFamily: Islami.quran, fontSize: 22, height: 2, color: Islami.quranInk)),
              Text(_verse == null ? 'آية اليوم · الرعد ٢٨' : 'آية اليوم · $_verseSurah ${Islami.ar(_verse!.number)}', style: TextStyle(fontSize: 12, color: Islami.ink3)),
            ]),
          ),
        ],
      ),
    ), // نهاية SafeArea
    ]); // نهاية الطبقات
  }
}

class _BigTile extends StatelessWidget {
  const _BigTile({required this.icon, required this.title, required this.subtitle, required this.onTap, this.dark = false});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dark ? Islami.emerald : Islami.sand,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 116,
          padding: EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: dark ? Colors.white : Islami.gold, size: 26),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: dark ? Colors.white : Islami.ink)),
              Text(subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: dark ? Islami.onEmeraldMuted : Islami.ink3)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _SmallTile extends StatelessWidget {
  const _SmallTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Islami.paper,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Islami.line),
            ),
            child: Icon(icon, color: Islami.gold),
          ),
          SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 12, color: Islami.ink2)),
        ]),
      ),
    );
  }
}
