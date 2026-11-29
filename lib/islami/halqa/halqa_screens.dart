import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran_data.dart';
import '../screens/mushaf_screen.dart';
import '../theme.dart';
import 'halqa_models.dart';
import 'halqa_repository.dart';

class HalqaBackend {
  static bool ready = false;
  static String? error;
  static HalqaRepository? _repo;

  static HalqaRepository get repo => _repo ??= HalqaRepository();

  static Future<void>? _initFuture; // عملية التهيئة الجارية

  static Future<void> get whenDone => _initFuture ?? Future.value(); // ننتظر انتهاء التهيئة

  static Future<void> init(FirebaseOptions options) => _initFuture ??= _run(options); // تهيئة مرة واحدة

  static Future<void> _run(FirebaseOptions options) async { // التهيئة الفعلية
    try {
      await Firebase.initializeApp(options: options);
      ready = true;
    } catch (e) {
      error = '$e';
    }
  }
}

class _Names {
  static const _key = 'islami_display_name';

  static Future<String?> get() async => (await SharedPreferences.getInstance()).getString(_key);

  static Future<void> set(String v) async => (await SharedPreferences.getInstance()).setString(_key, v);
}

String _friendlyError(Object e) {
  final s = '$e';
  if (s.contains('no-free-juz')) return 'كل الأجزاء اتوزعت في الحلقة دي';
  if (s.contains('halqa-not-found')) return 'الحلقة دي مش موجودة';
  if (s.contains('network') || s.contains('unavailable')) return 'مفيش اتصال بالإنترنت، جرّب تاني';
  if (s.contains('permission-denied')) return 'مش مسموح بالعملية دي';
  return 'حصلت مشكلة، جرّب تاني';
}

void _toast(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));

Future<String?> _askName(BuildContext context) async {
  final saved = await _Names.get();
  if (!context.mounted) return null;
  final c = TextEditingController(text: saved ?? '');
  final name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('اسمك في الحلقة'),
      content: TextField(
        controller: c,
        autofocus: true,
        decoration: InputDecoration(hintText: 'مثلاً: أحمد'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text('تمام')),
      ],
    ),
  );
  if (name == null || name.isEmpty) return null;
  await _Names.set(name);
  return name;
}

int _perParse(String t) { // تحويل النص إلى رقم (يدعم الأرقام العربية)
  const ar = '٠١٢٣٤٥٦٧٨٩'; // الأرقام العربية
  final w = t.split('').map((c) => ar.contains(c) ? ar.indexOf(c).toString() : c).join(); // نحولها لإنجليزية
  return int.tryParse(w) ?? 0; // رقم أو صفر عند الفشل
} // نهاية الدالة

bool _perValid(String t) { // هل العدد بين ١ و٣٠
  final n = _perParse(t); // الرقم
  return n >= 1 && n <= 30; // الشرط
} // نهاية الدالة

class HalqaScreen extends StatefulWidget {
  const HalqaScreen({super.key});

  @override
  State<HalqaScreen> createState() => _HalqaScreenState();
}

class _HalqaScreenState extends State<HalqaScreen> {
  Future<void>? _signIn;
  bool _busy = false;
  bool _initDone = false; // هل انتهت تهيئة Firebase

  @override
  void initState() {
    super.initState();
    HalqaBackend.whenDone.then((_) { // ننتظر Firebase في الخلفية
      if (!mounted) return; // لو خرج المستخدم
      setState(() { // نحدّث الشاشة
        _initDone = true; // انتهت التهيئة
        if (HalqaBackend.ready) _signIn = HalqaBackend.repo.ensureSignedIn(); // تسجيل الدخول المجهول
      }); // نهاية التحديث
    }); // نهاية الانتظار
  }

