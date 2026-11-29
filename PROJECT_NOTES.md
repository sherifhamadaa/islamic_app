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

## تحديث 2026-11-29
- Pinch zoom في المصحف: `Listener` على الـ PageView (مش GestureDetector) + إيقاف سكرول الصفحات وقت الـ pinch.
- المزيد: اتشالت كارت "مجاني وبدون إعلانات"؛ المصادر في زر "مصادر التطبيق". أضفنا "قصص الأنبياء والقرآن للأطفال" وقسم "النافذة العائمة" (مفتاح `islami_overlay_on`، محتاج صلاحية العرض فوق التطبيقات).
- الحلقة: حذف الحلقة للمالك فقط، وخانة أجزاء لكل شخص 1..30 (تحقق في الواجهة والـ repository والـ rules).
- **لازم تنشر `firestore.rules` من Firebase console** وإلا الحذف و تحقق 1..30 مش هيشتغلوا.
- السبحة: رسم جديد (CustomPainter) بخرز + إمام + شرّابة.
- قصص: `lib/islami/data/stories_data.dart` و `screens/stories_screen.dart`.
- النافذة العائمة: `flutter_overlay_window ^1.0.2` + `overlayMain` في main.dart.
- لسه: الأذان بأكتر من مؤذن (محتاج ملفات صوت مرخّصة)، وأيقونة اللانشر/السبلاش للأندرويد.
- النافذة العائمة: بعرض الشاشة (`WindowSize.matchParent`) + شفافية ولون من المزيد (`islami_overlay_opacity`, `islami_overlay_color`). ارتفاعها 130×devicePixelRatio (وحدة الارتفاع في المكتبة غير مؤكدة، تُراجع على الجهاز).
- الأذان: `audioplayers ^6.1.0` + `assets/islami/adhan/adhan_1.m4a` + `screens/adhan_screen.dart` (تجربة واختيار، مفتاح `islami_adhan_choice`). التشغيل التلقائي وقت الصلاة غير مُنفّذ (يحتاج إشعارات مجدولة وإذن exact alarm). rules اتنشرت 2026-11-29 23:39.

## آخر التعديلات (30 نوفمبر) — اقرأ هذا القسم أولًا
**الحالة:** التطبيق Android فقط. البناء بطيء (٧-١٠ دقايق) والتعديل في native/resources/pubspec يحتاج Stop ثم Run كامل.
- **ودجت الشاشة الرئيسية** (بدل النافذة العائمة التي حُذفت مع مكتبة flutter_overlay_window): native في `android/.../IslamiWidgetProvider.kt` + `res/layout/widget_islami*.xml` (٧ layouts، كل واحد بخط مختلف) + `res/xml/islami_widget_info.xml` + `res/font/`. يعرض التاريخ الهجري والصلاة القادمة مع عدّ تنازلي. الإعدادات (تفعيل، ألوان خلفية وكتابة، شفافية، ٧ خطوط) في المزيد ← `_WidgetSettings` داخل `screens/misc_screens.dart`، والخدمة `services/widget_service.dart` (قناة `islami/widget`). المفتاح يتبع وجود الودجت فعليًا، وحذفه من الشاشة يقفله، وإيقافه من التطبيق يعرض «متوقف».
- **الأذان التلقائي** native: `AdhanScheduler.kt` (AlarmManager + إشعار بصوت `res/raw/adhan_1.m4a`)، القناة `islami/adhan`، الخدمة `services/adhan_service.dart`، الشاشة `screens/adhan_screen.dart`. المؤذن: «المؤذن محمد جازي». غير مجرَّب على الجهاز (يحتاج إذن الإشعارات والمنبهات الدقيقة).
- **السبحة**: خشبية بسيطة في `widgets/subha_counter.dart`.
- **آية اليوم** تتغير يوميًا (`_verseRefs` في `screens/home_screen.dart`).
- **القصص الدينية** اتشالت من التطبيق؛ نسخة موسّعة (١٥ قصة + مصادر + تابع القراءة) محفوظة في `_removed_stories/*.dart.txt` لو اتطلبت.
- **الأداء**: Firebase يبدأ بدون انتظار، تبويبات lazy، الموقع محفوظ، تحميل القرآن مؤجل، فك JSON الكبير (تفسير/أحاديث/أذكار) في isolate، دفع بيانات الودجت مرة في اليوم.
- **تنظيف**: حُذف الكود القديم (`lib/features`, `lib/core`, `lib/app.dart`, `lib/constants`)، `assets/data`، مجلدات ios/web/windows/linux/macos، `test/`، والمكتبات غير المستخدمة (mushaf_text, iconsax_flutter, cupertino_icons, flutter_native_splash). أيقونة التطبيق الأصلية في `design/icon_dark.png`.
- **Splash/أيقونة**: موارد أندرويد (`launch_background`, `values*/styles.xml`, `mipmap-*`) بهوية التطبيق؛ لم يُتحقق من الـ splash على Android 12+ بعد.
- **git**: `firebase_options.dart` و`google-services.json` في `.gitignore` (لا يُرفعان)؛ احتفظ بنسخة محلية منهما.
- **معلّق**: commit/push من Android Studio (trailers: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>` و`Claude-Session: https://claude.ai/code/session_01MXHovZmNiDMv1uHgXG3xp3`)، تجربة الأذان والودجت بالخطوط على الجهاز، قياس سرعة الفتح.
