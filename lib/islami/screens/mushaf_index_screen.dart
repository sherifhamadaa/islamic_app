import 'package:flutter/material.dart';

import '../data/quran_data.dart';
import '../theme.dart';
import 'mushaf_screen.dart';

const juzStartPages = [
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182, 201, 222, 242, 262, 282,
  302, 322, 342, 362, 382, 402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

String _strip(String s) => s.replaceAll(RegExp('[ً-ٰٟۖ-ۭـ]'), '').replaceAll(RegExp('[أإآٱ]'), 'ا');

class MushafIndexScreen extends StatefulWidget {
  const MushafIndexScreen({super.key});

  @override
  State<MushafIndexScreen> createState() => _MushafIndexScreenState();
}

class _MushafIndexScreenState extends State<MushafIndexScreen> {
  QuranData? _data;
  int _lastPage = 1;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await QuranData.load();
    final p = await LastRead.get();
    if (mounted) setState(() {
      _data = d;
      _lastPage = p;
    });
  }

  Future<void> _open(int page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => MushafScreen(initialPage: page)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('المصحف'),
          bottom: TabBar(
            labelColor: Islami.emerald,
            unselectedLabelColor: Islami.ink3,
            indicatorColor: Islami.gold,
            tabs: [Tab(text: 'السور'), Tab(text: 'الأجزاء')],
          ),
        ),
        body: d == null
            ? Center(child: CircularProgressIndicator(color: Islami.emerald))
            : TabBarView(children: [_surahs(d), _juz(d)]),
      ),
    );
  }

  Widget _continueCard(QuranData d) {
    final ayat = d.page(_lastPage);
    final name = ayat.isEmpty ? '' : d.surah(ayat.first.surah).name;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Material(
        color: Islami.emerald,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _open(_lastPage),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(children: [
              Icon(Icons.bookmark_rounded, color: Islami.goldSoft),
              SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('كمّل من آخر قراءة', style: TextStyle(color: Islami.onEmeraldMuted, fontSize: 12)),
                  Text('$name · صفحة ${Islami.ar(_lastPage)}',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                ]),
              ),
              Icon(Icons.chevron_left_rounded, color: Colors.white),
            ]),
          ),
        ),
      ),
    );
  }

  static const _digits = {'٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4', '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9'}; // تحويل الأرقام العربية لإنجليزية

  Ayah? _parseRef(QuranData d, String q) { // يفهم الصيغة "٢:٢٥٥" أو "2:255" كرقم سورة وآية
    var t = q; // النص المكتوب
    _digits.forEach((k, v) => t = t.replaceAll(k, v)); // نحوّل الأرقام العربية
    final m = RegExp(r'^(\d{1,3})\s*[:/\-]\s*(\d{1,3})$').firstMatch(t.trim()); // نطابق الصيغة
    if (m == null) return null; // ليست صيغة رقم
    return d.find(int.parse(m.group(1)!), int.parse(m.group(2)!)); // نبحث عن الآية
  } // نهاية دالة فهم الرقم

  Widget _sectionTitle(String text) => Padding( // عنوان قسم داخل نتائج البحث
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4), // هوامش
        child: Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: Islami.ink2)), // نص العنوان
      ); // نهاية الدالة

  Widget _surahs(QuranData d) { // تبني تبويب السور مع البحث
    final q = _query.trim(); // نص البحث
    final searching = q.isNotEmpty; // هل المستخدم يبحث الآن؟
    final nq = QuranData.normalize(q); // نص البحث بعد التوحيد
    final ref = searching ? _parseRef(d, q) : null; // هل كتب رقم سورة:آية؟
    final surahs = d.surahs.where((s) => !searching || QuranData.normalize(s.name).contains(nq) || '${s.number}' == q).toList(); // السور المطابقة
    final ayat = searching && ref == null ? d.searchAyat(q) : const <Ayah>[]; // الآيات المطابقة لنص البحث
    return ListView( // قائمة تحتوي كل العناصر
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, // إخفاء الكيبورد عند التمرير
      children: [ // العناصر
        searching ? const SizedBox.shrink(key: ValueKey('c')) : KeyedSubtree(key: const ValueKey('c'), child: _continueCard(d)), // كارت الاستكمال (يختفي أثناء البحث)
        Padding( // خانة البحث
          key: const ValueKey('search'), // مفتاح ثابت كي لا تفقد الخانة التركيز
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), // هوامش
          child: TextField( // حقل النص
            onChanged: (v) => setState(() => _query = v), // نحدّث النتائج مع كل حرف
            decoration: InputDecoration( // شكل الحقل
              hintText: 'ابحث عن سورة أو اكتب جزءًا من آية', // النص الإرشادي
              prefixIcon: Icon(Icons.search_rounded, color: Islami.ink3), // أيقونة البحث
              filled: true, // خلفية ملونة
              fillColor: Islami.paper, // لون الخلفية
              isDense: true, // حجم مضغوط
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Islami.line)), // الإطار
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Islami.line)), // إطار الحالة العادية
            ), // نهاية الشكل
          ), // نهاية الحقل
        ), // نهاية الخانة
        if (ref != null) // إذا كتب رقم سورة:آية
          ListTile( // سطر الانتقال المباشر
            onTap: () => _open(ref.page), // الضغط يفتح صفحة الآية
            leading: Icon(Icons.north_east_rounded, color: Islami.gold), // أيقونة الانتقال
            title: Text('اذهب إلى ${d.surah(ref.surah).name} · آية ${Islami.ar(ref.number)}'), // نص الانتقال
            subtitle: Text('صفحة ${Islami.ar(ref.page)}', style: TextStyle(color: Islami.ink3, fontSize: 12)), // رقم الصفحة
          ), // نهاية السطر
        if (searching && ref == null && surahs.isEmpty && ayat.isEmpty) // لا توجد نتائج
          Padding( // رسالة لا نتائج
            padding: const EdgeInsets.all(32), // هوامش
            child: Center(child: Text('مفيش نتائج للبحث ده', style: TextStyle(color: Islami.ink3))), // النص
          ), // نهاية الرسالة
        if (searching && surahs.isNotEmpty && ayat.isNotEmpty) _sectionTitle('السور'), // عنوان قسم السور عند وجود نوعين من النتائج
        for (final s in surahs) // لكل سورة مطابقة (أو كل السور بدون بحث)
          ListTile( // سطر السورة
            onTap: () => _open(s.startPage), // يفتح أول صفحة في السورة
            leading: CircleAvatar( // دائرة رقم السورة
              backgroundColor: Islami.sand, // خلفيتها
              child: Text(Islami.ar(s.number), style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w700)), // الرقم
            ), // نهاية الدائرة
            title: Text(s.name, style: TextStyle(fontFamily: Islami.quran, fontSize: 20)), // اسم السورة
            subtitle: Text('${s.revelation == 'makkah' ? 'مكية' : 'مدنية'} · ${Islami.ar(s.ayahCount)} آية', // نوعها وعدد آياتها
                style: TextStyle(color: Islami.ink3, fontSize: 12)), // نمط صغير
            trailing: Text('ص ${Islami.ar(s.startPage)}', style: TextStyle(color: Islami.ink3)), // رقم الصفحة
          ), // نهاية السطر
        if (ayat.isNotEmpty) _sectionTitle('الآيات (${Islami.ar(ayat.length)}${ayat.length >= 60 ? '+' : ''})'), // عنوان قسم الآيات مع العدد
        for (final a in ayat) // لكل آية مطابقة
          ListTile( // سطر الآية
            onTap: () => _open(a.page), // يفتح صفحة الآية
            title: Text(a.text, // نص الآية
                maxLines: 2, // سطران كحد أقصى
                overflow: TextOverflow.ellipsis, // نقاط عند الزيادة
                textDirection: TextDirection.rtl, // اتجاه عربي
                style: TextStyle(fontFamily: Islami.quran, fontSize: 18, height: 1.8, color: Islami.quranInk)), // خط المصحف
            subtitle: Text('${d.surah(a.surah).name} · آية ${Islami.ar(a.number)} · صفحة ${Islami.ar(a.page)}', // مكان الآية
                style: TextStyle(color: Islami.ink3, fontSize: 12)), // نمط صغير
          ), // نهاية السطر
      ], // نهاية العناصر
    ); // نهاية القائمة
  } // نهاية دالة السور

  Widget _juz(QuranData d) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 8),
      itemCount: 30,
      separatorBuilder: (_, __) => Divider(height: 1, indent: 20, endIndent: 20),
      itemBuilder: (context, i) {
        final page = juzStartPages[i];
        final ayat = d.page(page);
        final first = ayat.isEmpty ? null : ayat.first;
        return ListTile(
          onTap: () => _open(page),
          leading: CircleAvatar(
            backgroundColor: Islami.sand,
            child: Text(Islami.ar(i + 1), style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w700)),
          ),
          title: Text('الجزء ${Islami.ar(i + 1)}', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: first == null
              ? null
              : Text('${d.surah(first.surah).name} · آية ${Islami.ar(first.number)}',
                  style: TextStyle(color: Islami.ink3, fontSize: 12)),
          trailing: Text('ص ${Islami.ar(page)}', style: TextStyle(color: Islami.ink3)),
        );
      },
    );
  }
}
