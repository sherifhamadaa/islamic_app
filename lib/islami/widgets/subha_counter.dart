import 'dart:math' as math; // دوال الرياضيات (جيب وجيب تمام وπ) لتوزيع الخرز على دائرة

import 'package:flutter/material.dart'; // أدوات واجهة فلاتر والرسم
import 'package:flutter/services.dart'; // الاهتزاز عند الضغط

import '../theme.dart'; // ألوان التطبيق ودالة الأرقام العربية

class SubhaCounter extends StatefulWidget { // سبحة حقيقية عدد خرزها يساوي العدد المطلوب
  const SubhaCounter({ // منشئ الويدجت
    super.key, // مفتاح الويدجت (نستخدمه لإعادة الضبط عند تغيير الذكر)
    required this.count, // العدد الحالي الذي قاله المستخدم
    required this.total, // العدد المطلوب = عدد الخرز
    required this.onTap, // دالة تُنفذ عند الضغط على السبحة
    this.size = 240, // مقاس السبحة بالبكسل
  }); // نهاية المنشئ

  final int count; // العدد الحالي
  final int total; // العدد الكلي المطلوب
  final VoidCallback onTap; // دالة الضغط
  final double size; // مقاس الرسم

  @override // نعيد تعريف إنشاء الحالة
  State<SubhaCounter> createState() => _SubhaCounterState(); // ننشئ حالة الويدجت
} // نهاية الكلاس

class _SubhaCounterState extends State<SubhaCounter> with SingleTickerProviderStateMixin { // الحالة مع محرك حركة
  late final AnimationController _controller = // متحكم حركة دوران الخرز
      AnimationController(vsync: this, duration: const Duration(milliseconds: 260)); // مدة الحركة ٢٦٠ ملي ثانية
  late double _from = widget.count.toDouble(); // موضع بداية الحركة (بعدد الخرز)
  late double _to = widget.count.toDouble(); // موضع نهاية الحركة

  int get _beads => widget.total < 1 ? 1 : widget.total; // عدد الخرز = العدد المطلوب (واحدة على الأقل)

  double get _pos => _from + (_to - _from) * Curves.easeOutCubic.transform(_controller.value); // الموضع الحالي أثناء الحركة

  @override // نعيد تعريف التحديث عند تغيّر القيم
  void didUpdateWidget(SubhaCounter old) { // تُنفذ عندما يتغير العدد أو الإجمالي
    super.didUpdateWidget(old); // نستدعي تنفيذ الأب
    if (old.count != widget.count) { // إذا تغيّر العدد فقط نحرك الخرز
      _from = _pos; // نبدأ من الموضع الحالي
      _to = widget.count.toDouble(); // وننتهي عند العدد الجديد
      _controller.forward(from: 0); // نشغّل الحركة من البداية
    } // نهاية الشرط
  } // نهاية الدالة

  @override // نعيد تعريف التخلص من الموارد
  void dispose() { // تُنفذ عند إغلاق الشاشة
    _controller.dispose(); // نحرر متحكم الحركة
    super.dispose(); // نستدعي تنفيذ الأب
  } // نهاية الدالة

  @override // نعيد تعريف البناء
  Widget build(BuildContext context) { // نبني الواجهة
    final done = widget.total > 0 && widget.count >= widget.total; // هل اكتمل العدد؟
    return GestureDetector( // لاكتشاف الضغط
      behavior: HitTestBehavior.opaque, // الضغط يُلتقط على كامل المساحة
      onTap: () { // عند الضغط
        if (widget.count < widget.total) HapticFeedback.selectionClick(); // اهتزاز خفيف مع كل خرزة
        widget.onTap(); // نبلّغ الشاشة بالضغطة
      }, // نهاية الضغط
      child: SizedBox( // صندوق بالمقاس المطلوب
        width: widget.size, // العرض
        height: widget.size, // الارتفاع
        child: AnimatedBuilder( // يعيد الرسم أثناء الحركة
          animation: _controller, // نراقب متحكم الحركة
          builder: (context, _) => CustomPaint( // نرسم السبحة بيدنا
            painter: _SubhaPainter(pos: _pos, beads: _beads, done: done), // الرسّام بالموضع وعدد الخرز
            child: Center( // نوسّط الأرقام داخل الدائرة
              child: Column(mainAxisSize: MainAxisSize.min, children: [ // عدد كبير وتحته الإجمالي
                Text( // العدد الحالي
                  Islami.ar(widget.count), // بأرقام عربية
                  style: TextStyle( // نمط النص
                    color: Colors.white, // أبيض فوق الخلفية الخضراء
                    fontSize: widget.size * 0.2, // حجم نسبي للمقاس
                    fontWeight: FontWeight.w600, // خط متوسط السُمك
                    height: 1, // ارتفاع سطر ١ لتقليل الفراغ
                  ), // نهاية النمط
                ), // نهاية النص
                SizedBox(height: widget.size * 0.015), // مسافة صغيرة
                Text( // السطر السفلي
                  done ? 'تم بحمد الله' : 'من ${Islami.ar(widget.total)}', // رسالة الإكمال أو الإجمالي
                  style: TextStyle(color: done ? Islami.goldSoft : Islami.onEmeraldMuted, fontSize: widget.size * 0.055), // نمط النص
                ), // نهاية النص
              ]), // نهاية العمود
            ), // نهاية التوسيط
          ), // نهاية الرسم
        ), // نهاية AnimatedBuilder
      ), // نهاية الصندوق
    ); // نهاية GestureDetector
  } // نهاية البناء
} // نهاية الكلاس

