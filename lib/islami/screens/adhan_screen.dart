import 'dart:async'; // اشتراكات الصوت
import 'package:audioplayers/audioplayers.dart'; // تشغيل الصوت
import 'package:flutter/material.dart'; // أدوات واجهة فلاتر
import 'package:shared_preferences/shared_preferences.dart'; // حفظ اختيار المؤذن

import '../services/adhan_service.dart'; // الأذان التلقائي
import '../theme.dart'; // ألوان التطبيق

class Muezzin { // بيانات مؤذن
  const Muezzin(this.id, this.name, this.asset, this.raw); // منشئ
  final String id; // معرّف
  final String name; // الاسم المعروض
  final String asset; // مسار الملف داخل assets
  final String raw; // اسم المورد الصوتي في أندرويد (res/raw)
} // نهاية الكلاس

const muezzins = <Muezzin>[ // قائمة المؤذنين؛ أضف مؤذنًا جديدًا هنا بعد وضع ملفه في assets/islami/adhan
  Muezzin('m1', 'المؤذن محمد جازي', 'islami/adhan/adhan_1.m4a', 'adhan_1'), // الملف الأول
]; // نهاية القائمة

class AdhanScreen extends StatefulWidget { // شاشة اختيار وتجربة صوت الأذان
  const AdhanScreen({super.key}); // منشئ

  @override // إنشاء الحالة
  State<AdhanScreen> createState() => _AdhanScreenState(); // الحالة
} // نهاية الكلاس

class _AdhanScreenState extends State<AdhanScreen> with WidgetsBindingObserver { // حالة الشاشة
  static const _key = 'islami_adhan_choice'; // مفتاح حفظ الاختيار
  final _player = AudioPlayer(); // مشغّل الصوت
  final _subs = <StreamSubscription>[]; // الاشتراكات
  String _choice = muezzins.first.id; // المؤذن المختار
  String? _playing; // المؤذن الذي يعمل صوته
  bool _isPlaying = false; // هل الصوت يعمل
  Duration _pos = Duration.zero; // موضع التشغيل
  Duration _dur = Duration.zero; // مدة الملف
  bool _auto = false; // هل الأذان التلقائي مفعّل
  Set<String> _active = AdhanService.prayerNames.toSet(); // الصلوات المفعّلة
  Map<String, bool> _perm = {'notif': true, 'exact': true}; // حالة الأذونات

  Future<void> _loadAuto() async { // قراءة حالة الأذان التلقائي والأذونات
    final a = await AdhanService.enabled();
    final p = await AdhanService.activePrayers();
    final st = await AdhanService.status();
    if (mounted) setState(() { _auto = a; _active = p; _perm = st; });
  } // نهاية الدالة

  @override // عند العودة للتطبيق بعد إعدادات النظام
  void didChangeAppLifecycleState(AppLifecycleState state) { // مراقبة الحالة
    if (state == AppLifecycleState.resumed) _loadAuto(); // نحدّث حالة الأذونات
  } // نهاية الدالة

  @override // عند الإنشاء
  void initState() { // تهيئة
    super.initState(); // الأب
    WidgetsBinding.instance.addObserver(this); // نراقب العودة من الإعدادات
    _loadAuto(); // نقرأ الحالة
    SharedPreferences.getInstance().then((sp) { // نقرأ الاختيار
      final c = sp.getString(_key); // المحفوظ
      if (c != null && muezzins.any((m) => m.id == c) && mounted) setState(() => _choice = c); // نطبقه
    }); // نهاية القراءة
    _subs.add(_player.onPositionChanged.listen((p) { if (mounted) setState(() => _pos = p); })); // الموضع
    _subs.add(_player.onDurationChanged.listen((d) { if (mounted) setState(() => _dur = d); })); // المدة
    _subs.add(_player.onPlayerStateChanged.listen((s) { if (mounted) setState(() => _isPlaying = s == PlayerState.playing); })); // الحالة
    _subs.add(_player.onPlayerComplete.listen((_) { if (mounted) setState(() { _pos = Duration.zero; _playing = null; }); })); // الانتهاء
  } // نهاية التهيئة

  @override // عند الإغلاق
  void dispose() { // تحرير الموارد
    WidgetsBinding.instance.removeObserver(this); // نوقف المراقبة
    for (final s in _subs) { s.cancel(); } // نلغي الاشتراكات
    _player.dispose(); // نحرر المشغّل
    super.dispose(); // الأب
  } // نهاية الدالة

  Future<void> _toggle(Muezzin m) async { // تشغيل أو إيقاف مؤقت
    try { // نحمي من أخطاء الصوت
      if (_playing == m.id && _isPlaying) { // يعمل الآن
        await _player.pause(); // إيقاف مؤقت
      } else if (_playing == m.id) { // موقوف مؤقتًا
        await _player.resume(); // استكمال
      } else { // مؤذن جديد
        setState(() { _playing = m.id; _pos = Duration.zero; _dur = Duration.zero; }); // نصفّر
        await _player.play(AssetSource(m.asset)); // نشغّل
      } // نهاية الشرط
    } catch (e) { // عند الخطأ
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تشغيل الصوت: $e'))); // رسالة
    } // نهاية الحماية
  } // نهاية الدالة

  Future<void> _choose(Muezzin m) async { // اختيار المؤذن
    setState(() => _choice = m.id); // نحدّث الواجهة
    (await SharedPreferences.getInstance()).setString(_key, m.id); // نحفظ
    await AdhanService.reschedule(force: true); // نعيد الجدولة بالصوت الجديد
  } // نهاية الدالة

