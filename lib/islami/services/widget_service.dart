import 'dart:convert'; // تحويل البيانات إلى JSON

import 'package:flutter/services.dart'; // قناة الاتصال مع أندرويد
import 'package:shared_preferences/shared_preferences.dart'; // حفظ مظهر الودجت

import '../data/hijri_util.dart'; // التاريخ الهجري وأسماء الأيام
import '../screens/prayer_screen.dart'; // PrayerController لحساب المواقيت
import '../theme.dart'; // دالة الأرقام العربية

class IslamiWidget { // التحكم في ودجت الشاشة الرئيسية
  static const _ch = MethodChannel('islami/widget'); // قناة أندرويد
  static const _kOpacity = 'islami_widget_opacity'; // مفتاح الشفافية
  static const _kColor = 'islami_widget_color'; // مفتاح اللون
  static const _kOn = 'islami_widget_on'; // مفتاح تفعيل المستخدم
  static const _kFont = 'islami_widget_font'; // مفتاح نوع الخط
  static const _kText = 'islami_widget_text'; // مفتاح لون الكتابة (٠ = تلقائي)
  static const palette = <int>[0xFF0F2E26, 0xFF000000, 0xFFFFFFFF, 0xFF1E3A5F, 0xFF5B3A1E, 0xFF4A1942, 0xFF8A6A1F, 0xFF7A1F2B, 0xFF1B5E20, 0xFF00695C, 0xFF0D47A1, 0xFF37474F, 0xFFE8DCC0, 0xFFF8BBD0, 0xFFFFD54F, 0xFF4E342E]; // ألوان الخلفية
  static const textPalette = <int>[0xFFFFFFFF, 0xFF000000, 0xFFFFD54F, 0xFFE6C77A, 0xFF80CBC4, 0xFF90CAF9, 0xFFF48FB1, 0xFFA5D6A7, 0xFFFF8A65, 0xFFCE93D8]; // ألوان الكتابة
  static const fontNames = ['الخط الافتراضي', 'عصري', 'تجوال', 'المراعي', 'أميري', 'شهرزاد', 'لطيف']; // أسماء الخطوط
  static const fontFamilies = <String?>[null, 'IBMPlexSansArabic', 'Tajawal', 'Almarai', 'Amiri', 'ScheherazadeNew', 'Lateef']; // عائلات الخطوط للمعاينة داخل التطبيق

  static Future<int> font() async => (await SharedPreferences.getInstance()).getInt(_kFont) ?? 0; // الخط المحفوظ
  static Future<int> textColor() async => (await SharedPreferences.getInstance()).getInt(_kText) ?? 0; // لون الكتابة المحفوظ

  static Future<double> opacity() async => (await SharedPreferences.getInstance()).getDouble(_kOpacity) ?? 0.85; // الشفافية المحفوظة
  static Future<int> color() async => (await SharedPreferences.getInstance()).getInt(_kColor) ?? palette.first; // اللون المحفوظ

  static Future<bool> wanted() async => (await SharedPreferences.getInstance()).getBool(_kOn) ?? true; // الافتراضي مفعّل (المفتاح نفسه يتبع وجود الودجت)

  static Future<void> setWanted(bool v) async { // حفظ التفعيل وتحديث الودجت (يعرض البيانات أو رسالة الإيقاف)
    (await SharedPreferences.getInstance()).setBool(_kOn, v); // نحفظ
    await push(); // نحدّث الودجت
  } // نهاية الدالة

  static Future<void> setStyle({double? opacity, int? color, int? font, int? textColor}) async { // حفظ المظهر وتحديث الودجت
    final sp = await SharedPreferences.getInstance(); // المخزن
    if (opacity != null) await sp.setDouble(_kOpacity, opacity); // نحفظ الشفافية
    if (color != null) await sp.setInt(_kColor, color); // نحفظ اللون
    if (font != null) await sp.setInt(_kFont, font); // نحفظ الخط
    if (textColor != null) await sp.setInt(_kText, textColor); // نحفظ لون الكتابة
    await push(); // نرسل للودجت
  } // نهاية الدالة

  static Future<void> push() async { // إرسال التاريخ والمواقيت والمظهر للودجت
    try { // نحمي من أي خطأ
      final now = DateTime.now(); // الآن
      final h = hijriOf(now); // التاريخ الهجري
      final day = weekDaysFromSaturday[(now.weekday + 1) % 7]; // اسم اليوم
      final text = '$day ${Islami.ar(h.hDay)} ${hijriMonthNames[h.hMonth - 1]} ${Islami.ar(h.hYear)}'; // نص التاريخ
      final coords = PrayerController.coordinates; // الإحداثيات
      final list = <Map<String, dynamic>>[]; // المواقيت
      for (var d = 0; d < 3; d++) { // اليوم والغد وبعد الغد
        final date = DateTime(now.year, now.month, now.day + d); // التاريخ
        for (final e in PrayerController.service.forDate(coords, date, now: now).entries) { // مواقيت اليوم
          if (e.nameAr == 'الشروق') continue; // الشروق ليس صلاة
          list.add({'n': e.nameAr, 't': e.time.millisecondsSinceEpoch}); // اسم ووقت
        } // نهاية الداخلية
      } // نهاية الخارجية
      await _ch.invokeMethod('update', {'hijri': text, 'prayers': jsonEncode(list), 'opacity': await opacity(), 'color': await color(), 'enabled': await wanted(), 'font': await font(), 'textColor': await textColor()}); // نرسل
    } catch (_) {} // نتجاهل الخطأ
  } // نهاية الدالة

  static Future<bool> pin() async { // طلب إضافة الودجت للشاشة الرئيسية
    try { // نحمي من أي خطأ
      await push(); // نتأكد من وجود بيانات
      return await _ch.invokeMethod<bool>('pin') ?? false; // نتيجة الطلب
    } catch (_) { // عند الخطأ
      return false; // فشل
    } // نهاية الحماية
  } // نهاية الدالة

  static Future<int> count() async { // عدد نسخ الودجت على الشاشة
    try { return await _ch.invokeMethod<int>('count') ?? 0; } catch (_) { return 0; } // العدد أو صفر
  } // نهاية الدالة
} // نهاية الكلاس
