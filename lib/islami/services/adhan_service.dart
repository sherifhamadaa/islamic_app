import 'package:flutter/services.dart'; // قناة الاتصال مع كود أندرويد
import 'package:shared_preferences/shared_preferences.dart'; // حفظ الإعدادات

import '../screens/adhan_screen.dart' show muezzins; // قائمة المؤذنين
import '../screens/prayer_screen.dart'; // PrayerController لحساب المواقيت

class AdhanService { // تشغيل الأذان وقت الصلاة (اختياري)
  static const _ch = MethodChannel('islami/adhan'); // قناة أندرويد
  static const _kOn = 'islami_adhan_on'; // مفتاح التفعيل
  static const _kChoice = 'islami_adhan_choice'; // مفتاح المؤذن المختار
  static const _kPrayers = 'islami_adhan_prayers'; // مفتاح الصلوات المفعّلة
  static const prayerNames = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء']; // أسماء الصلوات
  static bool _doneThisSession = false; // هل أعدنا الجدولة في هذه الجلسة

  static Future<bool> enabled() async => (await SharedPreferences.getInstance()).getBool(_kOn) ?? false; // هل فعّله المستخدم

  static Future<Set<String>> activePrayers() async { // الصلوات المفعّلة (الافتراضي كلها)
    final l = (await SharedPreferences.getInstance()).getStringList(_kPrayers);
    return l == null ? prayerNames.toSet() : l.toSet();
  } // نهاية الدالة

  static Future<void> setPrayer(String name, bool on) async { // تفعيل أو إيقاف صلاة بعينها
    final sp = await SharedPreferences.getInstance();
    final s = await activePrayers();
    if (on) { s.add(name); } else { s.remove(name); }
    await sp.setStringList(_kPrayers, s.toList());
    await reschedule(force: true);
  } // نهاية الدالة

  static Future<String> _raw() async { // اسم ملف صوت المؤذن المختار
    final c = (await SharedPreferences.getInstance()).getString(_kChoice);
    return muezzins.firstWhere((m) => m.id == c, orElse: () => muezzins.first).raw;
  } // نهاية الدالة

  static Future<Map<String, bool>> status() async { // حالة أذونات الإشعارات والتنبيه الدقيق
    try {
      final m = await _ch.invokeMapMethod<String, dynamic>('status');
      return {'notif': m?['notif'] == true, 'exact': m?['exact'] == true};
    } catch (_) {
      return {'notif': false, 'exact': false};
    }
  } // نهاية الدالة

  static Future<void> requestNotif() async { try { await _ch.invokeMethod('requestNotif'); } catch (_) {} } // طلب إذن الإشعارات
  static Future<void> requestExact() async { try { await _ch.invokeMethod('requestExact'); } catch (_) {} } // فتح إعداد التنبيه الدقيق

  static Future<void> setEnabled(bool v) async { // تفعيل أو إيقاف الأذان التلقائي
    (await SharedPreferences.getInstance()).setBool(_kOn, v);
    if (v) {
      final s = await status();
      if (s['notif'] != true) await requestNotif(); // نطلب إذن الإشعارات أولًا
      await reschedule(force: true);
    } else {
      try { await _ch.invokeMethod('cancel'); } catch (_) {}
    }
  } // نهاية الدالة

  static Future<void> reschedule({bool force = false}) async { // يجدول أذان ٧ أيام قادمة
    try {
      if (!await enabled()) return; // غير مفعّل
      if (!force && _doneThisSession) return; // مرة واحدة في الجلسة ما لم نُجبر
      _doneThisSession = true;
      await PrayerController.load(); // نتأكد من تحميل الموقع
      final active = await activePrayers();
      final coords = PrayerController.coordinates;
      final now = DateTime.now();
      final items = <Map<String, dynamic>>[]; // عناصر الجدول
      for (var d = 0; d < 7; d++) { // أسبوع كامل
        final date = DateTime(now.year, now.month, now.day + d);
        var k = 0; // ترتيب الصلاة داخل اليوم
        for (final e in PrayerController.service.forDate(coords, date, now: now).entries) {
          if (e.nameAr == 'الشروق') continue; // الشروق ليس صلاة
          k++;
          if (!active.contains(e.nameAr)) continue; // صلاة غير مفعّلة
          items.add({'id': d * 10 + k, 't': e.time.millisecondsSinceEpoch, 'n': e.nameAr}); // اسم ووقت
        }
      }
      await _ch.invokeMethod('schedule', {'items': _json(items), 'raw': await _raw()}); // نرسل للنظام
    } catch (_) {}
  } // نهاية الدالة

  static String _json(List<Map<String, dynamic>> l) => // JSON يدوي بسيط
      '[${l.map((m) => '{"id":${m['id']},"t":${m['t']},"n":"${m['n']}"}').join(',')}]';

  static Future<void> test() async { // أذان تجريبي بعد ٦ ثوانٍ
    try { await _ch.invokeMethod('test', {'raw': await _raw()}); } catch (_) {}
  } // نهاية الدالة
}
