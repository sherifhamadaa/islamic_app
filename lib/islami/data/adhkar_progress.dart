import 'dart:convert'; // لتحويل التقدم إلى نص JSON وعكسه

import 'package:shared_preferences/shared_preferences.dart'; // التخزين المحلي على الجهاز

class AdhkarProgress { // يمثل مكان توقف المستخدم داخل قسم أذكار
  const AdhkarProgress(this.index, this.counts); // منشئ التقدم

  final int index; // رقم الذكر الذي توقف عنده (يبدأ من صفر)
  final List<int> counts; // عدد مرات قراءة كل ذكر في القسم
} // نهاية الكلاس

class AdhkarProgressStore { // يحفظ ويقرأ تقدم القراءة لكل قسم
  static String _key(int sectionId) => 'islami_adhkar_progress_$sectionId'; // مفتاح التخزين لكل قسم

  static String _today() { // نص تاريخ اليوم لفصل تقدم كل يوم عن الآخر
    final d = DateTime.now(); // التاريخ الحالي
    return '${d.year}-${d.month}-${d.day}'; // صيغة سنة-شهر-يوم
  } // نهاية الدالة

  static Future<void> save(int sectionId, int index, List<int> counts) async { // يحفظ مكان التوقف
    final prefs = await SharedPreferences.getInstance(); // نفتح التخزين المحلي
    await prefs.setString(_key(sectionId), jsonEncode({'d': _today(), 'i': index, 'c': counts})); // نكتب اليوم والمكان والأعداد
  } // نهاية الدالة

  static Future<AdhkarProgress?> load(int sectionId, int itemCount) async { // يقرأ التقدم المحفوظ لقسم
    final prefs = await SharedPreferences.getInstance(); // نفتح التخزين المحلي
    final raw = prefs.getString(_key(sectionId)); // نقرأ النص المحفوظ
    if (raw == null) return null; // لا يوجد تقدم محفوظ
    try { // نحمي القراءة من أي بيانات تالفة
      final json = jsonDecode(raw) as Map<String, dynamic>; // نحوّل النص إلى خريطة
      if (json['d'] != _today()) return null; // التقدم القديم من يوم آخر لا يُعرض
      final counts = (json['c'] as List).cast<int>(); // أعداد كل ذكر
      if (counts.length != itemCount) return null; // نتجاهل التقدم إذا تغيّر عدد الأذكار
      return AdhkarProgress(json['i'] as int, counts); // نرجع مكان التوقف
    } catch (_) { // عند أي خطأ في القراءة
      return null; // نعتبر أنه لا يوجد تقدم
    } // نهاية الحماية
  } // نهاية الدالة

  static Future<void> clear(int sectionId) async { // يمسح التقدم عند إنهاء القسم
    final prefs = await SharedPreferences.getInstance(); // نفتح التخزين المحلي
    await prefs.remove(_key(sectionId)); // نحذف المفتاح
  } // نهاية الدالة
} // نهاية الكلاس
