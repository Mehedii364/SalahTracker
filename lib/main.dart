import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'guide.dart';

// Salah Tracker (নামাজ ট্র্যাকার) — offline prayer times + tracker.
// MD. MEHEDI HASAN · Mehedi364 · WAFA ZONE
// Times are calculated on-device from the district coordinates and are
// labelled হিসাবকৃত (calculated); mosque jamaat times may differ.

const _green = Color(0xFF0B6B4F);
const _gold = Color(0xFFC9A227);

class District {
  final String bn, en;
  final double lat, lng;
  const District(this.bn, this.en, this.lat, this.lng);
}

// 64 district headquarters of Bangladesh (approx. coordinates).
const districts = <District>[
  District('গাইবান্ধা', 'Gaibandha', 25.3288, 89.5281),
  District('ঢাকা', 'Dhaka', 23.8103, 90.4125),
  District('গাজীপুর', 'Gazipur', 23.9999, 90.4203),
  District('নারায়ণগঞ্জ', 'Narayanganj', 23.6238, 90.5000),
  District('নরসিংদী', 'Narsingdi', 23.9226, 90.7151),
  District('টাঙ্গাইল', 'Tangail', 24.2513, 89.9167),
  District('কিশোরগঞ্জ', 'Kishoreganj', 24.4449, 90.7766),
  District('মানিকগঞ্জ', 'Manikganj', 23.8644, 90.0047),
  District('মুন্সীগঞ্জ', 'Munshiganj', 23.5422, 90.5305),
  District('রাজবাড়ী', 'Rajbari', 23.7574, 89.6444),
  District('মাদারীপুর', 'Madaripur', 23.1641, 90.1897),
  District('গোপালগঞ্জ', 'Gopalganj', 23.0050, 89.8266),
  District('শরীয়তপুর', 'Shariatpur', 23.2423, 90.4348),
  District('ফরিদপুর', 'Faridpur', 23.6070, 89.8429),
  District('চট্টগ্রাম', 'Chattogram', 22.3569, 91.7832),
  District('কক্সবাজার', 'Cox\'s Bazar', 21.4272, 92.0058),
  District('কুমিল্লা', 'Cumilla', 23.4607, 91.1809),
  District('ফেনী', 'Feni', 23.0159, 91.3976),
  District('ব্রাহ্মণবাড়িয়া', 'Brahmanbaria', 23.9608, 91.1115),
  District('রাঙ্গামাটি', 'Rangamati', 22.7324, 92.2985),
  District('নোয়াখালী', 'Noakhali', 22.8696, 91.0995),
  District('চাঁদপুর', 'Chandpur', 23.2333, 90.6333),
  District('লক্ষ্মীপুর', 'Lakshmipur', 22.9425, 90.8412),
  District('খাগড়াছড়ি', 'Khagrachhari', 23.1193, 91.9847),
  District('বান্দরবান', 'Bandarban', 22.1953, 92.2184),
  District('রাজশাহী', 'Rajshahi', 24.3745, 88.6042),
  District('বগুড়া', 'Bogura', 24.8510, 89.3711),
  District('পাবনা', 'Pabna', 24.0064, 89.2372),
  District('সিরাজগঞ্জ', 'Sirajganj', 24.4533, 89.7000),
  District('নাটোর', 'Natore', 24.4206, 89.0000),
  District('জয়পুরহাট', 'Joypurhat', 25.0968, 89.0227),
  District('চাঁপাইনবাবগঞ্জ', 'Chapai Nawabganj', 24.5965, 88.2775),
  District('নওগাঁ', 'Naogaon', 24.8236, 88.9318),
  District('খুলনা', 'Khulna', 22.8456, 89.5403),
  District('যশোর', 'Jashore', 23.1697, 89.2137),
  District('সাতক্ষীরা', 'Satkhira', 22.7185, 89.0705),
  District('মেহেরপুর', 'Meherpur', 23.7623, 88.6318),
  District('নড়াইল', 'Narail', 23.1725, 89.5120),
  District('চুয়াডাঙ্গা', 'Chuadanga', 23.6401, 88.8418),
  District('কুষ্টিয়া', 'Kushtia', 23.9013, 89.1205),
  District('মাগুরা', 'Magura', 23.4873, 89.4198),
  District('বাগেরহাট', 'Bagerhat', 22.6516, 89.7859),
  District('ঝিনাইদহ', 'Jhenaidah', 23.5450, 89.1726),
  District('বরিশাল', 'Barishal', 22.7010, 90.3535),
  District('ঝালকাঠি', 'Jhalokati', 22.6406, 90.1987),
  District('পটুয়াখালী', 'Patuakhali', 22.3596, 90.3299),
  District('পিরোজপুর', 'Pirojpur', 22.5791, 89.9759),
  District('ভোলা', 'Bhola', 22.6859, 90.6482),
  District('বরগুনা', 'Barguna', 22.0953, 90.1121),
  District('সিলেট', 'Sylhet', 24.9045, 91.8611),
  District('মৌলভীবাজার', 'Moulvibazar', 24.4829, 91.7774),
  District('হবিগঞ্জ', 'Habiganj', 24.3745, 91.4155),
  District('সুনামগঞ্জ', 'Sunamganj', 25.0658, 91.3950),
  District('রংপুর', 'Rangpur', 25.7439, 89.2752),
  District('দিনাজপুর', 'Dinajpur', 25.6279, 88.6332),
  District('কুড়িগ্রাম', 'Kurigram', 25.8072, 89.6362),
  District('লালমনিরহাট', 'Lalmonirhat', 25.9923, 89.2847),
  District('নীলফামারী', 'Nilphamari', 25.9318, 88.8560),
  District('পঞ্চগড়', 'Panchagarh', 26.3411, 88.5542),
  District('ঠাকুরগাঁও', 'Thakurgaon', 26.0337, 88.4617),
  District('ময়মনসিংহ', 'Mymensingh', 24.7471, 90.4203),
  District('জামালপুর', 'Jamalpur', 24.9375, 89.9375),
  District('শেরপুর', 'Sherpur', 25.0205, 90.0153),
  District('নেত্রকোণা', 'Netrokona', 24.8700, 90.7279),
];

const waqts = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
const waqtBn = {
  'fajr': 'ফজর', 'dhuhr': 'যোহর', 'asr': 'আসর',
  'maghrib': 'মাগরিব', 'isha': 'এশা', 'sunrise': 'সূর্যোদয়',
};
const waqtEn = {
  'fajr': 'Fajr', 'dhuhr': 'Dhuhr', 'asr': 'Asr',
  'maghrib': 'Maghrib', 'isha': 'Isha', 'sunrise': 'Sunrise',
};

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;
double _fix(double a, double b) => a - b * (a / b).floorToDouble();

/// Standard solar prayer-time calculation (PrayTimes algorithm).
/// [method]: 'mwl' (Fajr 18°, Isha 17°) or 'karachi' (18°/18°).
/// [asrFactor]: 2 = Hanafi, 1 = Shafi. Timezone fixed UTC+6 (Bangladesh).
Map<String, DateTime> prayerTimes(
    DateTime date, double lat, double lng, String method, int asrFactor) {
  final fajrAngle = 18.0;
  final ishaAngle = method == 'karachi' ? 18.0 : 17.0;
  // Julian day
  var y = date.year, m = date.month;
  if (m <= 2) { y -= 1; m += 12; }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  final jd = (365.25 * (y + 4716)).floor() +
      (30.6001 * (m + 1)).floor() + date.day + b - 1524.5;
  final d = jd - 2451545.0;
  final g = _fix(357.529 + 0.98560028 * d, 360);
  final q = _fix(280.459 + 0.98564736 * d, 360);
  final l = _fix(q + 1.915 * math.sin(_rad(g)) +
      0.020 * math.sin(_rad(2 * g)), 360);
  final e = 23.439 - 0.00000036 * d;
  final ra = _fix(
      _deg(math.atan2(math.cos(_rad(e)) * math.sin(_rad(l)),
              math.cos(_rad(l)))) /
          15,
      24);
  final decl = _deg(math.asin(math.sin(_rad(e)) * math.sin(_rad(l))));
  final eqt = q / 15 - ra;
  final noon = 12 + 6 - lng / 15 - eqt; // local solar noon (UTC+6)

  double hourAngle(double angle) {
    final cosH = (-math.sin(_rad(angle)) -
            math.sin(_rad(decl)) * math.sin(_rad(lat))) /
        (math.cos(_rad(decl)) * math.cos(_rad(lat)));
    return _deg(math.acos(cosH.clamp(-1.0, 1.0))) / 15;
  }

  double asrTime() {
    final angle = -_deg(math.atan(
        1 / (asrFactor + math.tan(_rad((lat - decl).abs())))));
    return noon + hourAngle(angle);
  }

  DateTime at(double hours) {
    final mins = (hours * 60).round();
    return DateTime(date.year, date.month, date.day)
        .add(Duration(minutes: mins));
  }

  return {
    'fajr': at(noon - hourAngle(fajrAngle)),
    'sunrise': at(noon - hourAngle(0.833)),
    'dhuhr': at(noon + 1 / 60),
    'asr': at(asrTime()),
    'maghrib': at(noon + hourAngle(0.833)),
    'isha': at(noon + hourAngle(ishaAngle)),
  };
}

/// Qibla bearing (degrees from true north) to the Kaaba.
double qiblaBearing(double lat, double lng) {
  const kLat = 21.4225, kLng = 39.8262;
  final dLng = _rad(kLng - lng);
  final y = math.sin(dLng);
  final x = math.cos(_rad(lat)) * math.tan(_rad(kLat)) -
      math.sin(_rad(lat)) * math.cos(dLng);
  return _fix(_deg(math.atan2(y, x)), 360);
}

String bnDigits(Object v) {
  const map = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return v.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : map[i];
  }).join();
}

String fmtTime(DateTime t, bool bn) {
  var h = t.hour % 12;
  if (h == 0) h = 12;
  final mm = t.minute.toString().padLeft(2, '0');
  final s = '$h:$mm';
  return bn ? bnDigits(s) : s;
}

/// Arithmetic (tabular) Hijri date — labelled হিসাবকৃত in the UI;
/// moon-sighting dates may differ by a day.
({int y, int m, int d}) hijriDate(DateTime date) {
  var y = date.year, m = date.month;
  if (m <= 2) { y -= 1; m += 12; }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  final jd = (365.25 * (y + 4716)).floor() +
      (30.6001 * (m + 1)).floor() + date.day + b - 1524.5;
  final days = (jd - 1948439.5).floor(); // days since 1 Muharram 1 AH
  final hy = ((30 * days + 10646) / 10631).floor();
  final startOfYear = (hy - 1) * 354 + ((3 + 11 * hy) / 30).floor();
  var rem = days - startOfYear;
  var hm = 1;
  while (hm <= 12) {
    final len = (hm % 2 == 1) ? 30 : 29;
    if (rem < len) break;
    rem -= len;
    hm++;
  }
  if (hm > 12) { hm = 12; rem = 29; }
  return (y: hy, m: hm, d: rem + 1);
}

