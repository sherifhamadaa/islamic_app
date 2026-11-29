import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class TajweedMark {
  final String rule;
  final int start;
  final int end;
  const TajweedMark(this.rule, this.start, this.end);
}

class Ayah {
  final int surah;
  final int number;
  final int page;
  final String text;
  final List<TajweedMark> tajweed;
  final List<List<int>> jalalah;

  const Ayah({
    required this.surah,
    required this.number,
    required this.page,
    required this.text,
    required this.tajweed,
    required this.jalalah,
  });
}

class SurahInfo {
  final int number;
  final String name;
  final String revelation;
  final String? basmala;
  final int ayahCount;
  final int startPage;

  const SurahInfo({
    required this.number,
    required this.name,
    required this.revelation,
    required this.basmala,
    required this.ayahCount,
    required this.startPage,
  });
}

class QuranData {
  QuranData._(this.surahs, this.ayat);

  final List<SurahInfo> surahs;
  final List<Ayah> ayat;
  Map<int, List<Ayah>>? _byPageCache; // ذاكرة مؤقتة لتجميع الآيات حسب الصفحة
  List<String>? _normA; // فهرس بحث: نص الآيات بلا تشكيل وبلا ألف خنجرية
  List<String>? _normB; // فهرس بحث بديل: الألف الخنجرية تتحول إلى ألف عادية

  static final RegExp _marks = RegExp(r'[ً-ٟۖ-ۭـ]'); // التشكيل وعلامات الوقف والتطويل
  static final RegExp _alefs = RegExp('[أإآٱ]'); // أشكال الألف المختلفة

  static String normalize(String text, {bool daggerAsAlef = false}) { // يوحّد النص ليسهل البحث بدون تشكيل
    var t = text.replaceAll('ٰ', daggerAsAlef ? 'ا' : ''); // الألف الخنجرية: نحذفها أو نحولها لألف
    t = t.replaceAll(_marks, ''); // نحذف التشكيل والتطويل
    t = t.replaceAll(_alefs, 'ا'); // نوحّد أشكال الألف
    t = t.replaceAll('ى', 'ي').replaceAll('ة', 'ه'); // نوحّد الياء والتاء المربوطة مع الهاء
    return t.replaceAll(RegExp(r'\s+'), ' ').trim(); // نختصر المسافات المتكررة
  } // نهاية دالة التوحيد

  List<Ayah> searchAyat(String query, {int limit = 60}) { // يبحث عن آيات تحتوي النص المكتوب
    final q = normalize(query); // نوحّد نص البحث
    if (q.length < 2) return const []; // لا نبحث بأقل من حرفين
    _normA ??= [for (final a in ayat) normalize(a.text)]; // نبني الفهرس الأول مرة واحدة
    _normB ??= [for (final a in ayat) normalize(a.text, daggerAsAlef: true)]; // ونبني الفهرس الثاني مرة واحدة
    final out = <Ayah>[]; // نتائج البحث
    for (var i = 0; i < ayat.length; i++) { // نمر على كل الآيات
      if (_normA![i].contains(q) || _normB![i].contains(q)) { // الآية تطابق في أي من الفهرسين
        out.add(ayat[i]); // نضيفها للنتائج
        if (out.length >= limit) break; // نتوقف عند الحد الأقصى
      } // نهاية الشرط
    } // نهاية الحلقة
    return out; // نرجع النتائج
  } // نهاية دالة البحث

  Ayah? find(int surah, int number) { // يجد آية برقم السورة والآية
    for (final a in ayat) { // نمر على الآيات
      if (a.surah == surah && a.number == number) return a; // وجدناها
    } // نهاية الحلقة
    return null; // غير موجودة
  } // نهاية دالة البحث بالرقم

  static QuranData? _instance;
  static Future<QuranData>? _loading;

  static const int pageCount = 604;
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, 201, 222, 242, 262, 282,
    302, 322, 342, 362, 382, 402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  static Future<QuranData> load() {
    if (_instance != null) return Future.value(_instance);
    return _loading ??= () async {
      final raw = await rootBundle.loadString('assets/islami/quran.json');
      final data = await compute(_parse, raw);
      _instance = data;
      return data;
    }();
  }

  Map<int, List<Ayah>> _groupByPage() {
    final map = <int, List<Ayah>>{};
    for (final a in ayat) {
      map.putIfAbsent(a.page, () => []).add(a);
    }
    return map;
  }

  List<Ayah> page(int number) => (_byPageCache ??= _groupByPage())[number] ?? [];

  SurahInfo surah(int number) => surahs[number - 1];

  int juzOfPage(int page) {
    var juz = 1;
    for (var i = 0; i < juzStartPages.length; i++) {
      if (page >= juzStartPages[i]) juz = i + 1;
    }
    return juz;
  }
}

QuranData _parse(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final surahs = <SurahInfo>[];
  final ayat = <Ayah>[];
  for (final s in (json['surahs'] as List).cast<Map<String, dynamic>>()) {
    final list = (s['ayat'] as List).cast<Map<String, dynamic>>();
    final number = s['number'] as int;
    for (final a in list) {
      ayat.add(Ayah(
        surah: number,
        number: a['number'] as int,
        page: a['page'] as int,
        text: a['text'] as String,
        tajweed: ((a['tajweed'] as List?) ?? [])
            .cast<Map<String, dynamic>>()
            .map((t) => TajweedMark(t['rule'] as String, t['start'] as int, t['end'] as int))
            .toList(),
        jalalah: ((a['jalalah'] as List?) ?? [])
            .cast<Map<String, dynamic>>()
            .map((j) => [j['start'] as int, j['end'] as int])
            .toList(),
      ));
    }
    surahs.add(SurahInfo(
      number: number,
      name: s['name'] as String,
      revelation: (s['revelation'] as String?) ?? '',
      basmala: (s['basmala_before'] as bool? ?? false) ? s['basmala_text'] as String? : null,
      ayahCount: list.length,
      startPage: list.first['page'] as int,
    ));
  }
  return QuranData._(surahs, ayat);
}