  Future<void> _create() async {
    final name = await _askName(context);
    if (name == null || !mounted) return;
    final title = TextEditingController(text: 'ختمة العيلة');
    final perCtl = TextEditingController(text: '3'); // خانة عدد الأجزاء لكل شخص
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('حلقة جديدة'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(controller: title, decoration: InputDecoration(labelText: 'اسم الحلقة')),
            SizedBox(height: 16),
            Text('كل واحد ياخد كام جزء؟ (من ١ إلى ٣٠)', style: TextStyle(color: Islami.ink2)), // نص السؤال
            SizedBox(height: 8), // مسافة
            TextField( // خانة كتابة العدد
              controller: perCtl, // المتحكم
              keyboardType: TextInputType.number, // لوحة أرقام
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]'))], // أرقام فقط عربية أو إنجليزية
              maxLength: 2, // رقمان كحد أقصى
              onChanged: (_) => setLocal(() {}), // نعيد البناء لتحديث رسالة الخطأ
              decoration: InputDecoration( // شكل الخانة
                labelText: 'عدد الأجزاء', // عنوان الخانة
                counterText: '', // نخفي عداد الحروف
                errorText: _perValid(perCtl.text) ? null : 'اكتب رقم من ١ إلى ٣٠', // رسالة الخطأ
              ), // نهاية الشكل
            ), // نهاية الخانة
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text('إلغاء')),
            FilledButton(onPressed: _perValid(perCtl.text) ? () => Navigator.pop(context, true) : null, child: Text('اعمل الحلقة')), // معطّل لو العدد غير صالح
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final id = await HalqaBackend.repo.createHalqa(
        name: title.text.trim().isEmpty ? 'ختمة جماعية' : title.text.trim(),
        ownerName: name,
        juzPerMember: _perParse(perCtl.text), // العدد الذي كتبه المستخدم
      );
      if (mounted) _open(id);
    } catch (e) {
      if (mounted) _toast(context, _friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final c = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('انضم لحلقة'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, letterSpacing: 4, fontWeight: FontWeight.w700),
          decoration: InputDecoration(hintText: 'كود الحلقة'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: Text('انضم')),
        ],
      ),
    );
    if (code == null || code.isEmpty || !mounted) return;
    final name = await _askName(context);
    if (name == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final id = await HalqaBackend.repo.halqaIdForCode(code);
      if (id == null) {
        if (mounted) _toast(context, 'الكود ده مش صحيح');
        return;
      }
      await HalqaBackend.repo.join(halqaId: id, displayName: name);
      if (mounted) _open(id);
    } catch (e) {
      if (mounted) _toast(context, _friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(String id) => Navigator.push(context, MaterialPageRoute(builder: (_) => HalqaDetailScreen(halqaId: id)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الحلقة')),
      body: !_initDone
          ? Center(child: CircularProgressIndicator(color: Islami.emerald)) // Firebase لسه بيتهيأ
          : !HalqaBackend.ready
          ? _Message(icon: Icons.cloud_off_rounded, text: 'الحلقة مش متاحة دلوقتي. اتأكد من الإنترنت وافتح التطبيق تاني.')
          : FutureBuilder<void>(
              future: _signIn,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Center(child: CircularProgressIndicator(color: Islami.emerald));
                }
                if (snap.hasError) {
                  return _Message(
                    icon: Icons.wifi_off_rounded,
                    text: _friendlyError(snap.error!),
                    action: TextButton(
                      onPressed: () => setState(() => _signIn = HalqaBackend.repo.ensureSignedIn()),
                      child: Text('جرّب تاني'),
                    ),
                  );
                }
                return _list();
              },
            ),
    );
  }

  Widget _list() {
    return StreamBuilder<List<Halqa>>(
      stream: HalqaBackend.repo.watchMyHalqas(),
      builder: (context, snap) {
        final halqas = snap.data ?? [];
        return ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(color: Islami.emerald, borderRadius: BorderRadius.circular(22)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('ختمة جماعية مع حبايبك', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('اعمل حلقة لعيلتك أو صحابك، ابعتلهم الكود، وكل واحد ياخد أجزاءه لحد ما الختمة تخلص.',
                    style: TextStyle(color: Islami.onEmeraldMuted, height: 1.7)),
                SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _create,
                      style: FilledButton.styleFrom(backgroundColor: Islami.goldSoft, foregroundColor: Color(0xFF173F35)),
                      icon: Icon(Icons.add_rounded),
                      label: Text('اعمل حلقة'),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _join,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Islami.onEmeraldMuted),
                      ),
                      icon: Icon(Icons.login_rounded),
                      label: Text('انضم بكود'),
                    ),
                  ),
                ]),
              ]),
            ),
            if (_busy) Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator(color: Islami.gold)),
            SizedBox(height: 20),
            if (halqas.isNotEmpty)
              Text('حلقاتي', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            if (snap.connectionState == ConnectionState.waiting && halqas.isEmpty)
              Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: Islami.emerald))),
            if (snap.connectionState != ConnectionState.waiting && halqas.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('لسه مش في أي حلقة. اعمل واحدة أو انضم بكود من حد بعتهولك.',
                    textAlign: TextAlign.center, style: TextStyle(color: Islami.ink3, height: 1.7)),
              ),
            for (final h in halqas)
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: Card2(
                  onTap: () => _open(h.id),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(h.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                      Text('الختمة ${Islami.ar(h.khatmaNumber)}', style: TextStyle(color: Islami.gold, fontSize: 12)),
                    ]),
                    SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: h.progress,
                        minHeight: 6,
                        color: Islami.emerald,
                        backgroundColor: Islami.line,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text('${Islami.ar(h.doneCount)} من ٣٠ جزء · ${Islami.ar(h.memberCount)} مشارك',
                        style: TextStyle(color: Islami.ink3, fontSize: 12)),
                  ]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class HalqaDetailScreen extends StatefulWidget {
  const HalqaDetailScreen({super.key, required this.halqaId});

  final String halqaId;

  @override
  State<HalqaDetailScreen> createState() => _HalqaDetailScreenState();
}

