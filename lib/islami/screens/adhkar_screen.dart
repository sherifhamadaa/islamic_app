import 'package:flutter/material.dart'; // أدوات واجهة فلاتر
import 'package:flutter/services.dart'; // الاهتزاز عند إكمال ذكر

import '../data/adhkar_progress.dart'; // حفظ واستعادة مكان التوقف
import '../data/content_data.dart'; // بيانات الأذكار
import '../theme.dart'; // ألوان التطبيق
import '../widgets/subha_counter.dart'; // السبحة (عدد الخرز = تكرار الذكر)

bool _isFeatured(String title) => // هل القسم من الأقسام المميزة أعلى الشاشة؟
    ContentData.featuredAdhkar.contains(title) || title.startsWith('الأذكار بعد السلام'); // مميز إذا في القائمة أو أذكار بعد السلام

int _featuredOrder(String title) { // ترتيب ظهور الأقسام المميزة
  final i = ContentData.featuredAdhkar.indexOf(title); // موضع القسم في قائمة الترتيب
  return i < 0 ? ContentData.featuredAdhkar.length : i; // غير الموجود يذهب للنهاية
} // نهاية الدالة

IconData _featuredIcon(String title) => switch (title) { // أيقونة كل قسم مميز
      'أذكار الصباح' => Icons.wb_sunny_outlined, // شمس للصباح
      'أذكار المساء' => Icons.nights_stay_outlined, // قمر للمساء
      'أذكار النوم' => Icons.bedtime_outlined, // نوم
      'أذكار الاستيقاظ من النوم' => Icons.alarm_rounded, // استيقاظ
      _ => Icons.auto_awesome_outlined, // الباقي
    }; // نهاية التحويل

class AdhkarScreen extends StatefulWidget { // شاشة الأذكار والأدعية
  const AdhkarScreen({super.key}); // منشئ ثابت

  @override // نعيد تعريف إنشاء الحالة
  State<AdhkarScreen> createState() => _AdhkarScreenState(); // ننشئ الحالة
} // نهاية الكلاس

class _AdhkarScreenState extends State<AdhkarScreen> { // حالة الشاشة
  List<DhikrSection>? _all; // كل أقسام الأذكار بعد التحميل
  final Map<int, AdhkarProgress> _progress = {}; // تقدم القراءة المحفوظ لكل قسم (حسب رقم القسم)

  @override // نعيد تعريف التهيئة
  void initState() { // تُنفذ عند فتح الشاشة
    super.initState(); // تهيئة الأب
    _load(); // نحمّل الأقسام والتقدم المحفوظ
  } // نهاية التهيئة

  Future<void> _load() async { // تحمّل الأقسام ثم تقرأ التقدم
    final all = await ContentData.adhkar(); // نحمّل الأقسام من الملف
    final found = <int, AdhkarProgress>{}; // خريطة التقدم الذي سنجده
    for (final s in all) { // نمر على كل قسم
      final p = await AdhkarProgressStore.load(s.id, s.items.length); // نقرأ تقدم هذا القسم
      if (p != null) found[s.id] = p; // نحفظه إذا وُجد
    } // نهاية الحلقة
    if (!mounted) return; // نتوقف إذا أُغلقت الشاشة
    setState(() { // نحدّث الشاشة
      _all = all; // نخزن الأقسام
      _progress // نفرغ التقدم القديم
        ..clear() // مسح
        ..addAll(found); // ثم نضيف الجديد
    }); // نهاية التحديث
  } // نهاية الدالة

  Future<void> _open(DhikrSection s, {AdhkarProgress? resume}) async { // نفتح قارئ قسم (من البداية أو من التقدم)
    await Navigator.push(context, MaterialPageRoute(builder: (_) => DhikrReader(section: s, resume: resume))); // ننتظر الرجوع
    _load(); // نعيد قراءة التقدم بعد الرجوع
  } // نهاية الدالة

  @override // نعيد تعريف البناء
  Widget build(BuildContext context) { // نبني الواجهة
    final all = _all; // الأقسام المحمّلة
    return Scaffold( // هيكل الشاشة
      appBar: AppBar(title: const Text('الأذكار والأدعية')), // الشريط العلوي
      body: all == null // أثناء التحميل
          ? Center(child: CircularProgressIndicator(color: Islami.emerald)) // مؤشر تحميل
          : _body(all), // وبعد التحميل نبني المحتوى
    ); // نهاية الهيكل
  } // نهاية البناء

