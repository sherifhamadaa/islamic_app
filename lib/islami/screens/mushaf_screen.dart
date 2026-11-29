import 'package:flutter/gestures.dart'; // TapGestureRecognizer للضغط على الآية
import 'package:flutter/material.dart'; // أدوات واجهة فلاتر
import 'package:flutter/services.dart'; // نسخ نص التفسير للحافظة
import 'package:shared_preferences/shared_preferences.dart'; // حفظ آخر صفحة وحجم الخط

import '../data/quran_data.dart'; // بيانات المصحف
import '../data/tafsir_data.dart'; // بيانات التفسير الميسر
import '../theme.dart'; // ألوان التطبيق

const Map<String, Color> _tajweedLight = {
  'madda_necessary': Color(0xFFB5121B),
  'madda_obligatory': Color(0xFFD7262E),
  'madda_munfasil': Color(0xFFE87A1E),
  'madda_permissible': Color(0xFFE87A1E),
  'madda_normal': Color(0xFFC98A2B),
  'ghunnah': Color(0xFF1E8C4E),
  'idgham_ghunnah': Color(0xFF1E8C4E),
  'idgham_shafawi': Color(0xFF1E8C4E),
  'ikhafa': Color(0xFF2F9E6A),
  'ikhafa_shafawi': Color(0xFF2F9E6A),
  'iqlab': Color(0xFF2F9E6A),
  'idgham_wo_ghunnah': Color(0xFF8A8A82),
  'idgham_mutajanisayn': Color(0xFF8A8A82),
  'idgham_mutaqaribayn': Color(0xFF8A8A82),
  'qalaqah': Color(0xFF2662B0),
  'ham_wasl': Color(0xFFA3A39A),
  'slnt': Color(0xFFA3A39A),
  'laam_shamsiyah': Color(0xFFA3A39A),
};

const Map<String, Color> _tajweedDark = {
  'madda_necessary': Color(0xFFFF6B6B),
  'madda_obligatory': Color(0xFFFF7F6E),
  'madda_munfasil': Color(0xFFF5A04A),
  'madda_permissible': Color(0xFFF5A04A),
  'madda_normal': Color(0xFFE0B25C),
  'ghunnah': Color(0xFF52C483),
  'idgham_ghunnah': Color(0xFF52C483),
  'idgham_shafawi': Color(0xFF52C483),
  'ikhafa': Color(0xFF6BD3A0),
  'ikhafa_shafawi': Color(0xFF6BD3A0),
  'iqlab': Color(0xFF6BD3A0),
  'idgham_wo_ghunnah': Color(0xFF8E8C84),
  'idgham_mutajanisayn': Color(0xFF8E8C84),
  'idgham_mutaqaribayn': Color(0xFF8E8C84),
  'qalaqah': Color(0xFF6FA8F2),
  'ham_wasl': Color(0xFF77766E),
  'slnt': Color(0xFF77766E),
  'laam_shamsiyah': Color(0xFF77766E),
};

Map<String, Color> get tajweedColors => Islami.dark ? _tajweedDark : _tajweedLight;

Color get jalalahColor => Islami.dark ? const Color(0xFFFF6B5E) : const Color(0xFFB0302A);

class LastRead {
  static const _key = 'islami_last_page';

  static Future<int> get() async => (await SharedPreferences.getInstance()).getInt(_key) ?? 1;

  static Future<void> set(int page) async => (await SharedPreferences.getInstance()).setInt(_key, page);
}