const hijriMonthsBn = [
  'মুহাররম', 'সফর', 'রবিউল আউয়াল', 'রবিউস সানি', 'জুমাদাল উলা',
  'জুমাদাস সানি', 'রজব', 'শাবান', 'রমজান', 'শাওয়াল', 'জিলকদ', 'জিলহজ'
];
const hijriMonthsEn = [
  'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula',
  'Jumada al-Thani', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal',
  'Dhu al-Qadah', 'Dhu al-Hijjah'
];

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  bool bn = true;
  bool dark = false;
  bool notify = false;
  int districtIdx = 0;
  String method = 'karachi';
  int asrFactor = 2;
  // marks[dateKey][waqt] = 'jamaat' | 'alone' | 'qaza'
  Map<String, Map<String, String>> marks = {};
  int qazaAdjust = 0;
  Map<String, int> tasbih = {};
  int tasbihTarget = 33;
  int notifyAdvance = 0; // minutes before prayer
  bool kahfReminder = true;
  Map<String, bool> fasting = {}; // dateKey -> fasted
  List<String> profiles = ['আমি'];
  // qazaNotes[dateKey][waqt] = {'reason': ..., 'note': ...}
  Map<String, Map<String, Map<String, String>>> qazaNotes = {};
  Map<String, String> dailyNotes = {}; // dateKey -> note
  double quranFont = 22;
  bool showAr = true, showBn = true, showEn = false;
  int lastSurah = 1, lastAyah = 1;
  List<String> ayahBookmarks = []; // "surah:ayah" 
  Map<String, Map<String, String>> prayerNotes = {}; // dateKey -> waqt -> note
  String profile = 'আমি';

  District get district => districts[districtIdx];
  double? gpsLat, gpsLng;
  bool useGps = false;
  double get lat => (useGps && gpsLat != null) ? gpsLat! : district.lat;
  double get lng => (useGps && gpsLng != null) ? gpsLng! : district.lng;
  District get nearestDistrict {
    var best = districts.first;
    var bestD = double.infinity;
    for (final d in districts) {
      final dd = math.pow(d.lat - lat, 2) + math.pow(d.lng - lng, 2);
      if (dd < bestD) { bestD = dd.toDouble(); best = d; }
    }
    return best;
  }
  String get locationLabel => useGps && gpsLat != null
      ? '${nearestDistrict.bn} (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})'
      : district.bn;
  String t(String bnText, String enText) => bn ? bnText : enText;
  String num(Object v) => bn ? bnDigits(v) : '$v';

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    bn = _p!.getBool('bn') ?? true;
    dark = _p!.getBool('dark') ?? false;
    notify = _p!.getBool('notify') ?? false;
    districtIdx = _p!.getInt('district') ?? 0;
    method = _p!.getString('method') ?? 'karachi';
    asrFactor = _p!.getInt('asr') ?? 2;
    qazaAdjust = _p!.getInt('qazaAdjust') ?? 0;
    tasbihTarget = _p!.getInt('tasbihTarget') ?? 33;
    gpsLat = _p!.getDouble('gpsLat');
    gpsLng = _p!.getDouble('gpsLng');
    useGps = _p!.getBool('useGps') ?? false;
    notifyAdvance = _p!.getInt('notifyAdvance') ?? 0;
    kahfReminder = _p!.getBool('kahfReminder') ?? true;
    profiles = _p!.getStringList('profiles') ?? ['আমি'];
    profile = _p!.getString('profile') ?? profiles.first;
    final praw = _p!.getString('marks_$profile');
    if (praw != null) {
      final decoded = jsonDecode(praw) as Map<String, dynamic>;
      marks = decoded.map((k, v) => MapEntry(
          k, (v as Map<String, dynamic>).map((a, b) => MapEntry(a, '$b'))));
    }
    final qraw = _p!.getString('qazaNotes');
    if (qraw != null) {
      final decoded = jsonDecode(qraw) as Map<String, dynamic>;
      qazaNotes = decoded.map((k, v) => MapEntry(
          k,
          (v as Map<String, dynamic>).map((a, b) => MapEntry(a,
              (b as Map<String, dynamic>)
                  .map((c, d) => MapEntry(c, '$d'))))));
    }
    final draw = _p!.getString('dailyNotes');
    if (draw != null) {
      dailyNotes = (jsonDecode(draw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, '$v'));
    }
    final pnraw = _p!.getString('prayerNotes');
    if (pnraw != null) {
      prayerNotes = (jsonDecode(pnraw) as Map<String, dynamic>).map((k, v) =>
          MapEntry(k, (v as Map<String, dynamic>)
              .map((a, b) => MapEntry(a, '$b'))));
    }
    quranFont = _p!.getDouble('quranFont') ?? 22;
    showAr = _p!.getBool('showAr') ?? true;
    showBn = _p!.getBool('showBn') ?? true;
    showEn = _p!.getBool('showEn') ?? false;
    lastSurah = _p!.getInt('lastSurah') ?? 1;
    lastAyah = _p!.getInt('lastAyah') ?? 1;
    ayahBookmarks = _p!.getStringList('ayahBookmarks') ?? [];
    final fraw = _p!.getString('fasting');
    if (fraw != null) {
      fasting = (jsonDecode(fraw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v == true));
    }
    final raw = _p!.getString('marks');
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      marks = decoded.map((k, v) => MapEntry(
          k, (v as Map<String, dynamic>).map((a, b) => MapEntry(a, '$b'))));
    }
    final traw = _p!.getString('tasbih');
    if (traw != null) {
      tasbih = (jsonDecode(traw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, int.parse('$v')));
    }
    notifyListeners();
  }

  void _save() {
    _p?.setBool('bn', bn);
    _p?.setBool('dark', dark);
    _p?.setBool('notify', notify);
    _p?.setInt('district', districtIdx);
    _p?.setString('method', method);
    _p?.setInt('asr', asrFactor);
    _p?.setInt('qazaAdjust', qazaAdjust);
    _p?.setInt('tasbihTarget', tasbihTarget);
    _p?.setString('marks', jsonEncode(marks));
    _p?.setString('tasbih', jsonEncode(tasbih));
    if (gpsLat != null) _p?.setDouble('gpsLat', gpsLat!);
    if (gpsLng != null) _p?.setDouble('gpsLng', gpsLng!);
    _p?.setBool('useGps', useGps);
    _p?.setInt('notifyAdvance', notifyAdvance);
    _p?.setBool('kahfReminder', kahfReminder);
    _p?.setString('fasting', jsonEncode(fasting));
    _p?.setStringList('profiles', profiles);
    _p?.setString('profile', profile);
    _p?.setString('marks_$profile', jsonEncode(marks));
    _p?.setString('qazaNotes', jsonEncode(qazaNotes));
    _p?.setString('dailyNotes', jsonEncode(dailyNotes));
    _p?.setString('prayerNotes', jsonEncode(prayerNotes));
    _p?.setDouble('quranFont', quranFont);
    _p?.setBool('showAr', showAr);
    _p?.setBool('showBn', showBn);
    _p?.setBool('showEn', showEn);
    _p?.setInt('lastSurah', lastSurah);
    _p?.setInt('lastAyah', lastAyah);
    _p?.setStringList('ayahBookmarks', ayahBookmarks);
  }

  void update(void Function() fn) {
    fn();
    _save();
    notifyListeners();
    if (notify) scheduleNotifications(this);
  }

  Map<String, DateTime> timesFor(DateTime d) =>
      prayerTimes(d, lat, lng, method, asrFactor);

  /// Returns null on success, or a Bangla/English error message.
  Future<String?> fetchGps() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return t('ফোনের Location/GPS চালু করো', 'Turn on device Location/GPS');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return t('Location permission দেওয়া হয়নি — জেলা বেছে নাও',
            'Location permission denied — pick a district');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      update(() {
        gpsLat = pos.latitude;
        gpsLng = pos.longitude;
        useGps = true;
      });
      return null;
    } catch (_) {
      return t('GPS পাওয়া যায়নি — জেলা বেছে নাও',
          'GPS unavailable — pick a district');
    }
  }

  void switchProfile(String name) {
    _p?.setString('marks_$profile', jsonEncode(marks));
    _p?.setString('qazaNotes', jsonEncode(qazaNotes));
    profile = name;
    final raw = _p?.getString('marks_$profile');
    marks = {};
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      marks = decoded.map((k, v) => MapEntry(
          k, (v as Map<String, dynamic>).map((a, b) => MapEntry(a, '$b'))));
    }
    _save();
    notifyListeners();
  }

  int doneOn(DateTime d) => marks[dateKey(d)]?.length ?? 0;

  int get streak {
    var count = 0;
    var day = DateTime.now();
    if (doneOn(day) < 5) day = day.subtract(const Duration(days: 1));
    while (doneOn(day) == 5) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get qazaCount {
    var n = qazaAdjust;
    for (final day in marks.values) {
      n += day.values.where((v) => v == 'qaza').length;
    }
    return n < 0 ? 0 : n;
  }
}

final _notifications = FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  try {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    await _notifications.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
  } catch (_) {
    // Notifications are optional; never block the app.
  }
}

Future<void> scheduleNotifications(AppState s) async {
  try {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await _notifications.cancelAll();
    if (!s.notify) return;
    var id = 0;
    for (var offset = 0; offset < 7; offset++) {
      final day = DateTime.now().add(Duration(days: offset));
      final times = s.timesFor(day);
      for (final w in waqts) {
        final when = times[w]!.subtract(Duration(minutes: s.notifyAdvance));
        if (when.isBefore(DateTime.now())) continue;
        await _notifications.zonedSchedule(
          id++,
          s.t('নামাজের সময়', 'Prayer time'),
          s.t('${waqtBn[w]} — ${fmtTime(when, true)}',
              '${waqtEn[w]} — ${fmtTime(when, false)}'),
          tz.TZDateTime.from(when, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'prayer_times', 'Prayer times',
              importance: Importance.high, priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
    if (s.kahfReminder) {
      var friday = DateTime.now();
      while (friday.weekday != DateTime.friday ||
          friday.hour >= 9 && friday.day == DateTime.now().day) {
        friday = friday.add(const Duration(days: 1));
        if (friday.weekday == DateTime.friday) break;
      }
      final when = DateTime(friday.year, friday.month, friday.day, 9);
      if (when.isAfter(DateTime.now())) {
        await _notifications.zonedSchedule(
          999,
          s.t('জুমার দিন', "Jumu'ah"),
          s.t('সূরা কাহফ পড়ার কথা মনে আছে তো?',
              'Reminder: read Surah Al-Kahf today'),
          tz.TZDateTime.from(when, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'prayer_times', 'Prayer times',
              importance: Importance.high, priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  } catch (_) {
    // Optional feature; ignore failures.
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotifications();
  final state = AppState();
  await state.load();
  if (state.notify) scheduleNotifications(state);
  if (state.gpsLat == null) {
    // First launch: try GPS once; district picker remains as fallback.
    state.fetchGps();
  }
  runApp(SalahApp(state: state));
}

class SalahApp extends StatelessWidget {
  final AppState state;
  const SalahApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Salah Tracker',
        debugShowCheckedModeBanner: false,
        themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: HomePage(state: state),
      ),
    );
  }
}

ThemeData _theme(Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: _green, brightness: b);
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'NotoSansBengali',
    colorScheme: scheme,
    scaffoldBackgroundColor:
        b == Brightness.light ? const Color(0xFFF4F7F2) : null,
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .55)),
      ),
      margin: const EdgeInsets.only(bottom: 10),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      indicatorColor: _gold.withValues(alpha: .28),
      labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _green,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontFamily: 'NotoSansBengali',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
  );
}

class HomePage extends StatefulWidget {
  final AppState state;
  const HomePage({super.key, required this.state});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = [
      TodayPage(state: s),
      TrackerPage(state: s),
      TasbihPage(state: s),
      QiblaPage(state: s),
      LearnPage(
        bn: s.bn,
        onQuran: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => QuranPage(state: s))),
        onAzkar: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => AzkarPage(state: s))),
        onNames: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => NamesPage(state: s))),
        onMunajat: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => MunajatPage(state: s))),
        onTasbih: () => setState(() => _tab = 2),
        onQibla: () => setState(() => _tab = 3),
      ),
      MorePage(state: s),
    ];
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(s.t('নামাজ ট্র্যাকার', 'Salah Tracker')),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: s.t('সেটিংস', 'Settings'),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => Scaffold(
                            appBar: AppBar(
                                title: Text(s.t('সেটিংস', 'Settings'))),
                            body: SettingsPage(state: s),
                          ))),
            ),
          ],
        ),
        body: pages[_tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.schedule),
                label: s.t('আজ', 'Today')),
            NavigationDestination(
                icon: const Icon(Icons.calendar_month),
                label: s.t('ট্র্যাকার', 'Tracker')),
            NavigationDestination(
                icon: const Icon(Icons.touch_app),
                label: s.t('তাসবিহ', 'Tasbih')),
            NavigationDestination(
                icon: const Icon(Icons.explore),
                label: s.t('কিবলা', 'Qibla')),
            NavigationDestination(
                icon: const Icon(Icons.school),
                label: s.t('শিখুন', 'Learn')),
            NavigationDestination(
                icon: const Icon(Icons.menu_book),
                label: s.t('আরো', 'More')),
          ],
        ),
      ),
    );
  }
}