  String _fmt(Duration d) { // تنسيق الوقت
    final m = d.inMinutes, s = d.inSeconds % 60; // دقائق وثوانٍ
    return Islami.ar(m) + ':' + Islami.ar(s ~/ 10) + Islami.ar(s % 10); // نص عربي
  } // نهاية الدالة

  @override // البناء
  Widget build(BuildContext context) { // نبني الواجهة
    return Scaffold( // هيكل الشاشة
      appBar: AppBar(title: Text('صوت الأذان')), // العنوان
      body: ListView( // قائمة
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24), // الهوامش
        children: [ // العناصر
          Card2( // بطاقة الأذان التلقائي
            padding: EdgeInsets.zero, // بلا حشو
            child: Column(children: [ // عناصرها
              SwitchListTile( // مفتاح التفعيل
                secondary: Icon(Icons.notifications_active_rounded, color: Islami.gold), // أيقونة
                title: Text('تشغيل الأذان وقت الصلاة'), // العنوان
                subtitle: Text('يظهر إشعار بصوت الأذان في موعد كل صلاة (يُجدول أسبوعًا ويتجدد كلما فتحت التطبيق)', style: TextStyle(fontSize: 12)), // الشرح
                value: _auto, // الحالة
                onChanged: (v) async { setState(() => _auto = v); await AdhanService.setEnabled(v); _loadAuto(); }, // التبديل
              ), // نهاية المفتاح
              if (_auto) ...[ // خيارات تظهر عند التفعيل
                if (_perm['notif'] != true) ListTile( // الإشعارات غير مسموحة
                  leading: Icon(Icons.warning_amber_rounded, color: Colors.orange), // تحذير
                  title: Text('الإشعارات غير مسموحة', style: TextStyle(fontSize: 13)), // النص
                  trailing: TextButton(onPressed: () async { await AdhanService.requestNotif(); await Future<void>.delayed(Duration(seconds: 2)); _loadAuto(); }, child: Text('السماح')), // زر
                ), // نهاية التحذير
                if (_perm['exact'] != true) ListTile( // التنبيه الدقيق غير مسموح
                  leading: Icon(Icons.warning_amber_rounded, color: Colors.orange), // تحذير
                  title: Text('اسمح بـ "المنبهات والتذكيرات" ليبدأ الأذان في الموعد بالضبط', style: TextStyle(fontSize: 13)), // النص
                  trailing: TextButton(onPressed: AdhanService.requestExact, child: Text('فتح')), // زر
                ), // نهاية التحذير
                Padding( // اختيار الصلوات
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8), // حشو
                  child: Wrap(spacing: 8, children: [ // الشرائح
                    for (final n in AdhanService.prayerNames) // كل صلاة
                      FilterChip( // شريحة اختيار
                        label: Text(n), // الاسم
                        selected: _active.contains(n), // الحالة
                        onSelected: (v) async { setState(() { if (v) { _active.add(n); } else { _active.remove(n); } }); await AdhanService.setPrayer(n, v); }, // التبديل
                      ), // نهاية الشريحة
                  ]), // نهاية الشرائح
                ), // نهاية الحشو
                Padding( // زر التجربة
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12), // حشو
                  child: Align(alignment: AlignmentDirectional.centerStart, child: OutlinedButton.icon(
                    onPressed: () { AdhanService.test(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('سيظهر الأذان التجريبي بعد ٦ ثوانٍ، اخرج من التطبيق لتجربته'))); }, // تجربة
                    icon: Icon(Icons.timer_outlined), label: Text('جرّب الأذان بعد ٦ ثوانٍ'), // الشكل
                  )), // نهاية المحاذاة
                ), // نهاية الحشو
              ], // نهاية الخيارات
            ]), // نهاية العناصر
          ), // نهاية البطاقة
          SizedBox(height: 12), // مسافة
          for (final m in muezzins) // لكل مؤذن
            Card2( // بطاقة
              child: Column(children: [ // عمود
                Row(children: [ // صف العنوان
                  IconButton( // زر التشغيل
                    onPressed: () => _toggle(m), // تشغيل/إيقاف
                    icon: Icon(_playing == m.id && _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, size: 40, color: Islami.emerald), // الأيقونة
                  ), // نهاية الزر
                  Expanded(child: Text(m.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))), // الاسم
                  ChoiceChip( // اختيار كصوت أساسي
                    label: Text(_choice == m.id ? 'المختار' : 'اختيار'), // النص
                    selected: _choice == m.id, // الحالة
                    onSelected: (_) => _choose(m), // الاختيار
                  ), // نهاية الاختيار
                ]), // نهاية الصف
                if (_playing == m.id) ...[ // شريط التقدم للمشغَّل فقط
                  Slider( // شريط
                    min: 0, max: _dur.inMilliseconds.toDouble().clamp(1, double.infinity), // الحدود
                    value: _pos.inMilliseconds.toDouble().clamp(0, _dur.inMilliseconds.toDouble().clamp(1, double.infinity)), // القيمة
                    onChanged: (v) => _player.seek(Duration(milliseconds: v.round())), // تقديم وتأخير
                  ), // نهاية الشريط
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_fmt(_pos), style: TextStyle(fontSize: 12)), Text(_fmt(_dur), style: TextStyle(fontSize: 12))])), // الأوقات
                ], // نهاية الشرط
              ]), // نهاية العمود
            ), // نهاية البطاقة
          SizedBox(height: 12), // مسافة
          Text('اختر صوت المؤذن بالضغط على «اختيار»، ويمكنك سماعه بزر التشغيل.', style: TextStyle(color: Islami.ink3, fontSize: 12, height: 1.7)), // ملاحظة
        ], // نهاية العناصر
      ), // نهاية القائمة
    ); // نهاية الهيكل
  } // نهاية البناء
} // نهاية الكلاس
