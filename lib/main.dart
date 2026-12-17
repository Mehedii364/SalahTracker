import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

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
    final raw = _p!.getString('marks');
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      marks = decoded.map((k, v) => MapEntry(
          k, (v as Map<String, dynamic>).map((a, b) => MapEntry(a, '$b'))));
    }
    final traw = _p!.getString('tasbih');
    if (traw != null) {
      tasbih = (jsonDecode(traw) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toInt()));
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
        final when = times[w]!;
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
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'NotoSansBengali',
          colorSchemeSeed: _green,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          fontFamily: 'NotoSansBengali',
          brightness: Brightness.dark,
          colorSchemeSeed: _green,
        ),
        home: HomePage(state: state),
      ),
    );
  }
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
      SettingsPage(state: s),
    ];
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(s.t('নামাজ ট্র্যাকার', 'Salah Tracker')),
          backgroundColor: _green,
          foregroundColor: Colors.white,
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
                icon: const Icon(Icons.settings),
                label: s.t('সেটিংস', 'Settings')),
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
              title: Text(s.bn ? waqtBn[w]! : waqtEn[w]!,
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
              title: Text(s.bn ? waqtBn[w]! : waqtEn[w]!,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final (value, bnLabel, enLabel) in [
              ('jamaat', 'জামাতে পড়েছি', 'Prayed in jamaat'),
              ('alone', 'একা পড়েছি', 'Prayed alone'),
              ('qaza', 'কাজা হয়েছে', 'Missed (qaza)'),
              ('clear', 'চিহ্ন মুছো', 'Clear mark'),
            ])
              ListTile(
                leading: const Icon(Icons.check),
                title: Text(s.t(bnLabel, enLabel)),
                onTap: () {
                  s.update(() {
                    final key = dateKey(DateTime.now());
                    s.marks.putIfAbsent(key, () => {});
                    if (value == 'clear') {
                      s.marks[key]!.remove(w);
                    } else {
                      s.marks[key]![w] = value;
                    }
                  });
                  Navigator.pop(ctx);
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
                      _dayCell(s, DateTime(now.year, now.month, d), now),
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

  Widget _dayCell(AppState s, DateTime day, DateTime now) {
    final done = s.doneOn(day);
    final isToday = dateKey(day) == dateKey(now);
    final future = day.isAfter(now);
    return Container(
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
                'নামাজ ট্র্যাকার v1.0.0\nMD. MEHEDI HASAN · Mehedi364 · WAFA ZONE\n\nসময় ফোনেই হিসাব করা হয় (হিসাবকৃত), মসজিদের জামাতের সময় ভিন্ন হতে পারে। কোনো তথ্য ফোনের বাইরে যায় না — GPS লোকেশনও শুধু এই ফোনেই সেভ থাকে।',
                'Salah Tracker v1.0.0\nMD. MEHEDI HASAN · Mehedi364 · WAFA ZONE\n\nTimes are calculated on-device; jamaat times may differ. No data leaves this phone — GPS location is stored only on this device.',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