class _HalqaDetailScreenState extends State<HalqaDetailScreen> {
  final _repo = HalqaBackend.repo;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (done != null && mounted) _toast(context, done);
    } catch (e) {
      if (mounted) _toast(context, _friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(Halqa h) async { // حذف الحلقة بعد تأكيد
    final ok = await showDialog<bool>( // نافذة التأكيد
      context: context,
      builder: (context) => AlertDialog(
        title: Text('حذف الحلقة؟'), // العنوان
        content: Text('هتتمسح حلقة «${h.name}» بكل أجزائها ومشاركيها، ومش هينفع ترجعها.'), // التحذير
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('إلغاء')), // رجوع
          FilledButton(
            onPressed: () => Navigator.pop(context, true), // تأكيد
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700), // لون تحذيري
            child: Text('احذف'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return; // لم يؤكد
    setState(() => _busy = true); // مشغول
    try {
      await _repo.deleteHalqa(widget.halqaId); // نحذف
      if (mounted) { // لو الشاشة ما زالت موجودة
        _toast(context, 'اتحذفت الحلقة'); // رسالة
        Navigator.pop(context); // نخرج من الشاشة
      } // نهاية الشرط
    } catch (e) {
      if (mounted) _toast(context, _friendlyError(e)); // نعرض الخطأ
    } finally {
      if (mounted) setState(() => _busy = false); // نفك الانشغال
    }
  } // نهاية الدالة

  void _share(Halqa h) {
    SharePlus.instance.share(ShareParams(
      text: 'انضم لحلقة «${h.name}» على تطبيق إسلامي ونختم القرآن سوا 🤍\n'
          'افتح التطبيق ← الحلقة ← انضم بكود، واكتب الكود ده:\n${h.inviteCode}',
    ));
  }

  void _juzSheet(JuzSlot j) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Islami.paper,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('الجزء ${Islami.ar(j.number)}',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  this.context,
                  MaterialPageRoute(builder: (_) => MushafScreen(initialPage: QuranData.juzStartPages[j.number - 1])),
                );
              },
              style: FilledButton.styleFrom(backgroundColor: Islami.emerald, minimumSize: Size.fromHeight(48)),
              icon: Icon(Icons.menu_book_rounded),
              label: Text('اقرأ الجزء'),
            ),
            if (j.status != JuzStatus.done) ...[
              SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _run(() => _repo.markDone(halqaId: widget.halqaId, juz: j.number), done: 'تقبّل الله منك 🤍');
                },
                style: OutlinedButton.styleFrom(minimumSize: Size.fromHeight(48), foregroundColor: Islami.emerald),
                icon: Icon(Icons.check_circle_outline_rounded),
                label: Text('خلّصت الجزء'),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Halqa>(
      stream: _repo.watchHalqa(widget.halqaId),
      builder: (context, hs) {
        final h = hs.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(h?.name ?? 'الحلقة'),
            actions: [
              if (h != null && h.ownerId.isNotEmpty && h.ownerId == _repo.uid) // الحذف لصاحب الحلقة فقط
                IconButton(tooltip: 'حذف الحلقة', onPressed: _busy ? null : () => _delete(h), icon: Icon(Icons.delete_outline_rounded)), // زر الحذف
            ],
          ),
          body: h == null
              ? Center(child: CircularProgressIndicator(color: Islami.emerald))
              : h.ownerId.isEmpty // الحلقة اتمسحت
                  ? Center(child: Text('الحلقة دي اتحذفت')) // رسالة للأعضاء الآخرين
              : StreamBuilder<List<JuzSlot>>(
                  stream: _repo.watchJuz(widget.halqaId),
                  builder: (context, js) => _body(h, js.data ?? []),
                ),
        );
      },
    );
  }

  Widget _body(Halqa h, List<JuzSlot> juz) {
    final me = _repo.uid;
    final mine = juz.where((j) => j.assigneeId == me && j.status != JuzStatus.free).toList();
    final free = juz.where((j) => j.status == JuzStatus.free).length;
    final finished = h.doneCount >= 30;
    final isOwner = h.ownerId == me;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Row(children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: h.progress,
                  strokeWidth: 7,
                  color: Islami.emerald,
                  backgroundColor: Islami.line,
                ),
              ),
              Text('${Islami.ar((h.progress * 100).round())}٪', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ]),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الختمة ${Islami.ar(h.khatmaNumber)}', style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w600)),
              Text('${Islami.ar(h.doneCount)} من ٣٠ جزء خلصوا', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              Text('${Islami.ar(h.memberCount)} مشارك · ${Islami.ar(free)} جزء لسه متاخدش',
                  style: TextStyle(color: Islami.ink3, fontSize: 12)),
            ]),
          ),
        ]),
        SizedBox(height: 16),
        if (finished)
          Container(
            margin: EdgeInsets.only(bottom: 16),
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(color: Islami.emerald, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              Text('تمّت الختمة بفضل الله', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('اللهم ارحمنا بالقرآن واجعله لنا إمامًا ونورًا وهدى ورحمة',
                  textAlign: TextAlign.center, style: TextStyle(fontFamily: Islami.naskh, color: Islami.goldSoft, fontSize: 17)),
              if (isOwner) ...[
                SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : () => _run(() => _repo.startNextKhatma(widget.halqaId)),
                  style: FilledButton.styleFrom(backgroundColor: Islami.goldSoft, foregroundColor: Color(0xFF173F35)),
                  child: Text('ابدأ ختمة جديدة'),
                ),
              ],
            ]),
          ),
        Card2(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('كود الدعوة', style: TextStyle(color: Islami.ink3, fontSize: 12)),
                SelectableText(h.inviteCode,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 4, color: Islami.emerald)),
              ]),
            ),
            IconButton(
              tooltip: 'نسخ',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: h.inviteCode));
                _toast(context, 'الكود اتنسخ');
              },
              icon: Icon(Icons.copy_rounded, color: Islami.gold),
            ),
            FilledButton.icon(
              onPressed: () => _share(h),
              style: FilledButton.styleFrom(backgroundColor: Islami.emerald),
              icon: Icon(Icons.share_rounded, size: 18),
              label: Text('ادعُ'),
            ),
          ]),
        ),
        SizedBox(height: 20),
        Row(children: [
          Text('أجزائي', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          Spacer(),
          if (free > 0 && !finished)
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () async {
                      final name = await _askName(context);
                      if (name == null) return;
                      await _run(() => _repo.join(halqaId: widget.halqaId, displayName: name, extra: 1),
                          done: 'أخدت جزء زيادة');
                    },
              icon: Icon(Icons.add_rounded, size: 18),
              label: Text('خد جزء زيادة'),
            ),
        ]),
        SizedBox(height: 8),
        if (mine.isEmpty)
          Text(finished ? 'الختمة خلصت' : 'مفيش أجزاء معاك دلوقتي', style: TextStyle(color: Islami.ink3))
        else
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final j in mine)
              ActionChip(
                onPressed: () => _juzSheet(j),
                backgroundColor: j.status == JuzStatus.done ? Islami.emerald : Islami.sand,
                side: BorderSide(color: j.status == JuzStatus.done ? Islami.emerald : Islami.line),
                avatar: Icon(
                  j.status == JuzStatus.done ? Icons.check_circle_rounded : Icons.menu_book_rounded,
                  size: 18,
                  color: j.status == JuzStatus.done ? Colors.white : Islami.gold,
                ),
                label: Text('الجزء ${Islami.ar(j.number)}',
                    style: TextStyle(color: j.status == JuzStatus.done ? Colors.white : Islami.ink)),
              ),
          ]),
        if (_busy) Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator(color: Islami.gold)),
        SizedBox(height: 22),
        Text('كل الأجزاء', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 0.82,
          children: [for (final j in juz) _JuzCell(slot: j, mine: j.assigneeId == me, onTap: j.assigneeId == me ? () => _juzSheet(j) : null)],
        ),
        SizedBox(height: 12),
        Wrap(spacing: 14, runSpacing: 6, alignment: WrapAlignment.center, children: [
          _legend(Islami.paper, 'متاح'),
          _legend(Islami.sand, 'بيتقري'),
          _legend(Islami.emerald, 'خلص'),
        ]),
      ],
    );
  }

  Widget _legend(Color c, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3), border: Border.all(color: Islami.line)),
        ),
        SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Islami.ink3)),
      ]);
}

class _JuzCell extends StatelessWidget {
  const _JuzCell({required this.slot, required this.mine, this.onTap});

  final JuzSlot slot;
  final bool mine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final done = slot.status == JuzStatus.done;
    final reading = slot.status == JuzStatus.reading;
    final bg = done ? Islami.emerald : (reading ? Islami.sand : Islami.paper);
    final fg = done ? Colors.white : Islami.ink;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: mine ? Islami.gold : Islami.line, width: mine ? 1.6 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: EdgeInsets.all(4),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(Islami.ar(slot.number), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: fg)),
            if (slot.assigneeName != null && slot.status != JuzStatus.free)
              Text(slot.assigneeName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: done ? Islami.onEmeraldMuted : Islami.ink3)),
          ]),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 40, color: Islami.gold),
          SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: TextStyle(color: Islami.ink2, height: 1.7)),
          if (action != null) action!,
        ]),
      ),
    );
  }
}