List<InlineSpan> ayahSpans(Ayah a, {required bool tajweed, GestureRecognizer? recognizer, bool selected = false}) { // يبني نص الآية ملونًا وقابلًا للضغط
  final colors = List<Color?>.filled(a.text.length, null); // لون كل حرف (فارغ = اللون الافتراضي)
  if (tajweed) { // إذا كانت ألوان التجويد مفعلة
    final marks = [...a.tajweed]..sort((x, y) => (y.end - y.start).compareTo(x.end - x.start)); // نرتب العلامات من الأطول للأقصر
    for (final m in marks) { // نمر على كل علامة
      final c = tajweedColors[m.rule]; // لون الحكم
      if (c == null) continue; // حكم بلا لون نتجاهله
      for (var i = m.start; i < m.end && i < colors.length; i++) { // نلوّن حروف العلامة
        colors[i] = c; // نضع اللون
      } // نهاية تلوين الحروف
    } // نهاية العلامات
  } // نهاية شرط التجويد
  for (final j in a.jalalah) { // لفظ الجلالة له لون خاص دائمًا
    for (var i = j[0]; i < j[1] && i < colors.length; i++) { // نمر على حروفه
      colors[i] = jalalahColor; // نلوّنها
    } // نهاية الحروف
  } // نهاية لفظ الجلالة
  final bg = selected ? Islami.gold.withValues(alpha: 0.25) : null; // خلفية تظليل الآية المحددة
  final spans = <InlineSpan>[]; // قائمة المقاطع الناتجة
  var start = 0; // بداية المقطع الحالي
  for (var i = 1; i <= a.text.length; i++) { // نجمع الحروف المتجاورة ذات اللون الواحد
    if (i == a.text.length || colors[i] != colors[start]) { // انتهى المقطع الحالي
      spans.add(TextSpan( // نضيف مقطعًا
        text: a.text.substring(start, i), // نص المقطع
        recognizer: recognizer, // الضغط يفتح التفسير
        style: colors[start] == null && bg == null ? null : TextStyle(color: colors[start], backgroundColor: bg), // اللون والتظليل
      )); // نهاية المقطع
      start = i; // نبدأ مقطعًا جديدًا
    } // نهاية الشرط
  } // نهاية الحلقة
  spans.add(TextSpan(text: ' ۝${Islami.ar(a.number)} ', recognizer: recognizer, style: TextStyle(color: Islami.gold, backgroundColor: bg))); // علامة نهاية الآية
  return spans; // نرجع المقاطع
} // نهاية الدالة

