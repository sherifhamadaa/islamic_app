import 'dart:math' as math; // دوال الرياضيات لحساب منحنى الخيط

import 'package:flutter/material.dart'; // أدوات واجهة فلاتر والرسم
import 'package:flutter/services.dart'; // الاهتزاز عند الضغط

import '../theme.dart'; // ألوان التطبيق ودالة الأرقام العربية

class SubhaCounter extends StatefulWidget { // سبحة إسلامية: حبات مجسّمة على خيط مع إمام وشرّابة
  const SubhaCounter({ // منشئ الويدجت
    super.key, // مفتاح الويدجت
    required this.count, // العدد الحالي
    required this.total, // العدد المطلوب
    required this.onTap, // دالة الضغط
    this.size = 240, // عرض السبحة
  }); // نهاية المنشئ

  final int count; // العدد الحالي
  final int total; // العدد الكلي
  final VoidCallback onTap; // دالة الضغط
  final double size; // عرض الرسم

  @override // إنشاء الحالة
  State<SubhaCounter> createState() => _SubhaCounterState(); // الحالة
} // نهاية الكلاس

class _SubhaCounterState extends State<SubhaCounter> with SingleTickerProviderStateMixin { // الحالة مع حركة
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 320)); // حركة نبض الحبة

  @override // عند تغير القيم
  void didUpdateWidget(SubhaCounter old) { // تحديث
    super.didUpdateWidget(old); // الأب
    if (old.count != widget.count && widget.count > 0) _pop.forward(from: 0); // ننبض الحبة الجديدة
  } // نهاية الدالة

  @override // التخلص
  void dispose() { // تحرير
    _pop.dispose(); // المتحكم
    super.dispose(); // الأب
  } // نهاية الدالة

  @override // البناء
  Widget build(BuildContext context) { // نبني الواجهة
    final w = widget.size; // العرض
    final h = w * 1.22; // الارتفاع يشمل الشرّابة
    final done = widget.total > 0 && widget.count >= widget.total; // هل اكتمل العدد
    return GestureDetector( // لاكتشاف الضغط
      behavior: HitTestBehavior.opaque, // كامل المساحة
      onTap: () { // عند الضغط
        if (widget.count < widget.total) HapticFeedback.selectionClick(); // اهتزاز خفيف
        widget.onTap(); // نبلّغ الشاشة
      }, // نهاية الضغط
      child: SizedBox( // مساحة الرسم
        width: w, height: h, // المقاس
        child: Stack(children: [ // الرسم ثم الأرقام
          Positioned.fill( // الرسم
            child: AnimatedBuilder( // يعيد الرسم مع الحركة
              animation: _pop, // المتحكم
              builder: (context, _) => CustomPaint( // الرسم
                painter: _SubhaPainter(count: widget.count, total: widget.total, pop: _pop.value, done: done), // الرسام
              ), // نهاية الرسم
            ), // نهاية البناء
          ), // نهاية الرسم
          Positioned( // الأرقام داخل الحلقة
            left: 0, right: 0, top: w * 0.41 - w * 0.12, // الموضع
            child: Column(mainAxisSize: MainAxisSize.min, children: [ // العدد والإجمالي
              Text(Islami.ar(widget.count), style: TextStyle(fontSize: w * 0.19, fontWeight: FontWeight.w700, color: done ? Islami.gold : Islami.ink, height: 1.1)), // العدد
              Text('من ${Islami.ar(widget.total)}', style: TextStyle(fontSize: w * 0.05, color: Islami.ink3)), // الإجمالي
            ]), // نهاية العمود
          ), // نهاية الأرقام
        ]), // نهاية الطبقات
      ), // نهاية المساحة
    ); // نهاية الضغط
  } // نهاية البناء
} // نهاية الكلاس

class _SubhaPainter extends CustomPainter { // يرسم سبحة خشبية بسيطة
  _SubhaPainter({required this.count, required this.total, required this.pop, required this.done}); // منشئ

  final int count; // العدد
  final int total; // الإجمالي
  final double pop; // نبض الحبة (٠ إلى ١)
  final bool done; // اكتمال

  int get _n => total <= 0 ? 1 : (total <= 33 ? total : 33); // عدد الحبات الظاهرة

