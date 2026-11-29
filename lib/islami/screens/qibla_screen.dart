import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/qibla_service.dart';
import '../theme.dart';
import 'prayer_screen.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  final _service = QiblaService();
  bool _ready = false;
  bool _fallback = false;

  @override
  void initState() {
    super.initState();
    PrayerController.load().then((s) {
      if (mounted) setState(() {
        _ready = true;
        _fallback = s.usingFallback;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('القبلة')),
      body: !_ready
          ? Center(child: CircularProgressIndicator(color: Islami.emerald))
          : StreamBuilder<QiblaReading>(
              stream: _service.watch(PrayerController.coordinates),
              builder: (context, snap) {
                final r = snap.data;
                if (r == null) return Center(child: CircularProgressIndicator(color: Islami.emerald));
                final angle = r.needleAngle;
                return ListView(
                  padding: EdgeInsets.all(20),
                  children: [
                    Text(
                      angle == null
                          ? 'الجهاز ده مفيهوش بوصلة؛ القبلة ${Islami.ar(r.qiblaBearing.round())}° من الشمال'
                          : (r.isAligned ? 'إنت متوجّه للقبلة' : 'لفّ الموبايل لحد ما السهم يقف على الكعبة'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: r.isAligned ? Islami.emerald : Islami.ink2, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 24),
                    Center(
                      child: SizedBox(
                        width: 280,
                        height: 280,
                        child: Stack(alignment: Alignment.center, children: [
                          Transform.rotate(
                            angle: -((r.heading ?? 0) * math.pi / 180),
                            child: CustomPaint(size: Size(280, 280), painter: _DialPainter()),
                          ),
                          Transform.rotate(
                            angle: (angle ?? r.qiblaBearing) * math.pi / 180,
                            child: CustomPaint(size: Size(280, 280), painter: _NeedlePainter(aligned: r.isAligned)),
                          ),
                        ]),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text('${Islami.ar(r.qiblaBearing.round())}°',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 40, color: Islami.emerald, fontWeight: FontWeight.w600)),
                    Text('من الشمال', textAlign: TextAlign.center, style: TextStyle(color: Islami.ink3)),
                    SizedBox(height: 16),
                    Text('المسافة لمكة ${Islami.ar(r.distanceKm.round())} كم',
                        textAlign: TextAlign.center, style: TextStyle(color: Islami.ink2)),
                    if (_fallback)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('محسوبة من القاهرة لأن إذن الموقع مش متاح',
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Islami.ink3)),
                      ),
                    SizedBox(height: 8),
                    Text('لو الاتجاه مش ثابت، حرّك الموبايل على شكل رقم 8',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Islami.ink3)),
                  ],
                );
              },
            ),
    );
  }
}

class _DialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    canvas.drawCircle(c, r, Paint()..color = Islami.paper);
    canvas.drawCircle(c, r, Paint()
      ..color = Islami.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);
    final tick = Paint()..color = Islami.muted;
    for (var i = 0; i < 72; i++) {
      final a = i * 5 * math.pi / 180;
      final major = i % 18 == 0;
      tick
        ..strokeWidth = major ? 2.5 : 1
        ..color = major ? Islami.gold : Islami.muted;
      final len = major ? 16.0 : (i % 2 == 0 ? 9.0 : 5.0);
      canvas.drawLine(
        c + Offset(math.sin(a), -math.cos(a)) * (r - 4),
        c + Offset(math.sin(a), -math.cos(a)) * (r - 4 - len),
        tick,
      );
    }
    final labels = ['ش', 'ق', 'ج', 'غ'];
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(fontFamily: Islami.ui, fontSize: 15, fontWeight: FontWeight.w700, color: i == 0 ? Islami.emerald : Islami.ink3),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      final p = c + Offset(math.sin(a), -math.cos(a)) * (r - 34);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NeedlePainter extends CustomPainter {
  _NeedlePainter({required this.aligned});

  final bool aligned;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final top = Path()
      ..moveTo(c.dx, c.dy - r + 52)
      ..lineTo(c.dx + 11, c.dy)
      ..lineTo(c.dx, c.dy + 10)
      ..lineTo(c.dx - 11, c.dy)
      ..close();
    canvas.drawPath(top, Paint()..color = aligned ? Islami.success : Islami.emerald);
    final bottom = Path()
      ..moveTo(c.dx, c.dy + r - 52)
      ..lineTo(c.dx + 11, c.dy)
      ..lineTo(c.dx - 11, c.dy)
      ..close();
    canvas.drawPath(bottom, Paint()..color = Islami.line);
    final kaaba = Rect.fromCenter(center: Offset(c.dx, c.dy - r + 34), width: 22, height: 22);
    canvas.drawRRect(RRect.fromRectAndRadius(kaaba, Radius.circular(3)), Paint()..color = Islami.ink);
    canvas.drawRect(Rect.fromLTWH(kaaba.left, kaaba.top + 5, kaaba.width, 3), Paint()..color = Islami.goldSoft);
    canvas.drawCircle(c, 7, Paint()..color = Islami.paper);
    canvas.drawCircle(c, 7, Paint()
      ..color = Islami.emerald
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter oldDelegate) => oldDelegate.aligned != aligned;
}
