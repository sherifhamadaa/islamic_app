import 'package:flutter/material.dart'; // أدوات واجهة فلاتر الأساسية

import '../data/hijri_util.dart'; // دوال التاريخ الهجري وأسماء الأشهر والمناسبات
import '../theme.dart'; // ألوان التطبيق ودالة الأرقام العربية

class HijriCalendarScreen extends StatefulWidget { // شاشة التقويم الهجري الشهري
  const HijriCalendarScreen({super.key}); // منشئ ثابت بلا معاملات

  @override // نعيد تعريف دالة إنشاء الحالة
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState(); // ننشئ كائن الحالة
} // نهاية الكلاس

class _HijriCalendarScreenState extends State<HijriCalendarScreen> { // حالة الشاشة (الشهر المعروض)
  late int _year; // السنة الهجرية المعروضة
  late int _month; // الشهر الهجري المعروض (١ إلى ١٢)
  late final int _todayYear; // سنة اليوم الهجرية لتمييز اليوم الحالي
  late final int _todayMonth; // شهر اليوم الهجري
  late final int _todayDay; // يوم اليوم الهجري

  @override // نعيد تعريف دالة التهيئة
  void initState() { // تُنفذ مرة عند فتح الشاشة
    super.initState(); // نستدعي تهيئة الأب أولًا
    final now = hijriOf(DateTime.now()); // نحسب تاريخ اليوم الهجري
    _todayYear = now.hYear; // نحفظ سنة اليوم
    _todayMonth = now.hMonth; // نحفظ شهر اليوم
    _todayDay = now.hDay; // نحفظ يوم اليوم
    _year = now.hYear; // نبدأ بعرض سنة اليوم
    _month = now.hMonth; // ونبدأ بعرض شهر اليوم
  } // نهاية التهيئة

  void _shift(int delta) { // ننتقل شهرًا للأمام (+١) أو للخلف (-١)
    setState(() { // نحدّث الشاشة بعد تغيير الشهر
      _month += delta; // نغيّر رقم الشهر
      if (_month > 12) { // إذا تجاوزنا ذو الحجة
        _month = 1; // نرجع إلى محرم
        _year++; // وننتقل إلى السنة التالية
      } else if (_month < 1) { // وإذا رجعنا قبل محرم
        _month = 12; // نذهب إلى ذو الحجة
        _year--; // وإلى السنة السابقة
      } // نهاية فحص حدود الشهر
    }); // نهاية التحديث
  } // نهاية دالة التنقل

  void _goToday() => setState(() { // زر "اليوم" يرجعنا للشهر الحالي
        _year = _todayYear; // نعيد السنة لسنة اليوم
        _month = _todayMonth; // ونعيد الشهر لشهر اليوم
      }); // نهاية الدالة

  String _gregorianRange() { // نص يوضح الأشهر الميلادية التي يغطيها الشهر الهجري
    final first = hijriToDate(_year, _month, 1); // أول يوم في الشهر بالميلادي
    final last = hijriToDate(_year, _month, hijriMonthLength(_year, _month)); // آخر يوم في الشهر بالميلادي
    final a = gregorianMonthNames[first.month - 1]; // اسم الشهر الميلادي لأول يوم
    final b = gregorianMonthNames[last.month - 1]; // اسم الشهر الميلادي لآخر يوم
    final months = a == b ? a : '$a - $b'; // نكتب شهرًا واحدًا أو شهرين
    return '$months ${Islami.ar(last.year)} م'; // نضيف السنة الميلادية والحرف م
  } // نهاية الدالة