class TodayPage extends StatefulWidget {
  final AppState state;
  const TodayPage({super.key, required this.state});
  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
        const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final now = DateTime.now();
    final times = s.timesFor(now);
    final tomorrow = s.timesFor(now.add(const Duration(days: 1)));
    String? nextW;
    DateTime? nextT;
    for (final w in waqts) {
      if (times[w]!.isAfter(now)) {
        nextW = w;
        nextT = times[w];
        break;
      }
    }
    nextW ??= 'fajr';
    nextT ??= tomorrow['fajr'];
    final diff = nextT!.difference(now);
    final done = s.doneOn(now);
    final todayMarks = s.marks[dateKey(now)] ?? {};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: _green,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: done / 5,
                        strokeWidth: 8,
                        color: _gold,
                        backgroundColor: Colors.white24,
                      ),
                      Center(
                        child: Text(s.num('$done/5'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('পরবর্তী: ${waqtBn[nextW]} ${fmtTime(nextT, true)}',
                            'Next: ${waqtEn[nextW]} ${fmtTime(nextT, false)}'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        s.t(
                            'বাকি ${s.num(diff.inHours)} ঘণ্টা ${s.num(diff.inMinutes % 60)} মিনিট',
                            'In ${diff.inHours}h ${diff.inMinutes % 60}m'),
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '📍 ${s.useGps ? s.locationLabel : (s.bn ? s.district.bn : s.district.en)}'
                        '${s.useGps ? ' (GPS)' : ''}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        s.t('সূর্যোদয় ${fmtTime(times['sunrise']!, true)} · হিসাবকৃত সময়, জামাতের সময় ভিন্ন হতে পারে',
                            'Sunrise ${fmtTime(times['sunrise']!, false)} · Calculated times; jamaat may differ'),
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _hijriCard(s, now, times),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.note_alt, color: _green),
            title: Text(s.t('আজকের নোট', "Today's note")),
            subtitle: Text(
              (s.dailyNotes[dateKey(now)] ?? '').isEmpty
                  ? s.t('নোট লিখতে চাপ দাও', 'Tap to write a note')
                  : s.dailyNotes[dateKey(now)]!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.edit),
            onTap: () => _dailyNoteDialog(context, s, now),
          ),
        ),
        const SizedBox(height: 12),
        for (final w in waqts)
          Card(
            child: ListTile(
              leading: Icon(
                todayMarks[w] == null
                    ? Icons.circle_outlined
                    : Icons.check_circle,
                color: todayMarks[w] == null ? null : _green,
                size: 32,
              ),
              title: Text(
                  w == 'dhuhr' && now.weekday == DateTime.friday
                      ? s.t('জুমা', "Jumu'ah")
                      : (s.bn ? waqtBn[w]! : waqtEn[w]!),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: Text(switch (todayMarks[w]) {
                'jamaat' => s.t('জামাতে পড়েছি', 'Prayed in jamaat'),
                'alone' => s.t('একা পড়েছি', 'Prayed alone'),
                'qaza' => s.t('কাজা', 'Qaza'),
                _ => s.t('চিহ্ন দিতে চাপ দাও', 'Tap to mark'),
              }),
              trailing: Text(fmtTime(times[w]!, s.bn),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              onTap: () => _markSheet(context, s, w),
            ),
          ),
      ],
    );
  }

  void _markSheet(BuildContext context, AppState s, String w) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                  w == 'dhuhr' && DateTime.now().weekday == DateTime.friday
                      ? s.t('জুমা', "Jumu'ah")
                      : (s.bn ? waqtBn[w]! : waqtEn[w]!),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final (value, bnLabel, enLabel) in [
              ('jamaat', 'জামাতে পড়েছি', 'Prayed in jamaat'),
              ('alone', 'একা পড়েছি', 'Prayed alone'),
              ('qaza', 'কাজা হয়েছে', 'Missed (qaza)'),
              ('clear', 'চিহ্ন মুছো', 'Clear mark'),
              ('note', 'নোট লিখো', 'Add note'),
            ])
              ListTile(
                leading: const Icon(Icons.check),
                title: Text(s.t(bnLabel, enLabel)),
                onTap: () {
                  if (value == 'note') {
                    Navigator.pop(ctx);
                    _prayerNoteDialog(context, s, w);
                    return;
                  }
                  s.update(() {
                    final key = dateKey(DateTime.now());
                    s.marks.putIfAbsent(key, () => {});
                    if (value == 'clear') {
                      s.marks[key]!.remove(w);
                      s.qazaNotes[key]?.remove(w);
                    } else {
                      s.marks[key]![w] = value;
                    }
                  });
                  Navigator.pop(ctx);
                  if (value == 'qaza') _qazaNoteDialog(context, s, w);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class TrackerPage extends StatelessWidget {
  final AppState state;
  const TrackerPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    var weekDone = 0, monthDone = 0;
    for (var i = 0; i < 7; i++) {
      weekDone += s.doneOn(now.subtract(Duration(days: i)));
    }
    for (var d = 1; d <= daysInMonth; d++) {
      monthDone += s.doneOn(DateTime(now.year, now.month, d));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _stat(s, '🔥 ${s.num(s.streak)}',
                s.t('দিনের streak', 'day streak')),
            _stat(s, s.num('$weekDone/35'), s.t('এই সপ্তাহ', 'this week')),
            _stat(s, s.num('$monthDone/${daysInMonth * 5}'),
                s.t('এই মাস', 'this month')),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('এই মাসের ক্যালেন্ডার', 'This month'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var i = 1; i < first.weekday % 7 + 1; i++)
                      const SizedBox(),
                    for (var d = 1; d <= daysInMonth; d++)
                      _dayCell(context, s, DateTime(now.year, now.month, d), now),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.history, color: _gold),
            title: Text(s.t('কাজা বাকি: ${s.num(s.qazaCount)} ওয়াক্ত',
                'Qaza remaining: ${s.qazaCount}')),
            subtitle: Text(s.t('আগের কাজা যোগ/বাদ দিতে বোতাম চাপো',
                'Adjust past qaza with the buttons')),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => s.update(() => s.qazaAdjust--),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => s.update(() => s.qazaAdjust++),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _stat(AppState s, String value, String label) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.bold)),
                Text(label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      );

  Widget _dayCell(BuildContext context, AppState s, DateTime day, DateTime now) {
    final done = s.doneOn(day);
    final isToday = dateKey(day) == dateKey(now);
    final future = day.isAfter(now);
    return GestureDetector(
      onTap: () => _dayDetail(context, s, day),
      child: Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: future
            ? null
            : done == 5
                ? _green
                : done > 0
                    ? _green.withValues(alpha: 0.35)
                    : Colors.red.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: _gold, width: 2) : null,
      ),
      child: Center(
        child: Text(
          s.num(day.day),
          style: TextStyle(
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            color: done == 5 ? Colors.white : null,
          ),
        ),
      ),
      ),
    );
  }
}

class TasbihPage extends StatelessWidget {
  final AppState state;
  const TasbihPage({super.key, required this.state});