List<InlineSpan> basmalaSpans(String text) {
  final name = 'ٱللَّهِ';
  final i = text.indexOf(name);
  if (i < 0) return [TextSpan(text: text)];
  return [
    TextSpan(text: text.substring(0, i)),
    TextSpan(text: name, style: TextStyle(color: jalalahColor)),
    TextSpan(text: text.substring(i + name.length)),
  ];
}

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key, this.initialPage});

  final int? initialPage;

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  QuranData? _data;
  PageController? _controller;
  int _page = 1;
  double _fontSize = 19; // حجم خط المصحف الحالي
  double _baseFont = 19; // حجم الخط لحظة بداية القرص بالأصابع
  final Map<int, Offset> _pts = {}; // مواضع الأصابع الملامسة للشاشة الآن
  double _startDist = 0; // المسافة بين الإصبعين لحظة بداية القرص
  bool _pinching = false; // هل المستخدم يقرص الآن
  static const _fontKey = 'islami_mushaf_font'; // مفتاح حفظ حجم الخط
  bool _tajweed = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final data = await QuranData.load();
    final page = widget.initialPage ?? await LastRead.get();
    final savedFont = (await SharedPreferences.getInstance()).getDouble(_fontKey); // حجم الخط المحفوظ سابقًا
    if (!mounted) return;
    setState(() {
      if (savedFont != null) _fontSize = savedFont; // نستخدم الحجم المحفوظ
      _data = data;
      _page = page;
      _controller = PageController(initialPage: page - 1);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _saveFont() async => (await SharedPreferences.getInstance()).setDouble(_fontKey, _fontSize); // نحفظ حجم الخط

  double _dist() { // المسافة بين أول إصبعين
    final v = _pts.values.toList(); // مواضع الأصابع
    return (v[0] - v[1]).distance; // المسافة الإقليدية
  } // نهاية الدالة

  void _down(PointerDownEvent e) { // لمس إصبع جديد
    _pts[e.pointer] = e.position; // نسجل موضعه
    if (_pts.length == 2) { // أصبح إصبعان
      _startDist = _dist(); // نحفظ المسافة الابتدائية
      _baseFont = _fontSize; // ونحفظ الحجم الحالي
      setState(() => _pinching = true); // نوقف تقليب الصفحات أثناء القرص
    } // نهاية الشرط
  } // نهاية الدالة

  void _move(PointerMoveEvent e) { // حركة إصبع
    if (!_pts.containsKey(e.pointer)) return; // نتجاهل إصبعًا غير مسجل
    _pts[e.pointer] = e.position; // نحدّث موضعه
    if (_pinching && _pts.length >= 2 && _startDist > 0) { // أثناء القرص
      setState(() => _fontSize = (_baseFont * _dist() / _startDist).clamp(14.0, 40.0)); // الحجم يتناسب مع المسافة
    } // نهاية الشرط
  } // نهاية الدالة

  void _up(PointerEvent e) { // رفع إصبع أو إلغاء اللمس
    _pts.remove(e.pointer); // نحذف الإصبع
    if (_pinching && _pts.length < 2) { // انتهى القرص
      _saveFont(); // نحفظ الحجم
      setState(() => _pinching = false); // نعيد تقليب الصفحات
    } // نهاية الشرط
  } // نهاية الدالة

  void _zoom(double delta) { // أزرار + و − للتكبير والتصغير
    setState(() => _fontSize = (_fontSize + delta).clamp(14, 40).toDouble()); // نغيّر الحجم ضمن الحدود
    _saveFont(); // ونحفظه
  } // نهاية الدالة

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      return Scaffold(body: Center(child: CircularProgressIndicator(color: Islami.emerald)));
    }
    final first = data.page(_page).isNotEmpty ? data.page(_page).first : null;
    final surahName = first == null ? '' : data.surah(first.surah).name;
    return Scaffold(
      backgroundColor: Islami.ivory,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'رجوع',
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Islami.ink2),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text('سورة $surahName', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        Text('الجزء ${Islami.ar(data.juzOfPage(_page))} · صفحة ${Islami.ar(_page)}',
                            style: TextStyle(fontSize: 12, color: Islami.ink3)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'الفهرس',
                    onPressed: () async {
                      final p = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => SurahIndexScreen(data: data)));
                      if (p != null) _controller?.jumpToPage(p - 1);
                    },
                    icon: Icon(Icons.format_list_bulleted_rounded, color: Islami.ink2),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Listener( // يلتقط اللمس الخام فيعمل القرص من أي مكان
                onPointerDown: _down, // إصبع نزل
                onPointerMove: _move, // إصبع تحرك
                onPointerUp: _up, // إصبع ارتفع
                onPointerCancel: _up, // إلغاء اللمس
                child: PageView.builder(
                controller: _controller,
                physics: _pinching ? const NeverScrollableScrollPhysics() : null, // نمنع التقليب أثناء القرص
                itemCount: QuranData.pageCount,
                onPageChanged: (i) {
                  setState(() => _page = i + 1);
                  LastRead.set(i + 1);
                },
                itemBuilder: (context, i) => _MushafPage(
                  data: data,
                  page: i + 1,
                  fontSize: _fontSize,
                  tajweed: _tajweed,
                ),
              ),
              ), // نهاية Listener
            ),
            if (_tajweed) _Legend(),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Islami.paper,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Islami.line),
                    ),
                    child: Row(
                      children: [
                        IconButton(tooltip: 'تصغير', onPressed: () => _zoom(-2), icon: Icon(Icons.remove, color: Islami.emerald)),
                        Text('${Islami.ar((_fontSize / 19 * 100).round())}٪',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Islami.ink2)),
                        IconButton(tooltip: 'تكبير', onPressed: () => _zoom(2), icon: Icon(Icons.add, color: Islami.emerald)),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => setState(() => _tajweed = !_tajweed),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(0, 48),
                      side: BorderSide(color: Islami.line),
                      backgroundColor: Islami.paper,
                      foregroundColor: _tajweed ? Islami.emerald : Islami.ink3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(_tajweed ? 'ألوان التجويد' : 'بدون تجويد'),
                  ),
                  const SizedBox(width: 10), // مسافة
                  Expanded(child: Text('اضغط على أي آية لعرض تفسيرها', style: TextStyle(fontSize: 11.5, color: Islami.ink3))), // تلميح التفسير
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MushafPage extends StatefulWidget { // صفحة مصحف واحدة (حالة لأنها تدير ضغط الآيات)
  const _MushafPage({required this.data, required this.page, required this.fontSize, required this.tajweed}); // منشئ الصفحة

  final QuranData data; // بيانات المصحف
  final int page; // رقم الصفحة
  final double fontSize; // حجم الخط
  final bool tajweed; // هل ألوان التجويد مفعلة

  @override // إنشاء الحالة
  State<_MushafPage> createState() => _MushafPageState(); // ننشئ الحالة
} // نهاية الكلاس

