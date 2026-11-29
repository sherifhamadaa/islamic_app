import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerEntry {
  final Prayer prayer;
  final String nameAr;
  final DateTime time;
  const PrayerEntry(this.prayer, this.nameAr, this.time);
}

class PrayerDay {
  final List<PrayerEntry> entries;
  final PrayerEntry? next;
  final Duration? remaining;
  const PrayerDay(this.entries, this.next, this.remaining);
}

class PrayerService {
  static const Map<Prayer, String> _names = {
    Prayer.fajr: 'الفجر',
    Prayer.sunrise: 'الشروق',
    Prayer.dhuhr: 'الظهر',
    Prayer.asr: 'العصر',
    Prayer.maghrib: 'المغرب',
    Prayer.isha: 'العشاء',
  };

  CalculationParameters parameters() {
    final params = CalculationMethod.egyptian.getParameters();
    params.madhab = Madhab.shafi;
    params.methodAdjustments = PrayerAdjustments();
    params.adjustments = PrayerAdjustments();
    return params;
  }

  Future<Coordinates> currentCoordinates() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw StateError('location-permission-denied');
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 12)),
      );
      return Coordinates(position.latitude, position.longitude);
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) rethrow;
      return Coordinates(last.latitude, last.longitude);
    }
  }

  PrayerDay forDate(Coordinates coordinates, DateTime date, {DateTime? now}) {
    final times = PrayerTimes(coordinates, DateComponents.from(date), parameters());
    final entries = [
      for (final p in [Prayer.fajr, Prayer.sunrise, Prayer.dhuhr, Prayer.asr, Prayer.maghrib, Prayer.isha])
        PrayerEntry(p, _names[p]!, times.timeForPrayer(p)!),
    ];
    final at = now ?? DateTime.now();
    PrayerEntry? next;
    for (final e in entries) {
      if (e.prayer != Prayer.sunrise && e.time.isAfter(at)) {
        next = e;
        break;
      }
    }
    if (next == null) {
      final tomorrow = DateTime(date.year, date.month, date.day + 1);
      final fajr = PrayerTimes(coordinates, DateComponents.from(tomorrow), parameters()).fajr;
      next = PrayerEntry(Prayer.fajr, _names[Prayer.fajr]!, fajr);
    }
    return PrayerDay(entries, next, next.time.difference(at));
  }

  Future<PrayerDay> today() async {
    final coordinates = await currentCoordinates();
    return forDate(coordinates, DateTime.now());
  }
}