  static const dhikr = [
    ('subhanallah', 'সুবহানাল্লাহ', 'SubhanAllah'),
    ('alhamdulillah', 'আলহামদুলিল্লাহ', 'Alhamdulillah'),
    ('allahuakbar', 'আল্লাহু আকবার', 'Allahu Akbar'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = state;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 33, label: Text(s.num(33))),
            ButtonSegment(value: 99, label: Text(s.num(99))),
            ButtonSegment(value: 100, label: Text(s.num(100))),
          ],
          selected: {s.tasbihTarget},
          onSelectionChanged: (v) =>
              s.update(() => s.tasbihTarget = v.first),
        ),
        const SizedBox(height: 16),
        for (final (key, bnLabel, enLabel) in dhikr)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(s.t(bnLabel, enLabel),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      final next = (s.tasbih[key] ?? 0) + 1;
                      if (next % s.tasbihTarget == 0) {
                        HapticFeedback.heavyImpact();
                      } else {
                        HapticFeedback.selectionClick();
                      }
                      s.update(() => s.tasbih[key] = next);
                    },
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: const BoxDecoration(
                        color: _green,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          s.num((s.tasbih[key] ?? 0) % s.tasbihTarget == 0 &&
                                  (s.tasbih[key] ?? 0) > 0
                              ? s.tasbihTarget
                              : (s.tasbih[key] ?? 0) % s.tasbihTarget),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(s.t(
                      'মোট ${s.num(s.tasbih[key] ?? 0)} · লক্ষ্য ${s.num(s.tasbihTarget)}',
                      'Total ${s.tasbih[key] ?? 0} · target ${s.tasbihTarget}')),
                  TextButton(
                    onPressed: () => s.update(() => s.tasbih[key] = 0),
                    child: Text(s.t('রিসেট', 'Reset')),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class QiblaPage extends StatelessWidget {
  final AppState state;
  const QiblaPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final bearing = qiblaBearing(s.lat, s.lng);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  s.t('কিবলার দিক', 'Qibla direction'),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text('📍 ${s.locationLabel}${s.useGps ? ' (GPS)' : ''}'),
                const SizedBox(height: 16),
                SizedBox(
                  width: 260,
                  height: 260,
                  child: CustomPaint(
                    painter: _QiblaPainter(bearing, s.bn),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.t('উত্তর থেকে ${s.num(bearing.toStringAsFixed(1))}° পশ্চিমে',
                      '${bearing.toStringAsFixed(1)}° from true north'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  s.t('ফোনের compass app দিয়ে উত্তর বের করে এই কোণে ঘুরলেই কিবলা। দিকটি জেলার/ GPS অবস্থান থেকে হিসাবকৃত।',
                      'Find north with a compass app, then turn to this bearing. Calculated from your saved location.'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QiblaPainter extends CustomPainter {
  final double bearing;
  final bool bn;
  _QiblaPainter(this.bearing, this.bn);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 24;
    final ring = Paint()
      ..color = _green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, r, ring);
    for (var deg = 0; deg < 360; deg += 30) {
      final a = _rad(deg - 90);
      canvas.drawLine(
        center + Offset(math.cos(a) * (r - 10), math.sin(a) * (r - 10)),
        center + Offset(math.cos(a) * r, math.sin(a) * r),
        ring,
      );
    }
    void label(String text, double deg, Color color, double fontSize) {
      final a = _rad(deg - 90);
      final pos = center + Offset(math.cos(a) * (r + 14), math.sin(a) * (r + 14));
      final tp = TextPainter(
        text: TextSpan(
            text: text,
            style: TextStyle(
                color: color, fontSize: fontSize, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    label(bn ? 'উ' : 'N', 0, Colors.red, 18);
    label(bn ? 'পূ' : 'E', 90, _green, 15);
    label(bn ? 'দ' : 'S', 180, _green, 15);
    label(bn ? 'প' : 'W', 270, _green, 15);
    final a = _rad(bearing - 90);
    final tip = center + Offset(math.cos(a) * (r - 16), math.sin(a) * (r - 16));
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = _gold
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(tip, 12, Paint()..color = _gold);
    label('🕋', bearing, _gold, 20);
    canvas.drawCircle(center, 6, Paint()..color = _green);
  }

  @override
  bool shouldRepaint(_QiblaPainter old) => old.bearing != bearing;
}

class SettingsPage extends StatelessWidget {
  final AppState state;
  const SettingsPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.my_location, color: _green),
                title: Text(s.t('GPS লোকেশন', 'GPS location')),
                subtitle: Text(s.gpsLat == null
                    ? s.t('এখনো নেওয়া হয়নি', 'Not saved yet')
                    : '${s.locationLabel}\n${s.t('ফোনেই সেভ থাকে, কোথাও পাঠানো হয় না', 'Stored on this phone only')}'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.gps_fixed),
                        label: Text(s.t('GPS দিয়ে আবার নাও', 'Refresh GPS')),
                        onPressed: () async {
                          final err = await s.fetchGps();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(err ??
                                      s.t('GPS লোকেশন সেভ হয়েছে ✅',
                                          'GPS location saved ✅'))),
                            );
                          }
                        },
                      ),
                    ),
                    if (s.useGps) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => s.update(() => s.useGps = false),
                        child: Text(s.t('জেলা ব্যবহার', 'Use district')),
                      ),
                    ],
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.location_city),
                title: Text(s.t('জেলা (GPS না থাকলে)', 'District (fallback)')),
                trailing: DropdownButton<int>(
                  value: s.districtIdx,
                  items: [
                    for (var i = 0; i < districts.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(s.bn ? districts[i].bn : districts[i].en),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      s.update(() {
                        s.districtIdx = v;
                        s.useGps = false;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.family_restroom),
                title: Text(s.t('প্রোফাইল (পরিবার)', 'Profile (family)')),
                subtitle: Text(s.t('প্রতিজনের আলাদা হিসাব',
                    'Separate tracker per person')),
                trailing: DropdownButton<String>(
                  value: s.profile,
                  items: [
                    for (final name in s.profiles)
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  onChanged: (v) {
                    if (v != null) s.switchProfile(v);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: Text(s.t('নতুন প্রোফাইল যোগ', 'Add profile')),
                  onPressed: () => _addProfile(context, s),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.calculate),
                title: Text(s.t('হিসাবের পদ্ধতি', 'Calculation method')),
                trailing: DropdownButton<String>(
                  value: s.method,
                  items: [
                    DropdownMenuItem(
                        value: 'karachi',
                        child: Text(s.t('করাচি (18°/18°)', 'Karachi'))),
                    DropdownMenuItem(
                        value: 'mwl',
                        child: Text(s.t('মুসলিম ওয়ার্ল্ড লিগ', 'MWL'))),
                  ],
                  onChanged: (v) {
                    if (v != null) s.update(() => s.method = v);
                  },
                ),
              ),
              ListTile(
                leading: const Icon(Icons.wb_sunny),
                title: Text(s.t('আসরের মাজহাব', 'Asr madhab')),
                trailing: DropdownButton<int>(
                  value: s.asrFactor,
                  items: [
                    DropdownMenuItem(
                        value: 2, child: Text(s.t('হানাফি', 'Hanafi'))),
                    DropdownMenuItem(
                        value: 1, child: Text(s.t('শাফেয়ি', 'Shafi'))),
                  ],
                  onChanged: (v) {
                    if (v != null) s.update(() => s.asrFactor = v);
                  },
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active),
                title: Text(s.t('নামাজের নোটিফিকেশন', 'Prayer notifications')),
                value: s.notify,
                onChanged: (v) {
                  s.update(() => s.notify = v);
                  scheduleNotifications(s);
                },
              ),
              ListTile(
                leading: const Icon(Icons.alarm),
                title: Text(s.t('আগাম reminder', 'Advance reminder')),
                trailing: DropdownButton<int>(
                  value: s.notifyAdvance,
                  items: [
                    DropdownMenuItem(
                        value: 0, child: Text(s.t('সময়ে', 'At time'))),
                    DropdownMenuItem(
                        value: 10,
                        child: Text(s.t('১০ মিনিট আগে', '10 min before'))),
                  ],
                  onChanged: (v) {
                    if (v != null) s.update(() => s.notifyAdvance = v);
                  },
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.menu_book),
                title: Text(s.t('জুমায় সূরা কাহফ reminder',
                    "Friday Kahf reminder")),
                value: s.kahfReminder,
                onChanged: (v) => s.update(() => s.kahfReminder = v),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: Text(s.t('ডার্ক মোড', 'Dark mode')),
                value: s.dark,
                onChanged: (v) => s.update(() => s.dark = v),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.language),
                title: const Text('বাংলা / English'),
                value: s.bn,
                onChanged: (v) => s.update(() => s.bn = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              s.t(
                'নামাজ ট্র্যাকার v1.1.0\nMD. MEHEDI HASAN · Mehedi364 · WAFA ZONE\n\nসময় ফোনেই হিসাব করা হয় (হিসাবকৃত), মসজিদের জামাতের সময় ভিন্ন হতে পারে। কোনো তথ্য ফোনের বাইরে যায় না — GPS লোকেশনও শুধু এই ফোনেই সেভ থাকে।',
                'Salah Tracker v1.1.0\nMD. MEHEDI HASAN · Mehedi364 · WAFA ZONE\n\nTimes are calculated on-device; jamaat times may differ. No data leaves this phone — GPS location is stored only on this device.',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget _hijriCard(AppState s, DateTime now, Map<String, DateTime> times) {
  final h = hijriDate(now);
  final isRamadan = h.m == 9;
  final isFriday = now.weekday == DateTime.friday;
  final fastedToday = s.fasting[dateKey(now)] ?? false;
  return Card(
    color: isRamadan || isFriday ? _gold.withValues(alpha: 0.18) : null,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.t(
                '🌙 ${s.num(h.d)} ${hijriMonthsBn[h.m - 1]} ${s.num(h.y)} হিজরি (হিসাবকৃত)',
                '🌙 ${h.d} ${hijriMonthsEn[h.m - 1]} ${h.y} AH (calculated)'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          if (isFriday)
            Text(s.t('আজ জুমার দিন — সূরা কাহফ পড়ো, দরুদ বেশি পড়ো।',
                "Today is Jumu'ah — read Surah Al-Kahf.")),
          if (isRamadan) ...[
            const SizedBox(height: 6),
            Text(s.t(
                'রমজান মোবারক! সেহরির শেষ সময় (ফজর) ${fmtTime(times['fajr']!, true)} · ইফতার (মাগরিব) ${fmtTime(times['maghrib']!, true)}',
                'Ramadan Mubarak! Sehri ends (Fajr) ${fmtTime(times['fajr']!, false)} · Iftar (Maghrib) ${fmtTime(times['maghrib']!, false)}')),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.t('আজ রোজা রেখেছি', 'I fasted today')),
              value: fastedToday,
              onChanged: (v) =>
                  s.update(() => s.fasting[dateKey(now)] = v),
            ),
          ],
        ],
      ),
    ),
  );
}

const azkar = <(String, String, String, String)>[
  // (arabic/transliteration, bangla meaning, source, time)
  ('আয়াতুল কুরসি (সূরা বাকারা ২৫৫)', 'যে সকালে পড়বে, সন্ধ্যা পর্যন্ত আল্লাহর হেফাজতে থাকবে।', 'হাকিম', 'সকাল-সন্ধ্যা'),
  ('সুবহানাল্লাহি ওয়া বিহামদিহি (১০০ বার)', 'দিনে ১০০ বার পড়লে গুনাহ মাফ হয়, সমুদ্রের ফেনার মতো হলেও।', 'বুখারী, মুসলিম', 'সকাল-সন্ধ্যা'),
  ('বিসমিল্লাহিল্লাজি লা ইয়াদুররু মা\'আসমিহি শাইউন ফিল আরদি ওয়ালা ফিস সামায়ি ওয়া হুয়াস সামিউল আলিম (৩ বার)', 'যে সকাল-সন্ধ্যায় ৩ বার পড়বে, কোনো কিছু তার ক্ষতি করতে পারবে না।', 'আবু দাউদ, তিরমিজি', 'সকাল-সন্ধ্যা'),
  ('রাদিতু বিল্লাহি রাব্বা, ওয়া বিল ইসলামি দীনা, ওয়া বি মুহাম্মাদিন সাল্লাল্লাহু আলাইহি ওয়াসাল্লামা নাবিয়্যা (৩ বার)', 'আল্লাহকে রব, ইসলামকে দীন ও মুহাম্মাদ (সা.)-কে নবী হিসেবে পেয়ে সন্তুষ্ট।', 'আবু দাউদ', 'সকাল-সন্ধ্যা'),
  ('আল্লাহুম্মা ইন্নি আসআলুকা ইলমান নাফিআ, ওয়া রিযকান তাইয়িবা, ওয়া আমালান মুতাকাব্বালা', 'হে আল্লাহ, উপকারী জ্ঞান, পবিত্র রিজিক ও কবুলযোগ্য আমল চাই।', 'ইবনে মাজাহ', 'সকাল'),
  ('হাসবুনাল্লাহু ওয়া নি\'মাল ওয়াকিল', 'আল্লাহই আমাদের জন্য যথেষ্ট, তিনি উত্তম কর্মবিধায়ক।', 'সূরা আলে ইমরান ১৭৩', 'যেকোনো সময়'),
  ('লা ইলাহা ইল্লা আন্তা সুবহানাকা ইন্নি কুনতু মিনাজ জালিমিন', 'ইউনুস (আ.)-এর দোয়া — বিপদে পড়লে পড়া হয়।', 'সূরা আম্বিয়া ৮৭', 'বিপদে'),
  ('আল্লাহুম্মা আন্তা রাব্বি, লা ইলাহা ইল্লা আন্তা, খালাকতানি ওয়া আনা আবদুকা... (সাইয়্যিদুল ইস্তিগফার)', 'ক্ষমা প্রার্থনার শ্রেষ্ঠ দোয়া।', 'বুখারী', 'সকাল-সন্ধ্যা'),
  ('আসতাগফিরুল্লাহ (১০০ বার)', 'রাসূলুল্লাহ (সা.) দিনে ১০০ বার ইস্তিগফার করতেন।', 'মুসলিম', 'যেকোনো সময়'),
  ('আল্লাহুম্মা সাল্লি আলা মুহাম্মাদ ওয়া আলা আলি মুহাম্মাদ', 'নবী (সা.)-এর উপর দরুদ — জুমার দিনে বেশি পড়া উত্তম।', 'আবু দাউদ', 'জুমা'),
];

const names99 = <(String, String)>[
  ('আর-রাহমান', 'পরম দয়ালু'), ('আর-রাহীম', 'অতি দয়ালু'),
  ('আল-মালিক', 'সর্বভৌম অধিপতি'), ('আল-কুদ্দুস', 'অতি পবিত্র'),
  ('আস-সালাম', 'শান্তি দানকারী'), ('আল-মুমিন', 'নিরাপত্তা দানকারী'),
  ('আল-মুহাইমিন', 'রক্ষণাবেক্ষণকারী'), ('আল-আজিজ', 'পরাক্রমশালী'),
  ('আল-জাব্বার', 'প্রবল প্রতাপশালী'), ('আল-মুতাকাব্বির', 'সর্বশ্রেষ্ঠ'),
  ('আল-খালিক', 'সৃষ্টিকর্তা'), ('আল-বারি', 'সৃষ্টিকারী'),
  ('আল-মুসাওয়ির', 'আকৃতি দানকারী'), ('আল-গাফফার', 'অতি ক্ষমাশীল'),
  ('আল-কাহহার', 'সর্বজয়ী'), ('আল-ওয়াহহাব', 'মহা দাতা'),
  ('আর-রাজ্জাক', 'রিজিক দাতা'), ('আল-ফাত্তাহ', 'বিজয় দানকারী'),
  ('আল-আলিম', 'সর্বজ্ঞ'), ('আল-কাবিদ', 'সংকোচনকারী'),
  ('আল-বাসিত', 'প্রসারণকারী'), ('আল-খাফিদ', 'অবনতকারী'),
  ('আর-রাফি', 'উন্নীতকারী'), ('আল-মুইজ্জ', 'সম্মান দানকারী'),
  ('আল-মুজিল্ল', 'অপমানকারী'), ('আস-সামি', 'সর্বশ্রোতা'),
  ('আল-বাসির', 'সর্বদ্রষ্টা'), ('আল-হাকাম', 'বিচারক'),
  ('আল-আদল', 'ন্যায়পরায়ণ'), ('আল-লাতিফ', 'সূক্ষ্মদর্শী'),
  ('আল-খাবির', 'সর্বজ্ঞাতা'), ('আল-হালিম', 'সহনশীল'),
  ('আল-আজিম', 'মহান'), ('আল-গাফুর', 'ক্ষমাশীল'),
  ('আশ-শাকুর', 'কৃতজ্ঞতার প্রতিদানদাতা'), ('আল-আলি', 'সর্বোচ্চ'),
  ('আল-কাবির', 'সর্ববৃহৎ'), ('আল-হাফিজ', 'সংরক্ষণকারী'),
  ('আল-মুকিত', 'খাদ্য সরবরাহকারী'), ('আল-হাসিব', 'হিসাব গ্রহণকারী'),
  ('আল-জালিল', 'মহিমান্বিত'), ('আল-কারিম', 'মহা উদার'),
  ('আর-রাকিব', 'পর্যবেক্ষণকারী'), ('আল-মুজিব', 'দোয়া কবুলকারী'),
  ('আল-ওয়াসি', 'সর্বব্যাপী'), ('আল-হাকিম', 'প্রজ্ঞাময়'),
  ('আল-ওয়াদুদ', 'প্রেমময়'), ('আল-মাজিদ', 'মহা সম্মানিত'),
  ('আল-বাইস', 'পুনরুত্থানকারী'), ('আশ-শাহিদ', 'সাক্ষী'),
  ('আল-হাক্ক', 'পরম সত্য'), ('আল-ওয়াকিল', 'কর্মবিধায়ক'),
  ('আল-কাওয়ি', 'শক্তিশালী'), ('আল-মাতিন', 'সুদৃঢ়'),
  ('আল-ওয়ালি', 'অভিভাবক'), ('আল-হামিদ', 'প্রশংসিত'),
  ('আল-মুহসি', 'হিসাবকারী'), ('আল-মুবদি', 'প্রথম সৃষ্টিকারী'),
  ('আল-মুঈদ', 'পুনঃসৃষ্টিকারী'), ('আল-মুহয়ি', 'জীবন দানকারী'),
  ('আল-মুমিত', 'মৃত্যু দানকারী'), ('আল-হাইয়্যু', 'চিরঞ্জীব'),
  ('আল-কাইয়্যুম', 'স্বয়ং প্রতিষ্ঠিত'), ('আল-ওয়াজিদ', 'প্রাপ্তিকারী'),
  ('আল-মাজিদ', 'মহিমাময়'), ('আল-ওয়াহিদ', 'একক'), ('আল-আহাদ', 'অদ্বিতীয়'),
  ('আস-সামাদ', 'অমুখাপেক্ষী'), ('আল-কাদির', 'সর্বশক্তিমান'),
  ('আল-মুকতাদির', 'ক্ষমতাবান'), ('আল-মুকাদ্দিম', 'অগ্রবর্তীকারী'),
  ('আল-মুআখখির', 'পশ্চাৎকারী'), ('আল-আউয়াল', 'প্রথম'),
  ('আল-আখির', 'শেষ'), ('আজ-জাহির', 'প্রকাশ্য'),
  ('আল-বাতিন', 'গোপন'), ('আল-ওয়ালি', 'শাসনকর্তা'),
  ('আল-মুতাআলি', 'সর্বোচ্চ মর্যাদাবান'), ('আল-বার্র', 'কল্যাণকারী'),
  ('আত-তাওয়াব', 'তওবা কবুলকারী'), ('আল-মুনতাকিম', 'প্রতিশোধ গ্রহণকারী'),
  ('আল-আফুও', 'মার্জনাকারী'), ('আর-রাউফ', 'অতি স্নেহশীল'),
  ('মালিকুল মুলক', 'রাজ্যের অধিপতি'), ('জুল জালালি ওয়াল ইকরাম', 'মহিমা ও সম্মানের অধিকারী'),
  ('আল-মুকসিত', 'ন্যায়বিচারক'), ('আল-জামি', 'একত্রকারী'),
  ('আল-গানি', 'অভাবমুক্ত'), ('আল-মুগনি', 'অভাব দূরকারী'),
  ('আল-মানি', 'প্রতিরোধকারী'), ('আদ-দার্র', 'ক্ষতি সাধনকারী'),
  ('আন-নাফি', 'উপকারকারী'), ('আন-নূর', 'জ্যোতি'),
  ('আল-হাদি', 'পথ প্রদর্শক'), ('আল-বাদি', 'অভিনব সৃষ্টিকারী'),
  ('আল-বাকি', 'চিরস্থায়ী'), ('আল-ওয়ারিস', 'উত্তরাধিকারী'),
  ('আর-রাশিদ', 'সঠিক পথের দিশারী'), ('আস-সাবুর', 'অতি ধৈর্যশীল'),
];

class MorePage extends StatelessWidget {
  final AppState state;
  const MorePage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.wb_twilight, color: _green),
            title: Text(s.t('সকাল-সন্ধ্যার আজকার', 'Morning & evening azkar')),
            subtitle: Text(s.t('${s.num(azkar.length)}টি দোয়া, অর্থসহ',
                '${azkar.length} duas with meaning')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AzkarPage(state: s)),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.star, color: _gold),
            title: Text(s.t('আসমাউল হুসনা — আল্লাহর ৯৯ নাম',
                '99 Names of Allah')),
            subtitle: Text(s.t('বাংলা অর্থসহ', 'With Bangla meaning')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NamesPage(state: s)),
            ),
          ),
        ),
        _dailyHadithCard(s),
        Card(
          child: ListTile(
            leading: const Icon(Icons.assessment, color: _green),
            title: Text(s.t('রিপোর্ট কার্ড', 'Report Card')),
            subtitle: Text(s.t('সাপ্তাহিক ও মাসিক রিপোর্ট, গ্রেডসহ',
                'Weekly & monthly report with grade')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ReportCardPage(state: s))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.notes, color: _green),
            title: Text(s.t('আমার নোট', 'My notes')),
            subtitle: Text(s.t('সব নোট একসাথে, খুঁজে দেখা যায়',
                'All notes, searchable')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => NotesPage(state: s))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.book, color: _green),
            title: Text(s.t('কুরআন শরীফ — পড়া ও অডিও', 'Quran — read & listen')),
            subtitle: Text(s.t('আরবি + বাংলা + English, অডিওসহ, অফলাইন পড়া',
                'Arabic + Bangla + English, audio, offline reading')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => QuranPage(state: s))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.volunteer_activism, color: _gold),
            title: Text(s.t('নামাজের পরের মোনাজাত', 'Dua after prayer')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MunajatPage(state: s))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.mosque, color: _green),
            title: Text(s.t('কাছের মসজিদ খোঁজো', 'Find nearby mosque')),
            subtitle: Text(s.t('Maps-এ খুলবে, GPS অবস্থান থেকে',
                'Opens in Maps from your GPS location')),
            onTap: () => launchUrl(
              Uri.parse(
                  'https://www.google.com/maps/search/mosque/@${s.lat},${s.lng},15z'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.table_chart, color: _green),
            title: Text(s.t('এই মাসের সময়সূচি শেয়ার', 'Share month timetable')),
            subtitle: Text(s.t('পুরো মাসের ওয়াক্তের তালিকা (text)',
                'Whole month prayer times as text')),
            onTap: () => SharePlus.instance
                .share(ShareParams(text: monthTableText(s))),
          ),
        ),
        _badgesCard(s),
        _eidCard(s),
        Card(
          child: ListTile(
            leading: const Icon(Icons.share, color: _green),
            title: Text(s.t('অগ্রগতি শেয়ার করো', 'Share progress')),
            subtitle: Text(s.t(
                '🔥 ${s.num(s.streak)} দিনের streak · কাজা বাকি ${s.num(s.qazaCount)}',
                '🔥 ${s.streak} day streak · qaza ${s.qazaCount}')),
            onTap: () => SharePlus.instance.share(ShareParams(
              text: s.t(
                  'আলহামদুলিল্লাহ! নামাজ ট্র্যাকারে আমার streak ${s.num(s.streak)} দিন। তুমিও নামাজের হিসাব রাখো — নামাজ ট্র্যাকার (WAFA ZONE)',
                  'Alhamdulillah! My Salah Tracker streak is ${s.streak} days. (WAFA ZONE)'),
            )),
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.backup, color: _green),
                title: Text(s.t('Backup / Restore', 'Backup / Restore')),
                subtitle: Text(s.t('JSON ফাইলে হিসাব সেভ ও ফেরত আনা',
                    'Export/import tracker data as JSON')),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.upload_file),
                        label: Text(s.t('Export', 'Export')),
                        onPressed: () => _export(context, s),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.download),
                        label: Text(s.t('Import', 'Import')),
                        onPressed: () => _import(context, s),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, AppState s) async {
    try {
      final data = jsonEncode({
        'app': 'salah_tracker',
        'version': 1,
        'marks': s.marks,
        'fasting': s.fasting,
        'tasbih': s.tasbih,
        'qazaAdjust': s.qazaAdjust,
        'qazaNotes': s.qazaNotes,
        'dailyNotes': s.dailyNotes,
        'prayerNotes': s.prayerNotes,
      });
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/salah-tracker-backup.json');
      await file.writeAsString(data);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(s.t('Export হয়নি', 'Export failed'))));
      }
    }
  }

  void _import(BuildContext context, AppState s) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('Backup JSON বসাও', 'Paste backup JSON')),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(hintText: '{"app":"salah_tracker",...}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('বাতিল', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              try {
                final data =
                    jsonDecode(controller.text) as Map<String, dynamic>;
                if (data['app'] != 'salah_tracker') throw 'bad';
                s.update(() {
                  s.marks = (data['marks'] as Map<String, dynamic>).map(
                      (k, v) => MapEntry(k,
                          (v as Map<String, dynamic>)
                              .map((a, b) => MapEntry(a, '$b'))));
                  s.fasting = ((data['fasting'] ?? {}) as Map<String, dynamic>)
                      .map((k, v) => MapEntry(k, v == true));
                  s.tasbih = ((data['tasbih'] ?? {}) as Map<String, dynamic>)
                      .map((k, v) => MapEntry(k, (v as num).toInt()));
                  s.qazaAdjust = (data['qazaAdjust'] ?? 0) as int;
                  s.dailyNotes =
                      ((data['dailyNotes'] ?? {}) as Map<String, dynamic>)
                          .map((k, v) => MapEntry(k, '$v'));
                  s.prayerNotes =
                      ((data['prayerNotes'] ?? {}) as Map<String, dynamic>)
                          .map((k, v) => MapEntry(
                              k,
                              (v as Map<String, dynamic>)
                                  .map((a, b) => MapEntry(a, '$b'))));
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content:
                        Text(s.t('Backup ফেরত এসেছে ✅', 'Restored ✅'))));
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(s.t('JSON ঠিক নেই', 'Invalid JSON'))));
              }
            },
            child: Text(s.t('ফেরত আনো', 'Restore')),
          ),
        ],
      ),
    );
  }
}