class _MushafPageState extends State<_MushafPage> { // حالة الصفحة
  final Map<int, TapGestureRecognizer> _recognizers = {}; // مستشعرات الضغط لكل آية (تُنشأ مرة وتُحرر في النهاية)
  Ayah? _selected; // الآية المضغوطة حاليًا (مظللة)

  TapGestureRecognizer _recognizerFor(Ayah a) => _recognizers.putIfAbsent( // نجلب أو ننشئ مستشعر ضغط للآية
        a.surah * 1000 + a.number, // مفتاح فريد: رقم السورة × ١٠٠٠ + رقم الآية
        () => TapGestureRecognizer()..onTap = () => _openTafsir(a), // الضغط يفتح التفسير
      ); // نهاية الدالة

  Future<void> _openTafsir(Ayah a) async { // يفتح ورقة التفسير للآية
    setState(() => _selected = a); // نظلل الآية
    await showModalBottomSheet<void>( // نعرض الورقة السفلية وننتظر إغلاقها
      context: context, // السياق
      isScrollControlled: true, // تسمح بارتفاع كبير
      backgroundColor: Islami.paper, // لون الخلفية
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))), // حواف علوية مدورة
      builder: (_) => _TafsirSheet(ayah: a, surahName: widget.data.surah(a.surah).name), // محتوى الورقة
    ); // نهاية العرض
    if (mounted) setState(() => _selected = null); // بعد الإغلاق نزيل التظليل
  } // نهاية الدالة

  @override // تحرير الموارد
  void dispose() { // عند إغلاق الصفحة
    for (final r in _recognizers.values) { // لكل مستشعر
      r.dispose(); // نحرره لتجنب تسرب الذاكرة
    } // نهاية الحلقة
    super.dispose(); // تنفيذ الأب
  } // نهاية الدالة

  @override // البناء
  Widget build(BuildContext context) { // نبني الصفحة
    final data = widget.data; // اختصار لبيانات المصحف
    final page = widget.page; // اختصار لرقم الصفحة
    final fontSize = widget.fontSize; // اختصار لحجم الخط
    final ayat = data.page(page); // آيات هذه الصفحة
    final blocks = <Widget>[]; // عناصر الصفحة العمودية
    var paragraph = <InlineSpan>[]; // الفقرة الجارية من الآيات

    void flush() { // تحوّل الفقرة الجارية إلى نص في الصفحة
      if (paragraph.isEmpty) return; // لا شيء لإضافته
      blocks.add(Text.rich( // نص غني بالآيات
        TextSpan(children: paragraph), // مقاطع الآيات
        textAlign: TextAlign.justify, // ضبط الأسطر على الجانبين
        textDirection: TextDirection.rtl, // اتجاه عربي
        style: TextStyle(fontFamily: Islami.quran, fontSize: fontSize, height: 2.0, color: Islami.quranInk), // خط المصحف
      )); // نهاية النص
      paragraph = []; // نبدأ فقرة جديدة
    } // نهاية الدالة

    for (final a in ayat) { // نمر على آيات الصفحة
      if (a.number == 1) { // بداية سورة جديدة
        flush(); // ننهي الفقرة السابقة
        final s = data.surah(a.surah); // بيانات السورة
        blocks.add(_SurahHeader(name: s.name)); // ترويسة اسم السورة
        if (s.basmala != null) { // إن كانت لها بسملة منفصلة
          blocks.add(Padding( // مسافة تحت البسملة
            padding: const EdgeInsets.only(bottom: 4), // مسافة سفلية
            child: Text.rich( // نص البسملة
              TextSpan(children: basmalaSpans(s.basmala!)), // مقاطع البسملة
              textAlign: TextAlign.center, // توسيط
              style: TextStyle(fontFamily: Islami.quran, fontSize: fontSize + 1, height: 2.0, color: Islami.quranInk), // خط المصحف
            ), // نهاية النص
          )); // نهاية الحشوة
        } // نهاية شرط البسملة
      } // نهاية شرط بداية السورة
      paragraph.addAll(ayahSpans(a, tajweed: widget.tajweed, recognizer: _recognizerFor(a), selected: identical(a, _selected))); // نضيف الآية قابلة للضغط
    } // نهاية الحلقة
    flush(); // ننهي آخر فقرة

    final first = ayat.isNotEmpty ? ayat.first : null; // أول آية في الصفحة
    final last = ayat.isNotEmpty ? ayat.last : null; // آخر آية في الصفحة
    return Padding( // هوامش جانبية للصفحة
      padding: const EdgeInsets.symmetric(horizontal: 12), // هامش أفقي
      child: Container( // ورقة المصحف
        decoration: BoxDecoration( // شكل الورقة
          color: Islami.mushafPaper, // لون الورق
          borderRadius: BorderRadius.circular(18), // حواف دائرية
          border: Border.all(color: Islami.mushafEdge), // إطار
          boxShadow: const [BoxShadow(color: Color(0x14463714), blurRadius: 18, offset: Offset(0, 8))], // ظل ناعم
        ), // نهاية الشكل
        child: Column( // ترويسة ومحتوى وتذييل
          children: [ // العناصر
            Padding( // الترويسة
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 4), // هوامش
              child: Row( // اسم السورة والجزء
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // أحدهما يمينًا والآخر يسارًا
                children: [ // العناصر
                  Text(first == null ? '' : data.surah(first.surah).name, // اسم السورة
                      style: TextStyle(fontFamily: Islami.naskh, fontSize: 14, color: Islami.mushafMuted)), // نمطه
                  Text('الجزء ${Islami.ar(data.juzOfPage(page))}', // رقم الجزء
                      style: TextStyle(fontFamily: Islami.naskh, fontSize: 14, color: Islami.mushafMuted)), // نمطه
                ], // نهاية العناصر
              ), // نهاية الصف
            ), // نهاية الترويسة
            Expanded( // نص الصفحة يتمدد
              child: SingleChildScrollView( // يتمرر عموديًا لو كبّر المستخدم الخط
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10), // هوامش
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks), // الكتل
              ), // نهاية التمرير
            ), // نهاية Expanded
            Container( // التذييل
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 10), // هوامش
              decoration: BoxDecoration(border: Border(top: BorderSide(color: Islami.mushafEdge))), // خط علوي
              child: Row( // نوع السورة ورقم الصفحة والآيات
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // توزيع
                children: [ // العناصر
                  Text(first == null ? '' : (data.surah(first.surah).revelation == 'makkah' ? 'مكية' : 'مدنية'), // مكية أو مدنية
                      style: TextStyle(fontSize: 12, color: Islami.mushafMuted)), // نمطها
                  Text(Islami.ar(page), style: TextStyle(fontFamily: Islami.naskh, fontSize: 16, color: Islami.quranInk)), // رقم الصفحة
                  Text(first == null || last == null ? '' : 'آيات ${Islami.ar(first.number)} – ${Islami.ar(last.number)}', // نطاق الآيات
                      style: TextStyle(fontSize: 12, color: Islami.mushafMuted)), // نمطه
                ], // نهاية العناصر
              ), // نهاية الصف
            ), // نهاية التذييل
          ], // نهاية العناصر
        ), // نهاية العمود
      ), // نهاية الورقة
    ); // نهاية الهوامش
  } // نهاية البناء
} // نهاية حالة الصفحة

