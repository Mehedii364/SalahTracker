import 'package:flutter_test/flutter_test.dart';
import 'package:salah_tracker/main.dart';
import 'package:salah_tracker/sura_data.dart';
import 'package:salah_tracker/illustrated.dart';

void main() {
  test('64 districts, Gaibandha default first', () {
    expect(districts.length, 64);
    expect(districts.first.en, 'Gaibandha');
  });

  test('prayer times are ordered for Gaibandha', () {
    final t = prayerTimes(
        DateTime(2026, 12, 17), 25.3288, 89.5281, 'karachi', 2);
    expect(t['fajr']!.isBefore(t['sunrise']!), isTrue);
    expect(t['sunrise']!.isBefore(t['dhuhr']!), isTrue);
    expect(t['dhuhr']!.isBefore(t['asr']!), isTrue);
    expect(t['asr']!.isBefore(t['maghrib']!), isTrue);
    expect(t['maghrib']!.isBefore(t['isha']!), isTrue);
    // Dhaka-area sanity: Fajr in December is roughly 5:00-5:40.
    expect(t['fajr']!.hour, inInclusiveRange(4, 6));
    expect(t['maghrib']!.hour, inInclusiveRange(17, 18));
  });

  test('Hanafi Asr is later than Shafi Asr', () {
    final hanafi = prayerTimes(
        DateTime(2026, 12, 17), 23.8103, 90.4125, 'karachi', 2);
    final shafi = prayerTimes(
        DateTime(2026, 12, 17), 23.8103, 90.4125, 'karachi', 1);
    expect(hanafi['asr']!.isAfter(shafi['asr']!), isTrue);
  });

  test('hijri date is sane and 99 names complete', () {
    final h = hijriDate(DateTime(2026, 12, 17));
    expect(h.y, 1448);
    expect(h.m, inInclusiveRange(1, 12));
    expect(names99.length, 99);
    expect(azkar.length, greaterThan(5));
  });

  test('qibla bearing from Dhaka points west-northwest', () {
    final b = qiblaBearing(23.8103, 90.4125);
    expect(b, inInclusiveRange(275, 285));
  });

  test('namaz suras complete from verified quran asset', () {
    expect(namazSuras.length, 21);
    expect(namazSuras.first.n, 1);
    expect(namazSuras.first.ayahs.length, 7);
    expect(namazSuras.last.n, 114);
    expect(specialAyahs.length, 5);
    expect(specialAyahs.first.first, '2:255');
  });

  test('illustrated guide covers standing to salam', () {
    expect(steps.length, 16);
    expect(steps.first.pose, Pose.stand);
    expect(steps.any((e) => e.pose == Pose.sujud), isTrue);
    expect(steps.any((e) => e.pose == Pose.salamRight), isTrue);
    expect(steps.any((e) => e.pose == Pose.salamLeft), isTrue);
    expect(poseAssets.length, Pose.values.length);
    for (final v in poseAssets.values) {
      expect(v.startsWith('assets/poses/'), isTrue);
    }
    for (final e in steps) {
      expect(e.ar.isNotEmpty, isTrue);
      expect(e.pron.isNotEmpty, isTrue);
      expect(e.meanBn.isNotEmpty, isTrue);
      expect(e.meanEn.isNotEmpty, isTrue);
    }
  });
}