class AzkarPage extends StatelessWidget {
  final AppState state;
  const AzkarPage({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('সকাল-সন্ধ্যার আজকার', 'Azkar')),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: azkar.length,
        itemBuilder: (context, i) {
          final (dua, meaning, source, whenLabel) = azkar[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(label: Text(whenLabel)),
                      const SizedBox(width: 8),
                      Chip(label: Text(source)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(dua,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(meaning),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class NamesPage extends StatelessWidget {
  final AppState state;
  const NamesPage({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('আসমাউল হুসনা', '99 Names of Allah')),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: names99.length,
        itemBuilder: (context, i) {
          final (name, meaning) = names99[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _green,
                child: Text(s.num(i + 1),
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ),
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(meaning),
            ),
          );
        },
      ),
    );
  }
}

const dailyHadith = <(String, String)>[
  ('সকল কাজ নিয়তের উপর নির্ভরশীল।', 'বুখারী, মুসলিম'),
  ('তোমাদের মধ্যে সর্বোত্তম সে, যে কুরআন শেখে ও শেখায়।', 'বুখারী'),
  ('পবিত্রতা ঈমানের অর্ধেক।', 'মুসলিম'),
  ('যে আল্লাহ ও শেষ দিনে বিশ্বাস করে, সে যেন ভালো কথা বলে অথবা চুপ থাকে।', 'বুখারী, মুসলিম'),
  ('সহজ করো, কঠিন করো না; সুসংবাদ দাও, ঘৃণা ছড়িয়ো না।', 'বুখারী, মুসলিম'),
  ('নামাজ জান্নাতের চাবি।', 'তিরমিজি'),
  ('দোয়াই ইবাদত।', 'তিরমিজি'),
  ('তোমাদের কেউ পূর্ণ মুমিন হবে না, যতক্ষণ না সে তার ভাইয়ের জন্য তা-ই পছন্দ করে যা নিজের জন্য পছন্দ করে।', 'বুখারী, মুসলিম'),
  ('আল্লাহর কাছে সবচেয়ে প্রিয় আমল হলো যা নিয়মিত করা হয়, কম হলেও।', 'বুখারী, মুসলিম'),
  ('যে ব্যক্তি ফজরের নামাজ পড়ল, সে আল্লাহর জিম্মায় রইল।', 'মুসলিম'),
  ('জামাতে নামাজ একা নামাজের চেয়ে ২৭ গুণ বেশি মর্যাদাপূর্ণ।', 'বুখারী, মুসলিম'),
  ('ধৈর্য হলো আলো।', 'মুসলিম'),
];

Widget _dailyHadithCard(AppState s) {
  final dayOfYear = DateTime.now()
      .difference(DateTime(DateTime.now().year))
      .inDays;
  final (text, source) = dailyHadith[dayOfYear % dailyHadith.length];
  return Card(
    color: _gold.withValues(alpha: 0.15),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.t('আজকের হাদিস', 'Hadith of the day'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('“$text”', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          Text('— $source', style: const TextStyle(fontSize: 13)),
        ],
      ),
    ),
  );
}

Widget _badgesCard(AppState s) {
  final streak = s.streak;
  Widget badge(int days, String label) {
    final earned = streak >= days;
    return Expanded(
      child: Column(
        children: [
          Icon(Icons.emoji_events,
              size: 44, color: earned ? _gold : Colors.grey.shade400),
          Text(s.t('${s.num(days)} দিন', '$days days'),
              style: TextStyle(
                  fontWeight: earned ? FontWeight.bold : FontWeight.normal)),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.t('ব্যাজ (streak)', 'Badges (streak)'),
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            badge(7, s.t('সপ্তাহ', 'Week')),
            badge(30, s.t('মাস', 'Month')),
            badge(100, s.t('শত দিন', '100 days')),
          ]),
        ],
      ),
    ),
  );
}