class _SubhaPainter extends CustomPainter { // الرسّام الذي يرسم الخرز والخيط والقرص
  _SubhaPainter({required this.pos, required this.beads, required this.done}); // منشئ الرسّام

  final double pos; // موضع الدوران (كم خرزة عدّت)
  final int beads; // عدد الخرز الكلي
  final bool done; // هل اكتمل الذكر؟

  static const _goldLight = Color(0xFFFFF1C9); // ذهبي فاتح لنقطة اللمعان
  static const _goldMid = Color(0xFFD9B35F); // ذهبي متوسط للجسم
  static const _goldEdge = Color(0xFF8F6B25); // ذهبي غامق للحواف

  @override // نعيد تعريف دالة الرسم
  void paint(Canvas canvas, Size size) { // ترسم على اللوحة
    final s = size.width; // مقاس اللوحة
    final c = Offset(s / 2, s / 2); // مركز الدائرة
    final ringR = s * 0.37; // نصف قطر دائرة الخرز
    final step = 2 * math.pi / beads; // الزاوية بين كل خرزتين
    final spacing = ringR * step; // المسافة بين مراكز الخرز على المحيط
    final beadR = math.min(spacing * 0.46, s * 0.07); // نصف قطر الخرزة: يتقلص كلما زاد العدد وله حد أقصى

    final plate = Paint() // فرشاة صحن الخلفية
      ..shader = RadialGradient(colors: [Islami.sand, Islami.emeraldSoft]).createShader(Rect.fromCircle(center: c, radius: s / 2)); // تدرج دائري
    canvas.drawCircle(c, s / 2 - 1, plate); // نرسم صحن الخلفية
    canvas.drawCircle( // نرسم إطار الصحن
      c, // المركز
      s / 2 - 1, // نصف القطر
      Paint() // فرشاة الإطار
        ..style = PaintingStyle.stroke // رسم حدود فقط
        ..strokeWidth = 1.2 // سُمك الخط
        ..color = Islami.gold.withValues(alpha: 0.45), // ذهبي شفاف
    ); // نهاية رسم الإطار

    canvas.drawCircle( // نرسم الخيط الذي يحمل الخرز
      c, // المركز
      ringR, // نصف قطر الخيط
      Paint() // فرشاة الخيط
        ..style = PaintingStyle.stroke // حدود فقط
        ..strokeWidth = 1.6 // سُمك الخيط
        ..color = Islami.gold.withValues(alpha: 0.85), // ذهبي
    ); // نهاية رسم الخيط

    final discR = ringR - beadR - s * 0.04; // نصف قطر القرص الأوسط الذي يحمل الرقم
    final disc = Paint() // فرشاة القرص
      ..shader = RadialGradient( // تدرج دائري للقرص
        center: const Alignment(-0.3, -0.4), // مصدر الضوء أعلى اليسار
        colors: done // ألوان تتغير عند الإكمال
            ? [const Color(0xFF3FA06B), Islami.success, const Color(0xFF145C34)] // أخضر النجاح
            : [Islami.emerald, Islami.emeraldDeep, Color.lerp(Islami.emeraldDeep, Colors.black, 0.35)!], // أخضر التطبيق
      ).createShader(Rect.fromCircle(center: c, radius: discR)); // نطبق التدرج على القرص
    canvas.drawShadow(Path()..addOval(Rect.fromCircle(center: c, radius: discR)), Colors.black, 6, true); // ظل تحت القرص
    canvas.drawCircle(c, discR, disc); // نرسم القرص
    canvas.drawCircle( // نرسم حلقة ذهبية على حافة القرص
      c, // المركز
      discR, // نصف القطر
      Paint() // فرشاة الحلقة
        ..style = PaintingStyle.stroke // حدود فقط
        ..strokeWidth = 1.4 // سُمك
        ..color = _goldMid.withValues(alpha: 0.9), // ذهبي
    ); // نهاية الحلقة

    final order = List<int>.generate(beads, (i) => i) // قائمة أرقام الخرز
      ..sort((a, b) { // نرتبها حسب ارتفاع الخرزة على الشاشة
        final ya = math.sin(-math.pi / 2 + (a - pos) * step); // الإحداثي الرأسي للخرزة a
        final yb = math.sin(-math.pi / 2 + (b - pos) * step); // الإحداثي الرأسي للخرزة b
        return ya.compareTo(yb); // نرسم الأعلى أولًا لتظهر الأسفل فوقها
      }); // نهاية الترتيب
    for (final i in order) { // نرسم كل خرزة
      final angle = -math.pi / 2 + (i - pos) * step; // زاوية الخرزة بعد الدوران
      final center = c + Offset(math.cos(angle), math.sin(angle)) * ringR; // موضعها على الدائرة
      final lit = (pos - i).clamp(0.0, 1.0); // درجة التلوين الذهبي (١ = تم عدّها)
      _bead(canvas, center, beadR, lit); // نرسم الخرزة
    } // نهاية حلقة الخرز

    final tip = Path() // سهم صغير يحدد الخرزة التالية
      ..moveTo(c.dx, c.dy - ringR - beadR - 2) // رأس السهم السفلي
      ..lineTo(c.dx - beadR * 0.6 - 2, c.dy - ringR - beadR - 2 - (beadR * 0.95 + 3)) // الزاوية العلوية اليسرى
      ..lineTo(c.dx + beadR * 0.6 + 2, c.dy - ringR - beadR - 2 - (beadR * 0.95 + 3)) // الزاوية العلوية اليمنى
      ..close(); // نغلق المثلث
    canvas.drawPath(tip, Paint()..color = _goldMid); // نرسم السهم بالذهبي
  } // نهاية دالة الرسم