  Widget _body(List<DhikrSection> all) { // محتوى الشاشة بعد التحميل
    final featured = all.where((s) => _isFeatured(s.title)).toList() // الأقسام المميزة
      ..sort((a, b) => _featuredOrder(a.title).compareTo(_featuredOrder(b.title))); // مرتبة بقائمة الترتيب
    final rest = all.where((s) => !_isFeatured(s.title) && s.items.isNotEmpty).toList(); // باقي الأبواب
    final resumable = [for (final s in all) if (_progress.containsKey(s.id)) s]; // الأقسام التي يمكن استكمالها
    return ListView( // قائمة قابلة للتمرير
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), // هوامش القائمة
      children: [ // العناصر
        for (final s in resumable) // لكل قسم له تقدم محفوظ
          Padding( // مسافة تحت الكارت
            padding: const EdgeInsets.only(bottom: 10), // مسافة سفلية
            child: Card2( // كارت استمرار القراءة
              color: Islami.emeraldSoft, // لون خلفية هادئ
              onTap: () => _open(s, resume: _progress[s.id]), // الضغط يفتح من مكان التوقف
              child: Row(children: [ // أيقونة ونصوص وسهم
                Icon(Icons.play_circle_fill_rounded, color: Islami.emerald, size: 30), // أيقونة تشغيل
                const SizedBox(width: 12), // مسافة
                Expanded( // النصوص تأخذ المساحة المتبقية
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ // سطران
                    Text('استمرار القراءة · ${s.title}', // عنوان الكارت
                        style: TextStyle(fontWeight: FontWeight.w700, color: Islami.ink)), // نمط العنوان
                    Text('وقفت عند الذكر ${Islami.ar(_progress[s.id]!.index + 1)} من ${Islami.ar(s.items.length)}', // مكان التوقف
                        style: TextStyle(fontSize: 12.5, color: Islami.ink3)), // نمط صغير
                  ]), // نهاية العمود
                ), // نهاية Expanded
                Icon(Icons.chevron_left_rounded, color: Islami.ink3), // سهم الدخول
              ]), // نهاية الصف
            ), // نهاية الكارت
          ), // نهاية الحشوة
        GridView.count( // شبكة الأقسام المميزة
          crossAxisCount: 2, // عمودان
          shrinkWrap: true, // بحجم المحتوى
          physics: const NeverScrollableScrollPhysics(), // بدون تمرير داخلي
          mainAxisSpacing: 10, // مسافة رأسية بين الكروت
          crossAxisSpacing: 10, // مسافة أفقية بين الكروت
          childAspectRatio: 1.7, // نسبة الكارت
          children: [ // الكروت
            for (final s in featured) // لكل قسم مميز
              Card2( // كارت القسم
                color: s.title == 'أذكار الصباح' // لون الصباح
                    ? Islami.emerald // أخضر
                    : s.title == 'أذكار المساء' // لون المساء
                        ? Islami.emeraldDeep // أخضر غامق
                        : Islami.paper, // لون عادي لباقي الأقسام
                onTap: () => _open(s), // الضغط يفتح القسم من البداية
                child: Column( // محتوى الكارت
                  crossAxisAlignment: CrossAxisAlignment.start, // محاذاة للبداية
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // أيقونة أعلى وعنوان أسفل
                  children: [ // العناصر
                    Icon(_featuredIcon(s.title), // أيقونة القسم
                        color: s.title == 'أذكار الصباح' || s.title == 'أذكار المساء' ? Islami.goldSoft : Islami.gold), // لونها
                    Text(s.title, // عنوان القسم
                        style: TextStyle( // نمط العنوان
                            fontWeight: FontWeight.w700, // عريض
                            color: s.title == 'أذكار الصباح' || s.title == 'أذكار المساء' ? Colors.white : Islami.ink)), // لونه
                  ], // نهاية العناصر
                ), // نهاية العمود
              ), // نهاية الكارت
          ], // نهاية الكروت
        ), // نهاية الشبكة
        const Padding( // عنوان قائمة الأبواب
          padding: EdgeInsets.fromLTRB(4, 22, 4, 8), // هوامش
          child: Text('كل أبواب حصن المسلم', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)), // النص
        ), // نهاية الحشوة
        Card2( // كارت قائمة الأبواب
          padding: EdgeInsets.zero, // بدون هوامش داخلية
          child: Column(children: [ // الأبواب عموديًا
            for (final s in rest) // لكل باب
              ListTile( // سطر الباب
                dense: true, // مضغوط
                title: Text(s.title, style: const TextStyle(fontSize: 14)), // اسم الباب
                trailing: Text(Islami.ar(s.items.length), style: TextStyle(color: Islami.ink3)), // عدد أذكاره
                onTap: () => _open(s), // فتح الباب
              ), // نهاية السطر
          ]), // نهاية العمود
        ), // نهاية الكارت
      ], // نهاية العناصر
    ); // نهاية القائمة
  } // نهاية دالة المحتوى
} // نهاية كلاس الحالة

