import 'package:flutter/material.dart';

import '../services/widget_service.dart'; // ودجت الشاشة الرئيسية
import '../theme.dart';
import 'adhan_screen.dart'; // صوت الأذان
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
              item(Icons.volume_up_rounded, 'صوت الأذان', AdhanScreen()), // اختيار وتجربة الأذان
              item(Icons.radio_button_checked_rounded, 'التسبيح', TasbeehScreen()),
            ]),
          ),
          SizedBox(height: 14), // مسافة
          Card2(child: _WidgetSettings()), // إعدادات الودجت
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
          SizedBox(height: 8), // مسافة
          TextButton( // زر صغير للمصادر بدل النص الظاهر دائمًا
            onPressed: () => showDialog(context: context, builder: (_) => AlertDialog( // نافذة المصادر
              title: Text('مصادر التطبيق'), // عنوان النافذة
              content: Text('نص المصحف وخطه: مجمع الملك فهد لطباعة المصحف الشريف\nالتجويد: Quran.com و cpfair/quran-tajweed\nالحديث: hadith-api و sunnah.com\nالأذكار: حصن المسلم', style: TextStyle(height: 1.8)), // نص المصادر
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('حسنًا'))], // زر الإغلاق
            )),
            child: Text('مصادر التطبيق', style: TextStyle(fontSize: 12, color: Islami.ink3)), // نص الزر
          ), // نهاية الزر
        ],
      ),
    );
  }
}

class _WidgetSettings extends StatefulWidget { // تفعيل وإعدادات ودجت الشاشة الرئيسية
  const _WidgetSettings(); // منشئ

  @override // إنشاء الحالة
  State<_WidgetSettings> createState() => _WidgetSettingsState(); // الحالة
} // نهاية الكلاس

class _WidgetSettingsState extends State<_WidgetSettings> with WidgetsBindingObserver { // حالة الإعدادات
  double _opacity = 0.85; // الشفافية
  int _color = IslamiWidget.palette.first; // اللون
  int _font = 0; // نوع الخط
  int _text = 0; // لون الكتابة (٠ = تلقائي)
  bool _on = false; // هل الودجت مفعّل وموجود على الشاشة الرئيسية
  bool _open = false; // هل لوحة الإعدادات مفتوحة

  @override // عند الإنشاء
  void initState() { // تهيئة
    super.initState(); // الأب
    WidgetsBinding.instance.addObserver(this); // نراقب العودة للتطبيق
    _load(); // نقرأ المحفوظ
  } // نهاية الدالة

  @override // عند الإغلاق
  void dispose() { // تحرير
    WidgetsBinding.instance.removeObserver(this); // نوقف المراقبة
    super.dispose(); // الأب
  } // نهاية الدالة

  @override // عند العودة للتطبيق (قد يكون المستخدم حذف الودجت من الشاشة)
  void didChangeAppLifecycleState(AppLifecycleState state) { // مراقبة الحالة
    if (state == AppLifecycleState.resumed) _load(); // نحدّث حالة المفتاح
  } // نهاية الدالة

  Future<void> _load() async { // قراءة الإعدادات والحالة الفعلية
    final o = await IslamiWidget.opacity(); // الشفافية
    final c = await IslamiWidget.color(); // اللون
    final n = await IslamiWidget.count(); // عدد النسخ على الشاشة
    final f = await IslamiWidget.font(); // الخط
    final t = await IslamiWidget.textColor(); // لون الكتابة
    final wanted = await IslamiWidget.wanted(); // هل فعّله المستخدم
    if (n == 0 && wanted) await IslamiWidget.setWanted(false); // حُذف من الشاشة فنقفل المفتاح
    if (mounted) setState(() { _opacity = o; _color = c; _font = f; _text = t; _on = n > 0 && wanted; }); // نحدّث
  } // نهاية الدالة

