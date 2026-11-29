import 'dart:async';

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';

import '../services/prayer_service.dart';
import '../theme.dart';

class PrayerState {
  final PrayerDay day;
  final bool usingFallback;
  const PrayerState(this.day, this.usingFallback);
}

class PrayerController {
  static final service = PrayerService();
  static final cairo = Coordinates(30.0444, 31.2357);
  static Coordinates? _coords;

  static Future<PrayerState> load() async {
    var fallback = false;
    try {
      _coords ??= await service.currentCoordinates();
    } catch (_) {
      fallback = true;
    }
    final c = _coords ?? cairo;
    return PrayerState(service.forDate(c, DateTime.now()), fallback);
  }

  static Coordinates get coordinates => _coords ?? cairo;
}

String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '${Islami.ar(h)}:${Islami.ar(m)} ${t.hour < 12 ? 'ص' : 'م'}';
}

String formatRemaining(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return 'بعد ${Islami.ar(m)} دقيقة';
  return 'بعد ${Islami.ar(h)} س و${Islami.ar(m)} د';
}

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  PrayerState? _state;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(Duration(minutes: 1), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final s = await PrayerController.load();
    if (mounted) setState(() => _state = s);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _state;
    return Scaffold(
      appBar: AppBar(title: Text('مواقيت الصلاة')),
      body: s == null
          ? Center(child: CircularProgressIndicator(color: Islami.emerald))
          : ListView(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Center(
                  child: Column(children: [
                    Text(s.day.next == null ? 'انتهت صلوات اليوم' : s.day.next!.nameAr,
                        style: TextStyle(fontSize: 15, color: Islami.ink2)),
                    if (s.day.next != null)
                      Text(formatTime(s.day.next!.time),
                          style: TextStyle(fontSize: 52, fontWeight: FontWeight.w600, color: Islami.emerald, height: 1.2)),
                    if (s.day.remaining != null)
                      Text(formatRemaining(s.day.remaining!), style: TextStyle(color: Islami.gold, fontWeight: FontWeight.w600)),
                  ]),
                ),
                SizedBox(height: 20),
                Card2(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(children: [
                    for (final e in s.day.entries) _row(e, s.day.next),
                  ]),
                ),
                SizedBox(height: 12),
                Text(
                  s.usingFallback
                      ? 'المواقيت محسوبة للقاهرة لأن إذن الموقع مش متاح · الهيئة المصرية العامة للمساحة'
                      : 'محسوبة لموقعك · الهيئة المصرية العامة للمساحة',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Islami.ink3),
                ),
              ],
            ),
    );
  }

  Widget _row(PrayerEntry e, PrayerEntry? next) {
    final isNext = next != null && next.time == e.time;
    final isSunrise = e.prayer == Prayer.sunrise;
    final passed = e.time.isBefore(DateTime.now());
    return Container(
      height: 54,
      margin: EdgeInsets.symmetric(vertical: isNext ? 4 : 0),
      padding: EdgeInsets.symmetric(horizontal: isNext ? 12 : 0),
      decoration: isNext ? BoxDecoration(color: Islami.emerald, borderRadius: BorderRadius.circular(12)) : null,
      child: Row(children: [
        SizedBox(
          width: 70,
          child: Text(e.nameAr,
              style: TextStyle(
                  fontWeight: isSunrise ? FontWeight.w400 : FontWeight.w600,
                  color: isNext ? Colors.white : (isSunrise ? Islami.ink3 : Islami.ink))),
        ),
        Expanded(
          child: Text(formatTime(e.time), style: TextStyle(color: isNext ? Colors.white : Islami.ink2, fontSize: 15)),
        ),
        if (isNext)
          Text('الجاية', style: TextStyle(color: Islami.goldSoft, fontSize: 12, fontWeight: FontWeight.w600))
        else if (!isSunrise)
          Icon(passed ? Icons.check_circle : Icons.circle_outlined, size: 22, color: passed ? Islami.emerald : Islami.muted),
      ]),
    );
  }
}
