# إسلامي (islamic_app) — ملف ملاحظات المشروع

الغرض: مرجع سريع بدل إعادة قراءة الكود. الكود كله عليه تعليق عربي لكل سطر في الملفات الجديدة.

## البنية (lib/islami)
- `data/quran_data.dart`: المصحف (Ayah/SurahInfo/QuranData) + البحث: `normalize`, `searchAyat`, `find`.
- `data/tafsir_data.dart`: التفسير الميسر من `assets/islami/tafsir_muyassar.json` (`TafsirData.load().textFor(surah, ayah)`).
- `data/hijri_util.dart`: `hijriOf(date)`, `hijriMonthNames`, `hijriOccasions` (حزمة hijri = أم القرى، قد تختلف يوم عن دار الإفتاء).
- `data/adhkar_progress.dart`: حفظ مكان التوقف في الأذكار (SharedPreferences، مفتاح لكل قسم، صالح لليوم فقط).
- `data/content_data.dart`: أحاديث وأذكار؛ قسم الصباح/المساء مفصولان (ids 29 و 1029).
- `screens/home_screen.dart`: الرئيسية؛ كارت الهجري يتغير عند منتصف الليل ويفتح `HijriCalendarScreen`.
- `screens/hijri_calendar_screen.dart`: تقويم شهري، تنقل بين الأشهر، المناسبات.
- `widgets/subha_counter.dart`: سبحة؛ عدد الخرز = `total` (تكرار الذكر).
- `screens/tasbeeh_screen.dart`: التسبيح (اختيار 33/99/100 خرزة)، مجموع اليوم محفوظ.
- `screens/adhkar_screen.dart`: الأذكار + كروت «استمرار القراءة» + القارئ.
- `screens/mushaf_screen.dart`: المصحف؛ ضغط على آية = تظليل + تفسير (bottom sheet)؛ تكبير/تصغير بإصبعين (14–40) محفوظ بمفتاح `islami_mushaf_font`.
- `screens/mushaf_index_screen.dart`: فهرس + بحث بالسورة أو نص الآية أو `سورة:آية`.
- `screens/misc_screens.dart`: MoreScreen فقط (+ export لـ TasbeehScreen).

## حلول البناء (لا تُحذف)
- `dependency_overrides: shared_preferences_android: 2.4.28`
- `android/gradle.properties`: `kotlin.incremental=false` (pub cache على C: والمشروع على D:)
- `minSdk = maxOf(24, ...)`، ولا يوجد `assets/images/` في pubspec.
- الـ splash: أيقونة شفافة + نفس لون الخلفية (Android 12+ لا يمكن إزالتها بالكامل).

## مواقيت الصلاة
adhan: Egyptian method + Shafi، التعديلات مصفّرة؛ طابقت جدول الهيئة المصرية (بني سويف).

## مفاتيح التخزين
`islami_mushaf_font`, `islami_adhkar_progress_<id>`, `islami_tasbeeh_<y>_<m>_<d>`.

## تنبيهات
- ترخيص التفسير الميسر ومصحف KFGQPC لم يُتحقق منه (يلزم قبل النشر).
- `google-services.json` و`firebase_options.dart` فيهم مفاتيح Firebase (ضعها خارج الريبو العام أو قيّد المفاتيح).
- لم يُختبر على الجهاز بعد: السبحة، التفسير، التكبير، البحث، استمرار القراءة، التقويم الهجري.

## قائمة المتبقي
تمركز الصفحات القصيرة، اختبار الحلقة بجهازين، القبلة، الوضع الليلي، الروابط العميقة، الصوت، مراجعة التجويد.