  void _bead(Canvas c, Offset o, double r, bool used) { // حبة خشبية معتمة
    final base = used ? const Color(0xFF8B5E34) : const Color(0xFF4A3220); // لون الحبة: مستخدمة أفتح قليلًا
    final edge = used ? const Color(0xFF5E3C1E) : const Color(0xFF2A1B10); // لون الحافة
    c.drawCircle(o + Offset(r * 0.08, r * 0.14), r, Paint()..color = Colors.black.withOpacity(0.18)); // ظل خفيف بلا تمويه
    c.drawCircle(o, r, Paint()..shader = RadialGradient(center: const Alignment(-0.3, -0.35), radius: 1.0, colors: [Color.lerp(base, Colors.white, 0.12)!, base, edge], stops: const [0.0, 0.6, 1.0]).createShader(Rect.fromCircle(center: o, radius: r))); // تدرج هادئ
    c.drawCircle(o, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = edge); // حد رفيع
    c.drawCircle(o, r * 0.16, Paint()..color = Colors.black.withOpacity(0.55)); // ثقب الخيط
  } // نهاية الدالة

  @override // الرسم
  void paint(Canvas canvas, Size size) { // نرسم
    final w = size.width; // العرض
    final cx = w / 2; // المركز الأفقي
    final rx = w * 0.40, ry = w * 0.31; // نصفا قطر الحلقة
    final cy = w * 0.10 + ry; // المركز الرأسي
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2); // القطع الناقص
    const g = 0.17; // فتحة الإمام
    final path = Path()..arcTo(rect, math.pi / 2 + g, math.pi * 2 - g * 2, true); // مسار الحبات
    final m = path.computeMetrics().first; // قياس المسار
    final n = _n; // عدد الحبات
    final step = n > 1 ? m.length / (n - 1) : m.length; // المسافة بين المراكز
    final r = (step * 0.5).clamp(w * 0.03, w * 0.068).toDouble(); // حبات متلاصقة تقريبًا
    final used = total <= 0 ? 0 : (done ? n : (count / total * n).floor()); // عدد الحبات المستخدمة

    final thread = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFF2A1B10); // الخيط
    final imamTop = Offset(cx, cy + ry); // نقطة التقاء الخيط بالإمام
    canvas.drawPath(path, thread); // الخيط
    canvas.drawLine(m.getTangentForOffset(0)!.position, imamTop, thread); // أحد طرفي الخيط
    canvas.drawLine(m.getTangentForOffset(m.length)!.position, imamTop, thread); // الطرف الآخر

    for (var i = 0; i < n; i++) { // الحبات
      final p = m.getTangentForOffset(n > 1 ? i * step : m.length / 2)!.position; // موضع الحبة
      final grow = (used > 0 && i == used - 1 && pop > 0 && pop < 1) ? 1 + 0.12 * math.sin(math.pi * pop) : 1.0; // انتفاخ بسيط للأخيرة
      _bead(canvas, p, r * grow, i < used); // نرسم
    } // نهاية الحبات

    final iw = w * 0.075, ih = w * 0.16; // مقاس الإمام
    final irect = Rect.fromLTWH(cx - iw / 2, imamTop.dy, iw, ih); // مستطيل الإمام
    final irr = RRect.fromRectAndRadius(irect, Radius.circular(iw * 0.45)); // شكل الإمام
    canvas.drawRRect(irr, Paint()..shader = const LinearGradient(colors: [Color(0xFF2A1B10), Color(0xFF7A5230), Color(0xFF4A3220)]).createShader(irect)); // لون الإمام
    canvas.drawRRect(irr, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0xFF2A1B10)); // حد الإمام

    final knot = Offset(cx, irect.bottom + r * 0.7); // عقدة صغيرة
    canvas.drawCircle(knot, r * 0.7, Paint()..color = const Color(0xFF3A2616)); // العقدة

    final capTop = knot.dy + r * 0.5; // أعلى الشرّابة
    final tl = w * 0.22; // طول الخيوط
    const fibers = 13; // عدد الخيوط
    for (var k = 0; k < fibers; k++) { // خيوط الشرّابة
      final t = (k - (fibers - 1) / 2) / ((fibers - 1) / 2); // من -١ إلى ١
      final x0 = cx + t * w * 0.012; // البداية
      final x1 = cx + t * w * 0.05; // النهاية
      canvas.drawLine(Offset(x0, capTop), Offset(x1, capTop + tl * (1 - 0.08 * t * t)), Paint()..strokeWidth = 1.4..strokeCap = StrokeCap.round..color = const Color(0xFF3A2616)); // خيط مستقيم
    } // نهاية الخيوط
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, capTop + 2), width: w * 0.05, height: w * 0.026), Radius.circular(3)), Paint()..color = const Color(0xFF6B4A24)); // ربطة الشرّابة
  } // نهاية الرسم

  @override // متى نعيد الرسم
  bool shouldRepaint(_SubhaPainter old) => old.count != count || old.total != total || old.pop != pop || old.done != done; // عند تغير القيم
} // نهاية الكلاس
