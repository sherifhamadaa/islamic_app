import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter_compass/flutter_compass.dart';

class QiblaReading {
  final double qiblaBearing;
  final double? heading;
  final double distanceKm;
  const QiblaReading(this.qiblaBearing, this.heading, this.distanceKm);

  double? get needleAngle => heading == null ? null : (qiblaBearing - heading! + 360) % 360;

  bool get isAligned {
    final a = needleAngle;
    if (a == null) return false;
    return a < 3 || a > 357;
  }
}

class QiblaService {
  static const double _kaabaLat = 21.4225;
  static const double _kaabaLng = 39.8262;

  double bearing(Coordinates c) => Qibla(c).direction;

  double distanceKm(Coordinates c) {
    double rad(double d) => d * math.pi / 180;
    final lat1 = rad(c.latitude), lat2 = rad(_kaabaLat);
    final dLng = rad(_kaabaLng - c.longitude);
    final cosAngle = math.sin(lat1) * math.sin(lat2) + math.cos(lat1) * math.cos(lat2) * math.cos(dLng);
    return 6371 * math.acos(cosAngle.clamp(-1.0, 1.0));
  }

  Stream<QiblaReading> watch(Coordinates c) {
    final b = bearing(c);
    final d = distanceKm(c);
    final events = FlutterCompass.events;
    if (events == null) {
      return Stream.value(QiblaReading(b, null, d));
    }
    return events.map((e) => QiblaReading(b, e.heading, d));
  }
}