class DhikrReader extends StatefulWidget { // قارئ الأذكار ذكرًا ذكرًا مع السبحة
  const DhikrReader({super.key, required this.section, this.resume}); // منشئ القارئ

  final DhikrSection section; // القسم المعروض
  final AdhkarProgress? resume; // مكان الاستكمال (اختياري)

  @override // نعيد تعريف إنشاء الحالة
  State<DhikrReader> createState() => _DhikrReaderState(); // ننشئ الحالة
} // نهاية الكلاس

class _DhikrReaderState extends State<DhikrReader> { // حالة القارئ
  late final PageController _controller; // متحكم التنقل بين الأذكار
  late final List<int> _counts; // أعداد القراءة لكل ذكر
  late int _index; // رقم الذكر الحالي

  @override // نعيد تعريف التهيئة
  void initState() { // تُنفذ عند فتح القارئ
    super.initState(); // تهيئة الأب
    final r = widget.resume; // التقدم المحفوظ إن وُجد
    _counts = r == null ? List.filled(widget.section.items.length, 0) : List<int>.of(r.counts); // نبدأ من الصفر أو من المحفوظ
    _index = r?.index ?? 0; // نبدأ من الذكر المحفوظ أو الأول
    _controller = PageController(initialPage: _index); // نفتح الصفحة المحفوظة مباشرة
  } // نهاية التهيئة

  @override // نعيد تعريف التخلص من الموارد
  void dispose() { // تُنفذ عند الإغلاق
    _controller.dispose(); // نحرر المتحكم
    super.dispose(); // تنفيذ الأب
  } // نهاية الدالة

  bool get _allDone { // هل أنهى المستخدم كل الأذكار؟
    final items = widget.section.items; // أذكار القسم
    for (var i = 0; i < items.length; i++) { // نفحص كل ذكر
      if (_counts[i] < items[i].repeat) return false; // يوجد ذكر ناقص
    } // نهاية الفحص
    return true; // الكل مكتمل
  } // نهاية الدالة

  void _persist() { // نحفظ مكان التوقف أو نمسحه عند الانتهاء
    if (_allDone) { // إذا أنهى القسم كله
      AdhkarProgressStore.clear(widget.section.id); // نمسح التقدم فلا يظهر زر الاستمرار
    } else { // وإلا
      AdhkarProgressStore.save(widget.section.id, _index, _counts); // نحفظ المكان والأعداد
    } // نهاية الشرط
  } // نهاية الدالة

