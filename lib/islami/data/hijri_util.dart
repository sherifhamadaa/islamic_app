import 'package:hijri/hijri_calendar.dart'; // مكتبة تحويل التاريخ الميلادي إلى هجري (جدول أم القرى)

const List<String> hijriMonthNames = [ // أسماء الأشهر الهجرية بالترتيب من ١ إلى ١٢
  'محرم', // الشهر الأول
  'صفر', // الشهر الثاني
  'ربيع الأول', // الشهر الثالث
  'ربيع الآخر', // الشهر الرابع
  'جمادى الأولى', // الشهر الخامس
  'جمادى الآخرة', // الشهر السادس
  'رجب', // الشهر السابع
  'شعبان', // الشهر الثامن
  'رمضان', // الشهر التاسع
  'شوال', // الشهر العاشر
  'ذو القعدة', // الشهر الحادي عشر
  'ذو الحجة', // الشهر الثاني عشر
]; // نهاية قائمة أسماء الأشهر الهجرية

const List<String> gregorianMonthNames = [ // أسماء الأشهر الميلادية بالترتيب
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', // الأشهر من ١ إلى ٦
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر', // الأشهر من ٧ إلى ١٢
]; // نهاية قائمة الأشهر الميلادية

const List<String> weekDaysFromSaturday = [ // أيام الأسبوع تبدأ بالسبت (ترتيب التقويم العربي)
  'السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', // الأيام السبعة
]; // نهاية قائمة الأيام

const Map<String, String> hijriOccasions = { // المناسبات الإسلامية المعروفة، المفتاح "الشهر-اليوم"
  '1-1': 'رأس السنة الهجرية', // أول محرم
  '1-10': 'يوم عاشوراء', // عاشر محرم
  '3-12': 'المولد النبوي الشريف', // ١٢ ربيع الأول
  '7-27': 'ذكرى الإسراء والمعراج', // ٢٧ رجب
  '8-15': 'ليلة النصف من شعبان', // ١٥ شعبان
  '9-1': 'أول أيام رمضان', // أول رمضان
  '10-1': 'عيد الفطر المبارك', // أول شوال
  '12-9': 'يوم عرفة', // ٩ ذو الحجة
  '12-10': 'عيد الأضحى المبارك', // ١٠ ذو الحجة
}; // نهاية المناسبات

class HijriDate { // تاريخ هجري بسيط (نفس أسماء حقول المكتبة حتى لا تتغير باقي الشاشات)
  const HijriDate(this.hYear, this.hMonth, this.hDay); // منشئ ثابت

  final int hYear; // السنة الهجرية
  final int hMonth; // الشهر الهجري من ١ إلى ١٢
  final int hDay; // اليوم من ١ إلى ٣٠
} // نهاية الكلاس

// بدايات الشهور المعتمدة من دار الإفتاء المصرية (الرؤية الشرعية): السنة*12+الشهر -> أول يوم ميلادي
// المصدر: بيانات دار الإفتاء حول رؤية هلال جمادى الأولى وجمادى الآخرة 1448، ورجب 1448 تقدير فلكي (يُحدّث بعد إعلان الدار)
final Map<int, DateTime> _egyptMonthStarts = { // خريطة المراجع الرسمية
  1448 * 12 + 5: DateTime(2026, 10, 12), // جمادى الأولى 1448 = الإثنين ١٢ أكتوبر 2026 (إعلان رسمي)
  1448 * 12 + 6: DateTime(2026, 11, 11), // جمادى الآخرة 1448 = الأربعاء ١١ نوفمبر 2026 (إعلان رسمي)
  1448 * 12 + 7: DateTime(2026, 12, 10), // رجب 1448 = الخميس ١٠ ديسمبر 2026 (تقدير فلكي، يُعدّل عند إعلان الدار)
}; // نهاية المراجع

DateTime _umalquraStart(int year, int month) { // أول يوم في الشهر حسب جدول أم القرى (احتياطي)
  final d = HijriCalendar().hijriToGregorian(year, month, 1); // تحويل المكتبة
  return DateTime(d.year, d.month, d.day); // نحذف الوقت ونُبقي التاريخ فقط
} // نهاية الدالة

int _shiftFor(int idx) { // فرق الأيام بين دار الإفتاء وأم القرى عند أقرب مرجع (يُطبَّق على الشهور خارج المراجع)
  final keys = _egyptMonthStarts.keys.toList()..sort(); // أرقام الشهور المرجعية مرتبة
  final anchor = idx > keys.last ? keys.last : keys.first; // بعد آخر مرجع نستخدم الأخير، وقبل أول مرجع نستخدم الأول
  final y = (anchor - 1) ~/ 12; // سنة المرجع
  final m = anchor - y * 12; // شهر المرجع
  return _egyptMonthStarts[anchor]!.difference(_umalquraStart(y, m)).inDays; // الفرق بالأيام
} // نهاية الدالة

DateTime hijriMonthStart(int year, int month) { // أول يوم ميلادي في الشهر الهجري حسب دار الإفتاء
  final idx = year * 12 + month; // رقم الشهر المتسلسل
  final known = _egyptMonthStarts[idx]; // هل الشهر مرجعي؟
  if (known != null) return known; // نعم: نرجع التاريخ الرسمي
  final uq = _umalquraStart(year, month); // وإلا نبدأ من أم القرى
  return uq.add(Duration(days: _shiftFor(idx))); // ونطبّق فرق دار الإفتاء
} // نهاية الدالة

HijriDate hijriOf(DateTime date) { // يحوّل تاريخًا ميلاديًا إلى هجري (يتغير عند منتصف الليل)
  final day = DateTime(date.year, date.month, date.day); // نحذف الوقت فيكون التغيير عند منتصف الليل
  HijriCalendar.setLocal('ar'); // لغة المكتبة (للحساب الأولي فقط)
  final guess = HijriCalendar.fromDate(day); // تخمين أولي بأم القرى
  var idx = guess.hYear * 12 + guess.hMonth + 1; // نبدأ من الشهر التالي للتخمين
  for (var k = 0; k < 4; k++, idx--) { // نجرب الشهر التالي ثم الحالي ثم السابق
    final y = (idx - 1) ~/ 12; // السنة
    final m = idx - y * 12; // الشهر
    final start = hijriMonthStart(y, m); // أول يوم فيه
    if (!day.isBefore(start)) return HijriDate(y, m, day.difference(start).inDays + 1); // أول شهر بدايته قبل اليوم هو شهرنا
  } // نهاية التجربة
  return HijriDate(guess.hYear, guess.hMonth, guess.hDay); // احتياط نادر
} // نهاية الدالة

int hijriMonthLength(int year, int month) { // عدد أيام الشهر (٢٩ أو ٣٠) من الفرق بين بداية الشهر وبداية التالي
  final ny = month == 12 ? year + 1 : year; // سنة الشهر التالي
  final nm = month == 12 ? 1 : month + 1; // رقم الشهر التالي
  return hijriMonthStart(ny, nm).difference(hijriMonthStart(year, month)).inDays; // الفرق بالأيام
} // نهاية الدالة

DateTime hijriToDate(int year, int month, int day) => hijriMonthStart(year, month).add(Duration(days: day - 1)); // يحول تاريخًا هجريًا إلى ميلادي
