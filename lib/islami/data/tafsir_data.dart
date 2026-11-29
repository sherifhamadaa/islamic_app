import 'dart:convert'; // لتحويل ملف التفسير من نص JSON إلى قوائم

import 'package:flutter/foundation.dart'; // compute لفك JSON بعيدًا عن الخيط الرئيسي
import 'package:flutter/services.dart'; // لقراءة ملفات الأصول (assets)

class TafsirData { // يحمّل التفسير الميسر ويعطي تفسير أي آية
  TafsirData._(this.title, this._surahs); // منشئ خاص: عنوان التفسير وقائمة السور

  final String title; // اسم التفسير (التفسير الميسر)
  final List<List<String>> _surahs; // لكل سورة قائمة نصوص تفسير آياتها بالترتيب

  static TafsirData? _instance; // نسخة محمّلة تُستخدم مرة واحدة
  static Future<TafsirData>? _loading; // عملية التحميل الجارية لمنع التحميل المزدوج

  static Future<TafsirData> load() { // تحميل التفسير (مرة واحدة فقط)
    if (_instance != null) return Future.value(_instance); // إذا حُمّل سابقًا نرجعه فورًا
    return _loading ??= () async { // نبدأ التحميل إن لم يبدأ
      final raw = await rootBundle.loadString('assets/islami/tafsir_muyassar.json'); // نقرأ الملف كنص
      final json = await compute(_decode, raw); // نفك JSON في خيط منفصل حتى لا يتجمد التطبيق
      final surahs = (json['surahs'] as List) // قائمة السور في الملف
          .map((s) => (s as List).cast<String>()) // كل سورة قائمة نصوص
          .toList(); // نحولها إلى قائمة
      _instance = TafsirData._(json['title'] as String, surahs); // نخزن النسخة
      return _instance!; // نرجعها
    }(); // نهاية التحميل
  } // نهاية الدالة

  String? textFor(int surah, int ayah) { // يرجع تفسير آية محددة أو null إن لم توجد
    if (surah < 1 || surah > _surahs.length) return null; // رقم سورة غير صحيح
    final list = _surahs[surah - 1]; // تفسيرات السورة
    if (ayah < 1 || ayah > list.length) return null; // رقم آية غير صحيح
    return list[ayah - 1]; // نص التفسير
  } // نهاية الدالة
} // نهاية الكلاس

Map<String, dynamic> _decode(String raw) => jsonDecode(raw) as Map<String, dynamic>; // فك JSON (دالة عليا لتعمل في isolate)