  void _showDay(int day) { // نعرض ورقة سفلية بالتاريخ الميلادي المقابل ليوم مضغوط
    final g = hijriToDate(_year, _month, day); // نحوّل اليوم الهجري إلى ميلادي
    final weekday = weekDaysFromSaturday[(g.weekday + 1) % 7]; // نحسب اسم اليوم (السبت أول القائمة)
    final occasion = hijriOccasions['$_month-$day']; // نبحث عن مناسبة في هذا اليوم
    showModalBottomSheet<void>( // نعرض الورقة السفلية
      context: context, // سياق الشاشة الحالية
      backgroundColor: Islami.paper, // لون خلفية الورقة
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))), // حواف علوية مدورة
      builder: (_) => Padding( // محتوى الورقة
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 30), // هوامش داخلية
        child: Column( // نرتب العناصر عموديًا
          mainAxisSize: MainAxisSize.min, // الارتفاع على قدر المحتوى
          crossAxisAlignment: CrossAxisAlignment.start, // محاذاة لبداية السطر
          children: [ // عناصر الورقة
            Text('$weekday ${Islami.ar(day)} ${hijriMonthNames[_month - 1]} ${Islami.ar(_year)} هـ', // التاريخ الهجري كاملًا
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Islami.ink)), // نمط الخط
            const SizedBox(height: 6), // مسافة رأسية صغيرة
            Text('الموافق ${Islami.ar(g.day)} ${gregorianMonthNames[g.month - 1]} ${Islami.ar(g.year)} م', // التاريخ الميلادي المقابل
                style: TextStyle(fontSize: 15, color: Islami.ink2)), // نمط الخط
            if (occasion != null) ...[ // إذا كان اليوم مناسبة نعرضها
              const SizedBox(height: 10), // مسافة قبل المناسبة
              Text(occasion, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Islami.gold)), // اسم المناسبة بالذهبي
            ], // نهاية شرط المناسبة
          ], // نهاية العناصر
        ), // نهاية العمود
      ), // نهاية الحشوة
    ); // نهاية عرض الورقة
  } // نهاية الدالة

  @override // نعيد تعريف دالة البناء
  Widget build(BuildContext context) { // نبني واجهة الشاشة
    final length = hijriMonthLength(_year, _month); // عدد أيام الشهر المعروض
    final firstWeekday = hijriToDate(_year, _month, 1).weekday; // رقم يوم الأسبوع لأول الشهر (الإثنين=١ ... الأحد=٧)
    final offset = (firstWeekday + 1) % 7; // عدد الخانات الفارغة قبل اليوم الأول (السبت=٠)
    final cells = offset + length; // إجمالي الخانات المطلوبة في الشبكة
    final occasions = [ // قائمة مناسبات الشهر الحالي مرتبة باليوم
      for (var d = 1; d <= length; d++) // نمر على كل أيام الشهر
        if (hijriOccasions['$_month-$d'] != null) (d, hijriOccasions['$_month-$d']!), // نضيف اليوم واسم المناسبة
    ]; // نهاية القائمة
    return Scaffold( // هيكل الشاشة
      appBar: AppBar( // الشريط العلوي
        title: const Text('التقويم الهجري'), // عنوان الشاشة
        actions: [ // أزرار الشريط
          TextButton(onPressed: _goToday, child: const Text('اليوم')), // زر العودة إلى اليوم
        ], // نهاية الأزرار
      ), // نهاية الشريط
      body: ListView( // قائمة قابلة للتمرير تحتوي كل المحتوى
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), // هوامش القائمة
        children: [ // عناصر القائمة
          Row(children: [ // صف التنقل بين الأشهر
            IconButton(onPressed: () => _shift(-1), icon: Icon(Icons.chevron_right_rounded, color: Islami.emerald)), // السابق (يمين في RTL)
            Expanded( // عنوان الشهر في المنتصف
              child: Column(children: [ // سطران: الهجري والميلادي
                Text('${hijriMonthNames[_month - 1]} ${Islami.ar(_year)} هـ', // اسم الشهر الهجري والسنة
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Islami.ink)), // نمط العنوان
                Text(_gregorianRange(), style: TextStyle(fontSize: 12.5, color: Islami.ink3)), // الأشهر الميلادية المقابلة
              ]), // نهاية العمود
            ), // نهاية Expanded
            IconButton(onPressed: () => _shift(1), icon: Icon(Icons.chevron_left_rounded, color: Islami.emerald)), // التالي (يسار في RTL)
          ]), // نهاية صف التنقل
          const SizedBox(height: 12), // مسافة بعد العنوان
          Row(children: [ // صف أسماء أيام الأسبوع
            for (final d in weekDaysFromSaturday) // نمر على الأيام السبعة
              Expanded( // كل يوم يأخذ عرضًا متساويًا
                child: Center( // نوسّط الاسم
                  child: Text(d, // اسم اليوم
                      style: TextStyle(fontSize: 11.5, color: d == 'الجمعة' ? Islami.gold : Islami.ink3, fontWeight: FontWeight.w600)), // الجمعة بالذهبي
                ), // نهاية التوسيط
              ), // نهاية Expanded
          ]), // نهاية صف الأيام
          const SizedBox(height: 6), // مسافة قبل الشبكة
          GridView.count( // شبكة أيام الشهر
            crossAxisCount: 7, // سبعة أعمدة بعدد أيام الأسبوع
            shrinkWrap: true, // الشبكة بحجم محتواها داخل القائمة
            physics: const NeverScrollableScrollPhysics(), // نمنع تمرير الشبكة لأن القائمة تتمرر
            childAspectRatio: 0.82, // نسبة عرض الخانة إلى ارتفاعها
            children: [ // خانات الشبكة
              for (var i = 0; i < cells; i++) // نمر على كل الخانات
                if (i < offset) // الخانات الفارغة قبل اليوم الأول
                  const SizedBox.shrink() // خانة فارغة
                else // خانات الأيام الفعلية
                  _dayCell(i - offset + 1), // نبني خانة اليوم برقمه
            ], // نهاية الخانات
          ), // نهاية الشبكة
          if (occasions.isNotEmpty) ...[ // إذا كان في الشهر مناسبات نعرضها
            const SizedBox(height: 16), // مسافة قبل قسم المناسبات
            Text('مناسبات الشهر', style: TextStyle(fontWeight: FontWeight.w700, color: Islami.ink)), // عنوان القسم
            const SizedBox(height: 8), // مسافة صغيرة
            for (final (d, name) in occasions) // نمر على كل مناسبة
              ListTile( // سطر المناسبة
                dense: true, // حجم مضغوط
                leading: Icon(Icons.star_rounded, color: Islami.gold, size: 20), // نجمة ذهبية
                title: Text(name), // اسم المناسبة
                trailing: Text('${Islami.ar(d)} ${hijriMonthNames[_month - 1]}', style: TextStyle(color: Islami.ink3)), // يوم المناسبة
                onTap: () => _showDay(d), // الضغط يعرض تفاصيل اليوم
              ), // نهاية السطر
          ], // نهاية قسم المناسبات
        ], // نهاية عناصر القائمة
      ), // نهاية القائمة
    ); // نهاية الهيكل
  } // نهاية دالة البناء

  Widget _dayCell(int day) { // نبني خانة يوم واحد
    final isToday = _year == _todayYear && _month == _todayMonth && day == _todayDay; // هل هذا هو اليوم الحالي؟
    final g = hijriToDate(_year, _month, day); // اليوم الميلادي المقابل
    final isFriday = g.weekday == DateTime.friday; // هل اليوم جمعة؟
    final hasOccasion = hijriOccasions['$_month-$day'] != null; // هل فيه مناسبة؟
    return InkWell( // خانة قابلة للضغط
      onTap: () => _showDay(day), // الضغط يعرض تفاصيل اليوم
      borderRadius: BorderRadius.circular(14), // حواف دائرية لتأثير الضغط
      child: Container( // صندوق الخانة
        margin: const EdgeInsets.all(2), // مسافة بين الخانات
        decoration: BoxDecoration( // شكل الصندوق
          color: isToday ? Islami.emerald : null, // اليوم الحالي بخلفية خضراء
          borderRadius: BorderRadius.circular(14), // حواف دائرية
          border: hasOccasion && !isToday ? Border.all(color: Islami.gold) : null, // إطار ذهبي للمناسبات
        ), // نهاية الشكل
        child: Column( // رقمان: هجري كبير وميلادي صغير
          mainAxisAlignment: MainAxisAlignment.center, // توسيط عمودي
          children: [ // محتوى الخانة
            Text(Islami.ar(day), // رقم اليوم الهجري
                style: TextStyle( // نمط الرقم
                    fontSize: 17, // حجم كبير
                    fontWeight: FontWeight.w700, // خط عريض
                    color: isToday ? Colors.white : (isFriday ? Islami.gold : Islami.ink))), // لون حسب نوع اليوم
            Text(Islami.ar(g.day), // رقم اليوم الميلادي
                style: TextStyle(fontSize: 10.5, color: isToday ? Islami.onEmeraldMuted : Islami.ink3)), // نمط صغير
          ], // نهاية المحتوى
        ), // نهاية العمود
      ), // نهاية الصندوق
    ); // نهاية الخانة
  } // نهاية دالة الخانة
} // نهاية كلاس الحالة