int daysUntilHijri(int month, int day) {
  var d = DateTime.now();
  for (var i = 0; i < 400; i++) {
    final h = hijriDate(d);
    if (h.m == month && h.d == day) return i;
    d = d.add(const Duration(days: 1));
  }
  return -1;
}

Widget _eidCard(AppState s) {
  final fitr = daysUntilHijri(10, 1);
  final adha = daysUntilHijri(12, 10);
  return Card(
    child: ListTile(
      leading: const Icon(Icons.celebration, color: _gold),
      title: Text(s.t('ঈদ countdown (হিসাবকৃত)', 'Eid countdown (calculated)')),
      subtitle: Text(s.t(
          'ঈদুল ফিতর আরো ${s.num(fitr)} দিন · ঈদুল আজহা আরো ${s.num(adha)} দিন\nচাঁদ দেখার উপর নির্ভর করে দিন বদলাতে পারে',
          'Eid al-Fitr in $fitr days · Eid al-Adha in $adha days\nMoon sighting may shift by a day')),
    ),
  );
}

String monthTableText(AppState s) {
  final now = DateTime.now();
  final days = DateTime(now.year, now.month + 1, 0).day;
  final buf = StringBuffer()
    ..writeln(s.t(
        'নামাজের সময়সূচি — ${s.locationLabel} (${s.num(now.month)}/${s.num(now.year)})',
        'Prayer timetable — ${s.district.en} (${now.month}/${now.year})'))
    ..writeln(s.t('তারিখ | ফজর | সূর্যোদয় | যোহর | আসর | মাগরিব | এশা',
        'Date | Fajr | Sunrise | Dhuhr | Asr | Maghrib | Isha'));
  for (var d = 1; d <= days; d++) {
    final t = s.timesFor(DateTime(now.year, now.month, d));
    buf.writeln(
        '${s.num(d)} | ${fmtTime(t['fajr']!, s.bn)} | ${fmtTime(t['sunrise']!, s.bn)} | ${fmtTime(t['dhuhr']!, s.bn)} | ${fmtTime(t['asr']!, s.bn)} | ${fmtTime(t['maghrib']!, s.bn)} | ${fmtTime(t['isha']!, s.bn)}');
  }
  buf.writeln(s.t('হিসাবকৃত সময় — জামাতের সময় ভিন্ন হতে পারে। নামাজ ট্র্যাকার · WAFA ZONE',
      'Calculated times; jamaat may differ. Salah Tracker · WAFA ZONE'));
  return buf.toString();
}

void _addProfile(BuildContext context, AppState s) {
  final controller = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(s.t('নতুন প্রোফাইল', 'New profile')),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(
            hintText: s.t('নাম লিখো', 'Enter name')),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('বাতিল', 'Cancel'))),
        FilledButton(
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty && !s.profiles.contains(name)) {
              s.update(() => s.profiles.add(name));
              s.switchProfile(name);
            }
            Navigator.pop(ctx);
          },
          child: Text(s.t('যোগ করো', 'Add')),
        ),
      ],
    ),
  );
}

const surahsBn = [
  'আল-ফাতিহা', 'আল-বাকারা', 'আলে-ইমরান', 'আন-নিসা', 'আল-মায়িদা',
  'আল-আনআম', 'আল-আরাফ', 'আল-আনফাল', 'আত-তাওবা', 'ইউনুস', 'হুদ',
  'ইউসুফ', 'আর-রাদ', 'ইবরাহিম', 'আল-হিজর', 'আন-নাহল', 'আল-ইসরা',
  'আল-কাহফ', 'মারইয়াম', 'ত্বা-হা', 'আল-আম্বিয়া', 'আল-হাজ্জ', 'আল-মুমিনুন',
  'আন-নূর', 'আল-ফুরকান', 'আশ-শুআরা', 'আন-নামল', 'আল-কাসাস',
  'আল-আনকাবুত', 'আর-রূম', 'লুকমান', 'আস-সাজদা', 'আল-আহযাব', 'সাবা',
  'ফাতির', 'ইয়াসিন', 'আস-সাফফাত', 'সোয়াদ', 'আয-যুমার', 'গাফির',
  'ফুসসিলাত', 'আশ-শূরা', 'আয-যুখরুফ', 'আদ-দুখান', 'আল-জাসিয়া',
  'আল-আহকাফ', 'মুহাম্মাদ', 'আল-ফাতহ', 'আল-হুজুরাত', 'কাফ', 'আয-যারিয়াত',
  'আত-তূর', 'আন-নাজম', 'আল-কামার', 'আর-রাহমান', 'আল-ওয়াকিয়া',
  'আল-হাদিদ', 'আল-মুজাদালা', 'আল-হাশর', 'আল-মুমতাহিনা', 'আস-সাফফ',
  'আল-জুমুআ', 'আল-মুনাফিকুন', 'আত-তাগাবুন', 'আত-তালাক', 'আত-তাহরিম',
  'আল-মুলক', 'আল-কলম', 'আল-হাক্কা', 'আল-মাআরিজ', 'নূহ', 'আল-জিন',
  'আল-মুজ্জাম্মিল', 'আল-মুদ্দাসসির', 'আল-কিয়ামা', 'আল-ইনসান',
  'আল-মুরসালাত', 'আন-নাবা', 'আন-নাযিয়াত', 'আবাসা', 'আত-তাকভির',
  'আল-ইনফিতার', 'আল-মুতাফফিফিন', 'আল-ইনশিকাক', 'আল-বুরূজ', 'আত-তারিক',
  'আল-আলা', 'আল-গাশিয়া', 'আল-ফাজর', 'আল-বালাদ', 'আশ-শামস', 'আল-লাইল',
  'আদ-দুহা', 'আশ-শারহ', 'আত-তিন', 'আল-আলাক', 'আল-কদর', 'আল-বাইয়্যিনা',
  'আয-যালযালা', 'আল-আদিয়াত', 'আল-কারিয়া', 'আত-তাকাসুর', 'আল-আসর',
  'আল-হুমাযা', 'আল-ফিল', 'কুরাইশ', 'আল-মাউন', 'আল-কাউসার', 'আল-কাফিরুন',
  'আন-নাসর', 'আল-মাসাদ', 'আল-ইখলাস', 'আল-ফালাক', 'আন-নাস',
];