  Future<void> _toggle(bool v) async { // عند الضغط على مفتاح التفعيل
    if (v) { // تفعيل: نطلب إضافة الودجت للشاشة الرئيسية
      await IslamiWidget.setWanted(true); // نسجّل الرغبة
      final exists = await IslamiWidget.count() > 0; // هل الودجت موجود على الشاشة أصلًا
      final ok = exists || await IslamiWidget.pin(); // نطلب الإضافة فقط لو غير موجود
      if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('أضفه يدويًا: اضغط مطولًا على الشاشة الرئيسية ← الأدوات (Widgets) ← الصلاة والتاريخ الهجري'))); // طريقة يدوية
      await Future<void>.delayed(Duration(seconds: 2)); // ننتظر قرار المستخدم
    } else { // إيقاف من التطبيق
      await IslamiWidget.setWanted(false); // نوقف عرض البيانات
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إيقاف الودجت. لإزالته من الشاشة اضغط عليه مطولًا ثم احذفه'))); // تنبيه
    } // نهاية الشرط
    _load(); // نحدّث الحالة
  } // نهاية الدالة

  @override // البناء
  Widget build(BuildContext context) { // نبني الواجهة
    final bg = Color(_color); // لون الخلفية
    final light = bg.computeLuminance() > 0.45; // هل الخلفية فاتحة
    final txt = _text != 0 ? Color(_text) : (light ? Color(0xFF14201C) : Colors.white); // لون النص
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ // العناصر
      Row(children: [ // المفتاح وزر الإعدادات
        Expanded(child: SwitchListTile( // مفتاح التفعيل
          contentPadding: EdgeInsets.zero, // بلا حشو
          secondary: Icon(Icons.access_time_filled_rounded, color: Islami.gold), // أيقونة
          title: Text('عرض الصلاة القادمة والتاريخ الهجري'), // العنوان
          subtitle: Text('يظهر على الشاشة الرئيسية للموبايل مثل ودجت الطقس', style: TextStyle(fontSize: 12)), // الشرح
          value: _on, // الحالة
          onChanged: _toggle, // التبديل
        )), // نهاية المفتاح
        IconButton( // زر الإعدادات
          tooltip: 'الألوان والشفافية', // التلميح
          onPressed: () => setState(() => _open = !_open), // فتح أو إغلاق اللوحة
          icon: Icon(Icons.tune_rounded, color: _open ? Islami.gold : Islami.ink3), // أيقونة الإعدادات
        ), // نهاية الزر
      ]), // نهاية الصف
      if (_open) ...[ // لوحة الألوان والشفافية
        Container( // المعاينة
          width: double.infinity, // بعرض البطاقة
          padding: EdgeInsets.all(14), // حشو
          decoration: BoxDecoration(color: bg.withValues(alpha: _opacity), borderRadius: BorderRadius.circular(18), border: Border.all(color: Islami.line)), // الخلفية
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ // نص المعاينة
            Text('الأحد ١٩ جمادى الآخرة ١٤٤٨', style: TextStyle(fontFamily: IslamiWidget.fontFamilies[_font], fontSize: 13, color: txt.withValues(alpha: 0.8))), // تاريخ المعاينة
            SizedBox(height: 4), // مسافة
            Text('صلاة العصر', style: TextStyle(fontFamily: IslamiWidget.fontFamilies[_font], fontSize: 22, fontWeight: FontWeight.w700, color: txt)), // اسم الصلاة
          ]), // نهاية النص
        ), // نهاية المعاينة
        SizedBox(height: 8), // مسافة
        Row(children: [ // الشفافية
          Text('الشفافية', style: TextStyle(fontSize: 13)), // التسمية
          Expanded(child: Slider( // المنزلق
            value: _opacity, min: 0.15, max: 1.0, // المدى
            onChanged: (v) => setState(() => _opacity = v), // تحديث المعاينة
            onChangeEnd: (v) => IslamiWidget.setStyle(opacity: v), // حفظ وتحديث الودجت
          )), // نهاية المنزلق
        ]), // نهاية الصف
        Text('لون الخلفية', style: TextStyle(fontSize: 13, color: Islami.ink3)), // عنوان
        SizedBox(height: 8), // مسافة
        Wrap(spacing: 10, runSpacing: 8, children: [ // الألوان
          for (final c in IslamiWidget.palette) // كل لون
            GestureDetector( // اختيار اللون
              onTap: () { setState(() => _color = c); IslamiWidget.setStyle(color: c); }, // حفظ
              child: Container( // الدائرة
                width: 34, height: 34, // المقاس
                decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle, border: Border.all(color: _color == c ? Islami.gold : Islami.line, width: _color == c ? 3 : 1)), // الشكل
              ), // نهاية الدائرة
            ), // نهاية الاختيار
        ]), // نهاية الألوان
        SizedBox(height: 14), // مسافة
        Text('لون الكتابة', style: TextStyle(fontSize: 13, color: Islami.ink3)), // عنوان
        SizedBox(height: 8), // مسافة
        Wrap(spacing: 10, runSpacing: 8, children: [ // ألوان الكتابة
          GestureDetector( // تلقائي
            onTap: () { setState(() => _text = 0); IslamiWidget.setStyle(textColor: 0); }, // حفظ
            child: Container(
              height: 34, padding: EdgeInsets.symmetric(horizontal: 12), alignment: Alignment.center, // الشكل
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: _text == 0 ? Islami.gold : Islami.line, width: _text == 0 ? 3 : 1)), // الإطار
              child: Text('تلقائي', style: TextStyle(fontSize: 12)), // النص
            ), // نهاية الزر
          ), // نهاية التلقائي
          for (final c in IslamiWidget.textPalette) // كل لون
            GestureDetector( // اختيار اللون
              onTap: () { setState(() => _text = c); IslamiWidget.setStyle(textColor: c); }, // حفظ
              child: Container( // الدائرة
                width: 34, height: 34, // المقاس
                decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle, border: Border.all(color: _text == c ? Islami.gold : Islami.line, width: _text == c ? 3 : 1)), // الشكل
              ), // نهاية الدائرة
            ), // نهاية الاختيار
        ]), // نهاية ألوان الكتابة
        SizedBox(height: 14), // مسافة
        Text('شكل الخط', style: TextStyle(fontSize: 13, color: Islami.ink3)), // عنوان
        SizedBox(height: 8), // مسافة
        Wrap(spacing: 8, runSpacing: 8, children: [ // أنواع الخطوط
          for (var i = 0; i < IslamiWidget.fontNames.length; i++) // كل خط
            ChoiceChip( // اختيار الخط
              label: Text(IslamiWidget.fontNames[i], style: TextStyle(fontFamily: IslamiWidget.fontFamilies[i], fontSize: 15)), // الاسم بخطه
              selected: _font == i, // المختار
              showCheckmark: false, // بلا علامة
              selectedColor: Islami.emeraldSoft, // لون المختار
              onSelected: (_) { setState(() => _font = i); IslamiWidget.setStyle(font: i); }, // حفظ
            ), // نهاية الاختيار
        ]), // نهاية الخطوط
        SizedBox(height: 4), // مسافة
      ], // نهاية اللوحة
    ]); // نهاية العناصر
  } // نهاية البناء
} // نهاية الكلاس