  void _bead(Canvas canvas, Offset center, double r, double lit) { // ترسم خرزة واحدة بظل وتدرج ولمعة
    canvas.drawCircle( // ظل الخرزة
      center + Offset(0, r * 0.35), // أسفل الخرزة قليلًا
      r, // نفس نصف القطر
      Paint() // فرشاة الظل
        ..color = Colors.black.withValues(alpha: 0.28) // أسود شفاف
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.45), // تغبيش الحواف
    ); // نهاية الظل
    final colors = [ // ألوان تدرج الخرزة من اللؤلؤي إلى الذهبي حسب lit
      Color.lerp(Islami.paper, _goldLight, lit)!, // لون مركز اللمعان
      Color.lerp(Islami.sand, _goldMid, lit)!, // لون الجسم
      Color.lerp(Islami.muted, _goldEdge, lit)!, // لون الحافة
    ]; // نهاية الألوان
    canvas.drawCircle( // جسم الخرزة
      center, // المركز
      r, // نصف القطر
      Paint() // فرشاة الجسم
        ..shader = RadialGradient( // تدرج يعطي إحساس الكرة
          center: const Alignment(-0.4, -0.45), // نقطة الضوء
          radius: 1.05, // مدى التدرج
          colors: colors, // الألوان
          stops: const [0.0, 0.55, 1.0], // مواضع الألوان
        ).createShader(Rect.fromCircle(center: center, radius: r)), // نطبقه على الخرزة
    ); // نهاية الجسم
    if (r > 2.5) { // نرسم لمعة صغيرة فقط إذا كانت الخرزة كبيرة بما يكفي
      canvas.drawCircle( // نقطة اللمعان
        center + Offset(-r * 0.38, -r * 0.4), // أعلى يسار الخرزة
        r * 0.2, // حجم صغير
        Paint()..color = Colors.white.withValues(alpha: 0.55 + 0.2 * lit), // أبيض شفاف
      ); // نهاية اللمعة
    } // نهاية الشرط
  } // نهاية دالة الخرزة

  @override // نعيد تعريف شرط إعادة الرسم
  bool shouldRepaint(_SubhaPainter old) => old.pos != pos || old.beads != beads || old.done != done; // نعيد الرسم عند تغيّر أي قيمة
} // نهاية الرسّام