class QuranData {
  static List<dynamic>? _cache;
  static Future<List<dynamic>> load() async {
    if (_cache != null) return _cache!;
    final bytes = await rootBundle.load('assets/quran.json.gz');
    final raw = GZipCodec().decode(bytes.buffer.asUint8List());
    _cache = jsonDecode(utf8.decode(raw)) as List<dynamic>;
    return _cache!;
  }

  static int globalAyah(List<dynamic> data, int surah, int ayah) {
    var n = ayah;
    for (var i = 0; i < surah - 1; i++) {
      n += (data[i]['ayahs'] as List).length;
    }
    return n;
  }
}

class QuranPage extends StatefulWidget {
  final AppState state;
  const QuranPage({super.key, required this.state});
  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('কুরআন শরীফ', 'The Quran')),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: QuranData.load(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!;
          final filtered = <int>[
            for (var i = 0; i < 114; i++)
              if (query.isEmpty ||
                  surahsBn[i].contains(query) ||
                  (data[i]['en'] as String)
                      .toLowerCase()
                      .contains(query.toLowerCase()) ||
                  '${i + 1}' == query)
                i
          ];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: s.t('সূরা খোঁজো', 'Search surah'),
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => query = v),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      icon: const Icon(Icons.bookmark),
                      label: Text(s.t(
                          'শেষ পড়া: সূরা ${surahsBn[s.lastSurah - 1]}, আয়াত ${s.num(s.lastAyah)}',
                          'Continue: ${data[s.lastSurah - 1]['en']}, ayah ${s.lastAyah}')),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SurahPage(
                              state: s, data: data, surah: s.lastSurah),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final i = filtered[idx];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _green,
                          child: Text(s.num(i + 1),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13)),
                        ),
                        title: Text(
                            'সূরা ${surahsBn[i]} · ${data[i]['name']}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${data[i]['en']} · ${s.num((data[i]['ayahs'] as List).length)} ${s.t('আয়াত', 'ayahs')}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SurahPage(
                                state: s, data: data, surah: i + 1),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SurahPage extends StatefulWidget {
  final AppState state;
  final List<dynamic> data;
  final int surah;
  const SurahPage(
      {super.key, required this.state, required this.data, required this.surah});
  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  final player = AudioPlayer();
  int? playingAyah;
  bool surahPlaying = false;
  final scroll = ScrollController();

  @override
  void dispose() {
    player.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _playAyah(int ayah) async {
    final s = widget.state;
    try {
      if (playingAyah == ayah && player.playing) {
        await player.pause();
        setState(() {});
        return;
      }
      final global = QuranData.globalAyah(widget.data, widget.surah, ayah);
      await player.setUrl(
          'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$global.mp3');
      setState(() {
        playingAyah = ayah;
        surahPlaying = false;
      });
      s.update(() {
        s.lastSurah = widget.surah;
        s.lastAyah = ayah;
      });
      await player.play();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(s.t('অডিও চালু হয়নি — ইন্টারনেট লাগবে',
                'Audio failed — internet needed'))));
      }
    }
  }

  Future<File> _surahFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/surah-${widget.surah}.mp3');
  }

  Future<void> _playSurah() async {
    final s = widget.state;
    try {
      if (surahPlaying && player.playing) {
        await player.pause();
        setState(() {});
        return;
      }
      final file = await _surahFile();
      if (await file.exists()) {
        await player.setFilePath(file.path);
      } else {
        await player.setUrl(
            'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/${widget.surah}.mp3');
      }
      setState(() {
        surahPlaying = true;
        playingAyah = null;
      });
      await player.play();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(s.t('অডিও চালু হয়নি — ইন্টারনেট লাগবে',
                'Audio failed — internet needed'))));
      }
    }
  }

  Future<void> _downloadSurah() async {
    final s = widget.state;
    try {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(s.t('ডাউনলোড হচ্ছে...', 'Downloading...'))));
      final client = HttpClient();
      final req = await client.getUrl(Uri.parse(
          'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/${widget.surah}.mp3'));
      final resp = await req.close();
      final file = await _surahFile();
      await resp.pipe(file.openWrite());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(s.t('অফলাইনের জন্য সেভ হয়েছে ✅',
                'Saved for offline ✅'))));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(s.t('ডাউনলোড হয়নি', 'Download failed'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final surah = widget.data[widget.surah - 1];
    final ayahs = surah['ayahs'] as List;
    return Scaffold(
      appBar: AppBar(
        title: Text('সূরা ${surahsBn[widget.surah - 1]}'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(surahPlaying && player.playing
                ? Icons.pause_circle
                : Icons.play_circle),
            tooltip: s.t('পুরো সূরা শোনো', 'Play surah'),
            onPressed: _playSurah,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: s.t('অফলাইন ডাউনলোড', 'Download offline'),
            onPressed: _downloadSurah,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilterChip(
                  label: const Text('আরবি'),
                  selected: s.showAr,
                  onSelected: (v) => s.update(() => s.showAr = v),
                ),
                FilterChip(
                  label: const Text('বাংলা'),
                  selected: s.showBn,
                  onSelected: (v) => s.update(() => s.showBn = v),
                ),
                FilterChip(
                  label: const Text('English'),
                  selected: s.showEn,
                  onSelected: (v) => s.update(() => s.showEn = v),
                ),
                IconButton(
                  icon: const Icon(Icons.text_decrease),
                  onPressed: () => s.update(
                      () => s.quranFont = (s.quranFont - 2).clamp(14, 40)),
                ),
                IconButton(
                  icon: const Icon(Icons.text_increase),
                  onPressed: () => s.update(
                      () => s.quranFont = (s.quranFont + 2).clamp(14, 40)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              s.t('অডিও: Mishary Alafasy (ইন্টারনেট লাগবে, ডাউনলোড করলে অফলাইন) · অনুবাদ: bn.bengali / Sahih International (AlQuran Cloud)',
                  'Audio: Mishary Alafasy (internet unless downloaded)'),
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.all(16),
              itemCount: ayahs.length,
              itemBuilder: (context, i) {
                final ayah = ayahs[i] as List;
                final key = '${widget.surah}:${i + 1}';
                final bookmarked = s.ayahBookmarks.contains(key);
                return Card(
                  color: playingAyah == i + 1
                      ? _gold.withValues(alpha: 0.2)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: _green,
                              child: Text(s.num(i + 1),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Icon(
                                  playingAyah == i + 1 && player.playing
                                      ? Icons.pause
                                      : Icons.play_arrow),
                              onPressed: () => _playAyah(i + 1),
                            ),
                            IconButton(
                              icon: Icon(bookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border),
                              color: bookmarked ? _gold : null,
                              onPressed: () => s.update(() {
                                if (bookmarked) {
                                  s.ayahBookmarks.remove(key);
                                } else {
                                  s.ayahBookmarks.add(key);
                                }
                              }),
                            ),
                          ],
                        ),
                        if (s.showAr)
                          Text(
                            ayah[0] as String,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                fontSize: s.quranFont, height: 1.9),
                          ),
                        if (s.showBn) ...[
                          const SizedBox(height: 8),
                          Text(ayah[1] as String,
                              style: TextStyle(
                                  fontSize: s.quranFont * 0.72, height: 1.6)),
                        ],
                        if (s.showEn) ...[
                          const SizedBox(height: 8),
                          Text(ayah[2] as String,
                              style: TextStyle(
                                  fontSize: s.quranFont * 0.68,
                                  height: 1.5,
                                  fontStyle: FontStyle.italic)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

const munajat = <(String, String)>[
  ('আল্লাহুম্মা আন্তাস সালাম, ওয়া মিনকাস সালাম, তাবারাকতা ইয়া যাল জালালি ওয়াল ইকরাম',
      'হে আল্লাহ, তুমিই শান্তি, তোমার থেকেই শান্তি। (মুসলিম)'),
  ('আসতাগফিরুল্লাহ (৩ বার)', 'আল্লাহর কাছে ক্ষমা চাই। (মুসলিম)'),
  ('আল্লাহুম্মা লা মানিআ লিমা আতাইতা, ওয়ালা মুতিয়া লিমা মানাতা, ওয়ালা ইয়ানফাউ যাল জাদ্দি মিনকাল জাদ্দ',
      'তুমি যা দাও কেউ রোধ করতে পারে না, যা রোধ করো কেউ দিতে পারে না। (বুখারী, মুসলিম)'),
  ('লা ইলাহা ইল্লাল্লাহু ওয়াহদাহু লা শারিকা লাহু, লাহুল মুলকু ওয়ালাহুল হামদু ওয়া হুয়া আলা কুল্লি শাইয়িন কাদির',
      'আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক। (বুখারী, মুসলিম)'),
  ('সুবহানাল্লাহ ৩৩, আলহামদুলিল্লাহ ৩৩, আল্লাহু আকবার ৩৩',
      'প্রতি নামাজের পর পড়লে গুনাহ মাফ হয়। (মুসলিম)'),
  ('আল্লাহুম্মা ইন্নি আসআলুকা ইলমান নাফিআ, ওয়া রিযকান তাইয়িবা, ওয়া আমালান মুতাকাব্বালা',
      'ফজরের পরের দোয়া — উপকারী জ্ঞান, পবিত্র রিজিক, কবুলযোগ্য আমল। (ইবনে মাজাহ)'),
  ('রাব্বানা আতিনা ফিদ দুনিয়া হাসানা, ওয়া ফিল আখিরাতি হাসানা, ওয়া কিনা আযাবান নার',
      'দুনিয়া ও আখিরাতের কল্যাণ চাওয়া। (সূরা বাকারা ২০১)'),
];

class MunajatPage extends StatelessWidget {
  final AppState state;
  const MunajatPage({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('নামাজের পরের মোনাজাত', 'Dua after prayer')),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: munajat.length,
        itemBuilder: (context, i) {
          final (dua, meaning) = munajat[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dua,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(meaning),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

const qazaReasons = ['ঘুম', 'কাজ/ডিউটি', 'সফর', 'অসুস্থ', 'ভুলে গেছি', 'অন্যান্য'];

void _qazaNoteDialog(BuildContext context, AppState s, String w) {
  var reason = qazaReasons.first;
  final controller = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(s.t(
            '${waqtBn[w]} কাজা — কারণ?', '${waqtEn[w]} qaza — why?')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final r in qazaReasons)
                  ChoiceChip(
                    label: Text(r),
                    selected: reason == r,
                    onSelected: (_) => setLocal(() => reason = r),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                  hintText: s.t('নোট (ইচ্ছা হলে)', 'Note (optional)')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('বাদ দাও', 'Skip')),
          ),
          FilledButton(
            onPressed: () {
              s.update(() {
                final key = dateKey(DateTime.now());
                s.qazaNotes.putIfAbsent(key, () => {});
                s.qazaNotes[key]![w] = {
                  'reason': reason,
                  'note': controller.text.trim(),
                };
              });
              Navigator.pop(ctx);
            },
            child: Text(s.t('সেভ', 'Save')),
          ),
        ],
      ),
    ),
  );
}

void _prayerNoteDialog(BuildContext context, AppState s, String w) {
  final key = dateKey(DateTime.now());
  final controller =
      TextEditingController(text: s.prayerNotes[key]?[w] ?? '');
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(s.t('${waqtBn[w]} — নোট', '${waqtEn[w]} — note')),
      content: TextField(
        controller: controller,
        maxLines: 3,
        decoration:
            InputDecoration(hintText: s.t('নোট লিখো', 'Write a note')),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('বাতিল', 'Cancel'))),
        FilledButton(
          onPressed: () {
            s.update(() {
              s.prayerNotes.putIfAbsent(key, () => {});
              if (controller.text.trim().isEmpty) {
                s.prayerNotes[key]!.remove(w);
              } else {
                s.prayerNotes[key]![w] = controller.text.trim();
              }
            });
            Navigator.pop(ctx);
          },
          child: Text(s.t('সেভ', 'Save')),
        ),
      ],
    ),
  );
}

void _dailyNoteDialog(BuildContext context, AppState s, DateTime day) {
  final key = dateKey(day);
  final controller = TextEditingController(text: s.dailyNotes[key] ?? '');
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(s.t('আজকের নোট', "Today's note")),
      content: TextField(
        controller: controller,
        maxLines: 5,
        decoration: InputDecoration(
            hintText: s.t('আজকের দিন নিয়ে লিখো', 'Write about today')),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('বাতিল', 'Cancel'))),
        FilledButton(
          onPressed: () {
            s.update(() {
              if (controller.text.trim().isEmpty) {
                s.dailyNotes.remove(key);
              } else {
                s.dailyNotes[key] = controller.text.trim();
              }
            });
            Navigator.pop(ctx);
          },
          child: Text(s.t('সেভ', 'Save')),
        ),
      ],
    ),
  );
}

