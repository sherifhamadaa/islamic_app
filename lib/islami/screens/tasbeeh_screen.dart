import 'package:flutter/material.dart'; // أدوات واجهة فلاتر
import 'package:flutter/services.dart'; // الاهتزاز عند إكمال الدورة
import 'package:shared_preferences/shared_preferences.dart'; // حفظ عدد تسبيحات اليوم

import '../theme.dart'; // ألوان التطبيق ودالة الأرقام العربية
import '../widgets/subha_counter.dart'; // السبحة (عدد الخرز = الهدف)

class TasbeehScreen extends StatefulWidget { // شاشة التسبيح الحر بسبحة حقيقية
  const TasbeehScreen({super.key}); // منشئ ثابت

  @override // نعيد تعريف إنشاء الحالة
  State<TasbeehScreen> createState() => _TasbeehScreenState(); // ننشئ الحالة
} // نهاية الكلاس

class _TasbeehScreenState extends State<TasbeehScreen> { // حالة الشاشة
  static const phrases = ['سُبْحَانَ اللَّهِ', 'الْحَمْدُ لِلَّهِ', 'اللَّهُ أَكْبَرُ', 'لَا إِلَٰهَ إِلَّا اللَّهُ']; // عبارات التسبيح
  static const targets = [33, 99, 100]; // الأهداف المتاحة (عدد الخرز)
  int _phrase = 0; // رقم العبارة المختارة
  int _target = 33; // الهدف الحالي = عدد خرز السبحة
  int _count = 0; // العدد الحالي في الدورة
  int _today = 0; // مجموع تسبيحات اليوم

  @override // نعيد تعريف التهيئة
  void initState() { // تُنفذ عند فتح الشاشة
    super.initState(); // تهيئة الأب
    SharedPreferences.getInstance().then((p) { // نقرأ المخزن المحلي
      if (mounted) setState(() => _today = p.getInt(_todayKey()) ?? 0); // نعرض مجموع اليوم المحفوظ
    }); // نهاية القراءة
  } // نهاية التهيئة

  String _todayKey() { // مفتاح الحفظ يتغير كل يوم
    final d = DateTime.now(); // تاريخ اليوم
    return 'islami_tasbeeh_${d.year}_${d.month}_${d.day}'; // سنة_شهر_يوم
  } // نهاية الدالة

  Future<void> _tap() async { // عند الضغط على السبحة
    final finished = _count + 1 >= _target; // هل هذه الخرزة الأخيرة في الدورة؟
    setState(() { // نحدّث الشاشة
      _count = finished ? _target : _count + 1; // نزيد العدد حتى الهدف
      _today++; // نزيد مجموع اليوم
    }); // نهاية التحديث
    if (finished) HapticFeedback.mediumImpact(); // اهتزاز أقوى عند إكمال الدورة
    final p = await SharedPreferences.getInstance(); // نفتح المخزن المحلي
    await p.setInt(_todayKey(), _today); // نحفظ مجموع اليوم
  } // نهاية الدالة

  void _restart() => setState(() => _count = 0); // بدء دورة جديدة (تصفير السبحة)

  @override // نعيد تعريف البناء
  Widget build(BuildContext context) { // نبني الواجهة
    return Scaffold( // هيكل الشاشة
      appBar: AppBar( // الشريط العلوي
        title: const Text('التسبيح'), // العنوان
        actions: [ // أزرار الشريط
          IconButton(tooltip: 'دورة جديدة', onPressed: _restart, icon: const Icon(Icons.refresh_rounded)), // زر التصفير
        ], // نهاية الأزرار
      ), // نهاية الشريط
      body: Column(children: [ // ترتيب عمودي للمحتوى
        SizedBox( // شريط اختيار العبارة
          height: 52, // ارتفاع الشريط
          child: ListView.separated( // قائمة أفقية
            scrollDirection: Axis.horizontal, // اتجاه التمرير أفقي
            padding: const EdgeInsets.symmetric(horizontal: 16), // هوامش جانبية
            itemCount: phrases.length, // عدد العبارات
            separatorBuilder: (_, __) => const SizedBox(width: 6), // مسافة بين الأزرار
            itemBuilder: (context, i) => ChoiceChip( // زر اختيار العبارة
              label: Text(phrases[i]), // نص العبارة
              selected: _phrase == i, // هل هي المختارة
              onSelected: (_) => setState(() { // عند الاختيار
                _phrase = i; // نغيّر العبارة
                _count = 0; // ونبدأ دورة جديدة
              }), // نهاية الاختيار
              selectedColor: Islami.emerald, // لون الزر المختار
              labelStyle: TextStyle(color: _phrase == i ? Colors.white : Islami.ink2), // لون النص
              backgroundColor: Islami.paper, // لون الزر غير المختار
              side: BorderSide(color: Islami.line), // إطار الزر
              showCheckmark: false, // نخفي علامة الصح
            ), // نهاية الزر
          ), // نهاية القائمة
        ), // نهاية الشريط
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [ // صف اختيار عدد الخرز
          for (final t in targets) // نمر على الأهداف
            Padding( // مسافة حول كل زر
              padding: const EdgeInsets.symmetric(horizontal: 4), // هامش جانبي
              child: ChoiceChip( // زر الهدف
                label: Text('${Islami.ar(t)} خرزة'), // نص الزر
                selected: _target == t, // هل هو الهدف الحالي
                onSelected: (_) => setState(() { // عند الاختيار
                  _target = t; // نغيّر عدد الخرز
                  _count = 0; // ونبدأ دورة جديدة
                }), // نهاية الاختيار
                selectedColor: Islami.emeraldSoft, // لون المختار
                side: BorderSide(color: _target == t ? Islami.gold : Islami.line), // إطار ذهبي للمختار
                showCheckmark: false, // نخفي علامة الصح
              ), // نهاية الزر
            ), // نهاية الحشوة
        ]), // نهاية الصف
        const SizedBox(height: 18), // مسافة
        Text(phrases[_phrase], style: TextStyle(fontFamily: Islami.naskh, fontSize: 30, color: Islami.emerald)), // العبارة بخط كبير
        const Spacer(), // مساحة مرنة
        SubhaCounter( // السبحة نفسها
          key: ValueKey(_target), // مفتاح يعيد بناءها عند تغيير الهدف
          count: _count, // العدد الحالي
          total: _target, // عدد الخرز = الهدف
          onTap: _tap, // دالة الضغط
          size: 280, // مقاس كبير للتسبيح الحر
        ), // نهاية السبحة
        if (_count >= _target) // عند اكتمال الدورة نعرض زر البدء من جديد
          Padding( // مسافة حول الزر
            padding: const EdgeInsets.only(top: 12), // مسافة من الأعلى
            child: FilledButton(onPressed: _restart, child: const Text('ابدأ دورة جديدة')), // زر دورة جديدة
          ), // نهاية الحشوة
        const Spacer(), // مساحة مرنة
        Padding( // سطر مجموع اليوم
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), // هوامش
          child: Row(children: [ // صف النص والرقم
            Text('تسبيحات النهارده', style: TextStyle(color: Islami.ink2)), // التسمية
            const Spacer(), // مسافة مرنة
            Text(Islami.ar(_today), style: TextStyle(fontWeight: FontWeight.w700, color: Islami.emerald)), // مجموع اليوم
          ]), // نهاية الصف
        ), // نهاية الحشوة
      ]), // نهاية العمود
    ); // نهاية الهيكل
  } // نهاية البناء
} // نهاية الكلاس