class _TafsirSheet extends StatelessWidget { // ورقة تعرض تفسير آية
  const _TafsirSheet({required this.ayah, required this.surahName}); // منشئ الورقة

  final Ayah ayah; // الآية المطلوب تفسيرها
  final String surahName; // اسم سورتها

  @override // البناء
  Widget build(BuildContext context) { // نبني الورقة
    final maxHeight = MediaQuery.of(context).size.height * 0.75; // أقصى ارتفاع ٧٥٪ من الشاشة
    return ConstrainedBox( // نحدد الارتفاع الأقصى
      constraints: BoxConstraints(maxHeight: maxHeight), // الحد الأقصى
      child: FutureBuilder<TafsirData>( // ننتظر تحميل التفسير
        future: TafsirData.load(), // التحميل
        builder: (context, snap) { // البناء حسب الحالة
          final tafsir = snap.data; // بيانات التفسير بعد التحميل
          final text = tafsir?.textFor(ayah.surah, ayah.number); // نص تفسير الآية
          return SingleChildScrollView( // يتمرر لو النص طويل
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 28), // هوامش
            child: Column( // ترتيب عمودي
              mainAxisSize: MainAxisSize.min, // بحجم المحتوى
              crossAxisAlignment: CrossAxisAlignment.stretch, // عرض كامل
              children: [ // العناصر
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Islami.line, borderRadius: BorderRadius.circular(2)))), // مقبض السحب
                const SizedBox(height: 14), // مسافة
                Text('تفسير الآية ${Islami.ar(ayah.number)} · سورة $surahName', // عنوان الورقة
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Islami.emerald)), // نمطه
                const SizedBox(height: 10), // مسافة
                Text(ayah.text, // نص الآية
                    textAlign: TextAlign.center, // توسيط
                    textDirection: TextDirection.rtl, // اتجاه عربي
                    style: TextStyle(fontFamily: Islami.quran, fontSize: 21, height: 2, color: Islami.quranInk)), // خط المصحف
                Divider(color: Islami.line, height: 28), // خط فاصل
                if (tafsir == null) // أثناء التحميل
                  Padding(padding: const EdgeInsets.all(20), child: Center(child: CircularProgressIndicator(color: Islami.emerald))) // مؤشر تحميل
                else // بعد التحميل
                  SelectableText(text ?? 'لا يوجد تفسير لهذه الآية', // نص التفسير قابل للتحديد
                      textDirection: TextDirection.rtl, // اتجاه عربي
                      style: TextStyle(fontSize: 16.5, height: 1.95, color: Islami.ink)), // نمط النص
                const SizedBox(height: 16), // مسافة
                Row(children: [ // سطر المصدر وزر النسخ
                  Text(tafsir?.title ?? '', style: TextStyle(fontSize: 12, color: Islami.ink3)), // اسم التفسير
                  const Spacer(), // مسافة مرنة
                  if (text != null) // زر النسخ يظهر عند وجود نص
                    TextButton.icon( // زر نسخ
                      onPressed: () { // عند الضغط
                        Clipboard.setData(ClipboardData(text: '${ayah.text}\n\n$text')); // ننسخ الآية والتفسير
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ التفسير'))); // رسالة تأكيد
                      }, // نهاية الضغط
                      icon: const Icon(Icons.copy_rounded, size: 18), // أيقونة النسخ
                      label: const Text('نسخ'), // نص الزر
                    ), // نهاية الزر
                ]), // نهاية الصف
              ], // نهاية العناصر
            ), // نهاية العمود
          ); // نهاية التمرير
        }, // نهاية البناء
      ), // نهاية FutureBuilder
    ); // نهاية الصندوق
  } // نهاية البناء
} // نهاية ورقة التفسير

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(24, 8, 24, 6),
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Islami.surahHeader,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Islami.goldSoft),
      ),
      child: Text('سُورَةُ $name', style: TextStyle(fontFamily: Islami.quran, fontSize: 20, color: Islami.emerald)),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('لفظ الجلالة', jalalahColor),
      ('مد لازم/واجب', tajweedColors['madda_obligatory']!),
      ('مد جائز', tajweedColors['madda_permissible']!),
      ('غنة وإخفاء', tajweedColors['ghunnah']!),
      ('قلقلة', tajweedColors['qalaqah']!),
      ('لا يُنطق', tajweedColors['slnt']!),
    ];
    return Padding(
      padding: EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 4,
        children: [
          for (final (label, color) in items)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 12, color: Islami.ink2)),
            ]),
        ],
      ),
    );
  }
}

class SurahIndexScreen extends StatelessWidget {
  const SurahIndexScreen({super.key, required this.data});

  final QuranData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('فهرس السور')),
      body: ListView.separated(
        itemCount: data.surahs.length,
        separatorBuilder: (_, __) => Divider(height: 1, indent: 20, endIndent: 20),
        itemBuilder: (context, i) {
          final s = data.surahs[i];
          return ListTile(
            onTap: () => Navigator.pop(context, s.startPage),
            leading: CircleAvatar(
              backgroundColor: Islami.sand,
              child: Text(Islami.ar(s.number), style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w700)),
            ),
            title: Text(s.name, style: TextStyle(fontFamily: Islami.quran, fontSize: 20)),
            subtitle: Text('${s.revelation == 'makkah' ? 'مكية' : 'مدنية'} · ${Islami.ar(s.ayahCount)} آية',
                style: TextStyle(color: Islami.ink3, fontSize: 12)),
            trailing: Text('ص ${Islami.ar(s.startPage)}', style: TextStyle(color: Islami.ink3)),
          );
        },
      ),
    );
  }
}