void _dayDetail(BuildContext context, AppState s, DateTime day) {
  final key = dateKey(day);
  final marks = s.marks[key] ?? {};
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(s.t('${s.num(day.day)}/${s.num(day.month)}/${s.num(day.year)}',
          '${day.day}/${day.month}/${day.year}')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final w in waqts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  '${s.bn ? waqtBn[w] : waqtEn[w]}: ${switch (marks[w]) {
                    'jamaat' => s.t('জামাতে', 'Jamaat'),
                    'alone' => s.t('একা', 'Alone'),
                    'qaza' => s.t('কাজা', 'Qaza'),
                    _ => '—',
                  }}'
                  '${s.qazaNotes[key]?[w] != null ? ' (${s.qazaNotes[key]![w]!['reason']}${(s.qazaNotes[key]![w]!['note'] ?? '').isNotEmpty ? ' — ${s.qazaNotes[key]![w]!['note']}' : ''})' : ''}'
                  '${s.prayerNotes[key]?[w] != null ? '\n   📝 ${s.prayerNotes[key]![w]}' : ''}',
                ),
              ),
            if ((s.dailyNotes[key] ?? '').isNotEmpty) ...[
              const Divider(),
              Text('📝 ${s.dailyNotes[key]}'),
            ],
            if (s.fasting[key] == true)
              Text(s.t('রোজা রেখেছি', 'Fasted')),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('বন্ধ', 'Close'))),
      ],
    ),
  );
}

class NotesPage extends StatefulWidget {
  final AppState state;
  const NotesPage({super.key, required this.state});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final entries = <(String, String, String)>[]; // date, label, text
    s.dailyNotes.forEach((k, v) =>
        entries.add((k, s.t('দিনের নোট', 'Daily note'), v)));
    s.prayerNotes.forEach((k, v) => v.forEach((w, note) => entries.add(
        (k, s.bn ? waqtBn[w]! : waqtEn[w]!, note))));
    s.qazaNotes.forEach((k, v) => v.forEach((w, info) => entries.add((k,
        '${s.bn ? waqtBn[w] : waqtEn[w]} ${s.t('কাজা', 'qaza')}',
        '${info['reason']}${(info['note'] ?? '').isNotEmpty ? ' — ${info['note']}' : ''}'))));
    entries.sort((a, b) => b.$1.compareTo(a.$1));
    final filtered = entries
        .where((e) =>
            query.isEmpty ||
            e.$3.toLowerCase().contains(query.toLowerCase()) ||
            e.$2.contains(query))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('আমার নোট', 'My notes')),
        backgroundColor: _green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: s.t('নোট খোঁজো', 'Search notes'),
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(s.t('কোনো নোট নেই', 'No notes yet')))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final (date, label, text) = filtered[i];
                      return Card(
                        child: ListTile(
                          title: Text(text),
                          subtitle: Text('$date · $label'),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ReportCardPage extends StatelessWidget {
  final AppState state;
  const ReportCardPage({super.key, required this.state});

  Map<String, dynamic> _report(AppState s, int days) {
    final now = DateTime.now();
    var total = 0, done = 0, jamaat = 0, qaza = 0;
    final perWaqt = {for (final w in waqts) w: 0};
    final reasons = <String, int>{};
    for (var i = 0; i < days; i++) {
      final day = now.subtract(Duration(days: i));
      final key = dateKey(day);
      final marks = s.marks[key] ?? {};
      for (final w in waqts) {
        total++;
        final v = marks[w];
        if (v == 'jamaat' || v == 'alone') {
          done++;
          perWaqt[w] = perWaqt[w]! + 1;
          if (v == 'jamaat') jamaat++;
        } else if (v == 'qaza') {
          qaza++;
          final r = s.qazaNotes[key]?[w]?['reason'];
          if (r != null) reasons[r] = (reasons[r] ?? 0) + 1;
        }
      }
    }
    final pct = total == 0 ? 0 : (done * 100 / total).round();
    final grade = pct >= 90
        ? 'A+'
        : pct >= 75
            ? 'A'
            : pct >= 60
                ? 'B'
                : pct >= 40
                    ? 'C'
                    : 'D';
    var best = waqts.first, weakest = waqts.first;
    for (final w in waqts) {
      if (perWaqt[w]! > perWaqt[best]!) best = w;
      if (perWaqt[w]! < perWaqt[weakest]!) weakest = w;
    }
    final topReasons = reasons.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {
      'pct': pct, 'grade': grade, 'done': done, 'total': total,
      'jamaatPct': done == 0 ? 0 : (jamaat * 100 / done).round(),
      'qaza': qaza, 'perWaqt': perWaqt, 'best': best, 'weakest': weakest,
      'reasons': topReasons.take(3).toList(),
    };
  }

  Widget _card(BuildContext context, AppState s, String title, int days) {
    final r = _report(s, days);
    final perWaqt = r['perWaqt'] as Map<String, int>;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                CircleAvatar(
                  radius: 30,
                  backgroundColor: _green,
                  child: Text(r['grade'] as String,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.t(
                'সম্পূর্ণ ${s.num(r['pct'])}% (${s.num(r['done'])}/${s.num(r['total'])}) · জামাতে ${s.num(r['jamaatPct'])}% · কাজা ${s.num(r['qaza'])}',
                'Completion ${r['pct']}% (${r['done']}/${r['total']}) · Jamaat ${r['jamaatPct']}% · Qaza ${r['qaza']}')),
            const SizedBox(height: 10),
            for (final w in waqts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                        width: 90,
                        child: Text(s.bn ? waqtBn[w]! : waqtEn[w]!)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: days == 0 ? 0 : perWaqt[w]! / days,
                        color: _green,
                        backgroundColor: Colors.grey.shade300,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(s.num('${perWaqt[w]}/$days')),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(s.t(
                'সেরা ওয়াক্ত: ${waqtBn[r['best']]} · দুর্বল ওয়াক্ত: ${waqtBn[r['weakest']]}',
                'Best: ${waqtEn[r['best']]} · Weakest: ${waqtEn[r['weakest']]}')),
            if ((r['reasons'] as List).isNotEmpty)
              Text(s.t(
                  'কাজা হওয়ার প্রধান কারণ: ${(r['reasons'] as List).map((e) => '${e.key} (${s.num(e.value)})').join(', ')}',
                  'Top qaza reasons: ${(r['reasons'] as List).map((e) => '${e.key} (${e.value})').join(', ')}')),
          ],
        ),
      ),
    );
  }

  String _shareText(AppState s) {
    final w = _report(s, 7);
    final m = _report(s, 30);
    return s.t(
        'নামাজ ট্র্যাকার রিপোর্ট কার্ড (${s.profile})\nসাপ্তাহিক: গ্রেড ${w['grade']}, সম্পূর্ণ ${s.num(w['pct'])}%, জামাতে ${s.num(w['jamaatPct'])}%, কাজা ${s.num(w['qaza'])}\nমাসিক: গ্রেড ${m['grade']}, সম্পূর্ণ ${s.num(m['pct'])}%, জামাতে ${s.num(m['jamaatPct'])}%, কাজা ${s.num(m['qaza'])}\n🔥 Streak ${s.num(s.streak)} দিন\n— WAFA ZONE',
        'Salah Tracker Report Card (${s.profile})\nWeekly: grade ${w['grade']}, ${w['pct']}%, jamaat ${w['jamaatPct']}%, qaza ${w['qaza']}\nMonthly: grade ${m['grade']}, ${m['pct']}%, jamaat ${m['jamaatPct']}%, qaza ${m['qaza']}\nStreak ${s.streak} days\n— WAFA ZONE');
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('রিপোর্ট কার্ড', 'Report Card')),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => SharePlus.instance
                .share(ShareParams(text: _shareText(s))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('👤 ${s.profile} · 🔥 ${s.num(s.streak)} ${s.t('দিনের streak', 'day streak')}',
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 12),
          _card(context, s, s.t('সাপ্তাহিক রিপোর্ট', 'Weekly report'), 7),
          const SizedBox(height: 12),
          _card(context, s, s.t('মাসিক রিপোর্ট', 'Monthly report'), 30),
        ],
      ),
    );
  }
}