  void _tap() { // عند ضغط خرزة
    final item = widget.section.items[_index]; // الذكر الحالي
    if (_counts[_index] >= item.repeat) return; // اكتمل هذا الذكر فلا نزيد
    setState(() => _counts[_index] = _counts[_index] + 1); // نزيد العدد بواحد
    if (_counts[_index] >= item.repeat) HapticFeedback.mediumImpact(); // اهتزاز أقوى عند إكمال الذكر
    _persist(); // نحفظ المكان
    if (_counts[_index] >= item.repeat && _index < widget.section.items.length - 1) { // إذا اكتمل وبقي ذكر تالٍ
      Future.delayed(const Duration(milliseconds: 450), () { // ننتظر قليلًا ليرى المستخدم الإكمال
        if (mounted) _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut); // ننتقل للذكر التالي
      }); // نهاية التأخير
    } // نهاية الشرط
  } // نهاية الدالة

  @override // نعيد تعريف البناء
  Widget build(BuildContext context) { // نبني الواجهة
    final items = widget.section.items; // أذكار القسم
    return Scaffold( // هيكل الشاشة
      appBar: AppBar(title: Text(widget.section.title, style: const TextStyle(fontSize: 15))), // عنوان القسم
      body: Column(children: [ // ترتيب عمودي
        Padding( // سطر رقم الذكر
          padding: const EdgeInsets.symmetric(horizontal: 20), // هوامش جانبية
          child: Row(children: [ // صف النص
            Text('الذكر ${Islami.ar(_index + 1)} من ${Islami.ar(items.length)}', style: TextStyle(color: Islami.ink3, fontSize: 13)), // الترتيب
            const Spacer(), // مسافة مرنة
          ]), // نهاية الصف
        ), // نهاية الحشوة
        Padding( // شريط التقدم
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0), // هوامش
          child: LinearProgressIndicator( // الشريط
            value: (_index + 1) / items.length, // نسبة التقدم
            color: Islami.gold, // لونه
            backgroundColor: Islami.line, // خلفيته
            minHeight: 3, // سُمكه
          ), // نهاية الشريط
        ), // نهاية الحشوة
        Expanded( // نص الذكر يأخذ المساحة المتبقية
          child: PageView.builder( // تنقل بالسحب بين الأذكار
            controller: _controller, // المتحكم
            itemCount: items.length, // عدد الأذكار
            onPageChanged: (i) { // عند تغيير الصفحة
              setState(() => _index = i); // نحدّث الرقم الحالي
              _persist(); // نحفظ مكان التوقف الجديد
            }, // نهاية التغيير
            itemBuilder: (context, i) { // نبني صفحة ذكر
              final it = items[i]; // الذكر
              return SingleChildScrollView( // يتمرر لو النص طويل
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 12), // هوامش
                child: Column(children: [ // النص والملاحظات
                  Text(it.text, // نص الذكر
                      textAlign: TextAlign.center, // توسيط
                      style: TextStyle(fontFamily: Islami.naskh, fontSize: 24, height: 1.9, color: Islami.emerald)), // خط نسخ كبير
                  if (it.notes.isNotEmpty) ...[ // إذا كان للذكر ملاحظات (فضل/تخريج)
                    const SizedBox(height: 16), // مسافة
                    for (final n in it.notes) // لكل ملاحظة
                      Padding( // مسافة تحتها
                        padding: const EdgeInsets.only(bottom: 6), // مسافة سفلية
                        child: Text(n, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Islami.ink3, height: 1.7)), // نصها
                      ), // نهاية الحشوة
                  ], // نهاية الملاحظات
                ]), // نهاية العمود
              ); // نهاية الصفحة
            }, // نهاية البناء
          ), // نهاية PageView
        ), // نهاية Expanded
        Padding( // مساحة السبحة
          padding: const EdgeInsets.only(bottom: 18, top: 4), // هوامش
          child: SizedBox( // عرض كامل لوضع زر الإعادة جانبًا
            width: double.infinity, // أقصى عرض
            child: Stack(alignment: Alignment.center, children: [ // السبحة في الوسط وزر الإعادة جانبها
              SubhaCounter( // السبحة
                key: ValueKey('${widget.section.id}-$_index'), // مفتاح يعيد بناءها لكل ذكر
                count: _counts[_index], // العدد الحالي
                total: items[_index].repeat, // عدد الخرز = تكرار الذكر
                onTap: _tap, // الضغط
                size: 236, // المقاس
              ), // نهاية السبحة
              Positioned( // موضع زر الإعادة
                bottom: 0, // أسفل
                left: 14, // يسار
                child: IconButton( // زر
                  tooltip: 'إعادة العدّ', // تلميح
                  onPressed: () { // عند الضغط
                    setState(() => _counts[_index] = 0); // نصفّر عداد هذا الذكر
                    _persist(); // نحفظ
                  }, // نهاية الضغط
                  icon: Icon(Icons.restart_alt_rounded, color: Islami.ink3), // أيقونة الإعادة
                ), // نهاية الزر
              ), // نهاية Positioned
            ]), // نهاية Stack
          ), // نهاية الصندوق
        ), // نهاية الحشوة
      ]), // نهاية العمود
    ); // نهاية الهيكل
  } // نهاية البناء
} // نهاية كلاس الحالة
