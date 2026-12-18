import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

// ছবিসহ নামাজ গাইড — জায়নামাজে দাঁড়ানো থেকে সালাম পর্যন্ত
// MD. MEHEDI HASAN · Mehedi364 · WAFA ZONE
// প্রতিটি ধাপে ভঙ্গির ছবি (vector), আরবি, বাংলা উচ্চারণ,
// বাংলা অর্থ, English meaning ও speaker বাটনে উচ্চারণ শোনা।

const _g = Color(0xFF0B6B4F);
const _gold = Color(0xFFC9A227);

enum Pose {
  stand,
  takbir,
  folded,
  ruku,
  qawmah,
  sujud,
  sitting,
  tashahhud,
  salamRight,
  salamLeft,
  duaHands
}

class Step {
  final Pose pose;
  final String bn, en, howBn, howEn, ar, pron, meanBn, meanEn;
  const Step(this.pose, this.bn, this.en, this.howBn, this.howEn, this.ar,
      this.pron, this.meanBn, this.meanEn);
}

const steps = <Step>[
  Step(
      Pose.stand,
      'জায়নামাজে দাঁড়ানো',
      'Stand on the prayer mat',
      'অজু করে পবিত্র জায়গায় জায়নামাজ বিছিয়ে কিবলার দিকে মুখ করে সোজা দাঁড়াও। দুই পায়ের মাঝে অল্প ফাঁক রাখো, দৃষ্টি সিজদার জায়গায়।',
      'Make wudu, spread the mat on a clean place, stand straight facing the Qibla, feet slightly apart, eyes on the place of sujud.',
      'إِنِّي وَجَّهْتُ وَجْهِيَ لِلَّذِي فَطَرَ السَّمَاوَاتِ وَالْأَرْضَ حَنِيفًا وَمَا أَنَا مِنَ الْمُشْرِكِينَ',
      'ইন্নী ওয়াজজাহতু ওয়াজহিয়া লিল্লাযী ফাতারাস সামাওয়াতি ওয়াল আরদা হানীফাও ওয়া মা আনা মিনাল মুশরিকীন',
      'আমি একনিষ্ঠভাবে আমার মুখ ফিরালাম তাঁর দিকে যিনি আসমান ও জমিন সৃষ্টি করেছেন, আর আমি মুশরিকদের অন্তর্ভুক্ত নই।',
      'I have turned my face sincerely to the One who created the heavens and the earth, and I am not among the polytheists.'),
  Step(
      Pose.stand,
      'নিয়ত',
      'Intention (Niyyah)',
      'মনে মনে নিয়ত করো: কোন ওয়াক্ত, কত রাকাত, ফরজ/সুন্নত/নফল। মুখে বলা জরুরি নয়, মনে থাকলেই হবে।',
      'Intend in your heart: which prayer, how many rakats, fard/sunnah/nafl. Saying it aloud is not required.',
      'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
      'ইন্নামাল আ\'মালু বিন্নিয়্যাত',
      'সব কাজ নিয়তের উপর নির্ভরশীল।',
      'Actions are but by intentions.'),
  Step(
      Pose.takbir,
      'তাকবীরে তাহরীমা',
      'Opening Takbir',
      'দুই হাত কান পর্যন্ত (মেয়েরা কাঁধ পর্যন্ত) তুলে তাকবীর বলো, তারপর হাত বাঁধো — পুরুষ নাভির নিচে, মেয়েরা বুকে।',
      'Raise both hands to the ears (women to the shoulders), say the takbir, then fold the hands — men below the navel, women on the chest.',
      'اللَّهُ أَكْبَرُ',
      'আল্লাহু আকবার',
      'আল্লাহ সর্বশ্রেষ্ঠ।',
      'Allah is the Greatest.'),
  Step(
      Pose.folded,
      'ছানা',
      'Sana (opening praise)',
      'হাত বাঁধা অবস্থায় ছানা পড়ো।',
      'With hands folded, recite the Sana.',
      'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَلَا إِلَهَ غَيْرُكَ',
      'সুবহানাকাল্লাহুম্মা ওয়া বিহামদিকা ওয়া তাবারাকাসমুকা ওয়া তাআলা জাদ্দুকা ওয়া লা ইলাহা গাইরুক',
      'হে আল্লাহ! তুমি পবিত্র, তোমারই প্রশংসা; তোমার নাম বরকতময়, তোমার মর্যাদা সর্বোচ্চ, তুমি ছাড়া কোনো ইলাহ নেই।',
      'Glory be to You, O Allah, and praise; blessed is Your name, exalted is Your majesty, and there is no god besides You.'),
  Step(
      Pose.folded,
      'সূরা ফাতিহা ও অন্য সূরা',
      'Al-Fatiha and another sura',
      'আউযুবিল্লাহ ও বিসমিল্লাহ পড়ে সূরা ফাতিহা পড়ো, শেষে আমীন বলো। তারপর অন্য একটি সূরা বা কমপক্ষে ৩ আয়াত পড়ো।',
      'Say Auzubillah and Bismillah, recite Al-Fatiha, say Ameen, then recite another sura or at least 3 ayahs.',
      'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
      'আলহামদু লিল্লাহি রাব্বিল আলামীন, আররাহমানির রাহীম, মালিকি ইয়াওমিদ্দীন, ইয়্যাকা না\'বুদু ওয়া ইয়্যাকা নাস্তাঈন, ইহদিনাস সিরাতাল মুস্তাকীম, সিরাতাল্লাযীনা আনআমতা আলাইহিম, গাইরিল মাগদূবি আলাইহিম ওয়া লাদদাল্লীন',
      'সকল প্রশংসা আল্লাহর, যিনি বিশ্বজগতের রব, পরম দয়ালু, বিচার দিনের মালিক। আমরা তোমারই ইবাদত করি ও তোমারই সাহায্য চাই। আমাদের সরল পথ দেখাও — তাদের পথ যাদের তুমি নিয়ামত দিয়েছ, যারা গজবপ্রাপ্ত ও পথভ্রষ্ট নয়।',
      'All praise is for Allah, Lord of the worlds, the Most Merciful, Master of the Day of Judgement. You alone we worship and You alone we ask for help. Guide us on the straight path — the path of those You blessed, not of those who earned anger or went astray.'),
  Step(
      Pose.ruku,
      'রুকু',
      'Ruku (bowing)',
      'আল্লাহু আকবার বলে রুকুতে যাও: পিঠ সোজা, হাত হাঁটুতে, দৃষ্টি পায়ের দিকে। ৩ বার তাসবিহ পড়ো।',
      'Say Allahu Akbar and bow: back straight, hands on knees, eyes toward the feet. Recite the tasbih 3 times.',
      'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
      'সুবহানা রাব্বিয়াল আযীম',
      'আমার মহান রব পবিত্র।',
      'Glory be to my Lord, the Most Great.'),
  Step(
      Pose.qawmah,
      'কওমা — রুকু থেকে ওঠা',
      'Qawmah (rising from ruku)',
      'রুকু থেকে উঠতে উঠতে প্রথম অংশ, সোজা দাঁড়িয়ে দ্বিতীয় অংশ বলো।',
      'While rising say the first part; standing straight, say the second.',
      'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ ۝ رَبَّنَا لَكَ الْحَمْدُ',
      'সামিআল্লাহু লিমান হামিদাহ, রাব্বানা লাকাল হামদ',
      'আল্লাহ তাঁর কথা শোনেন যে তাঁর প্রশংসা করে। হে আমাদের রব! তোমারই সব প্রশংসা।',
      'Allah hears the one who praises Him. Our Lord, to You belongs all praise.'),
  Step(
      Pose.sujud,
      'সিজদা',
      'Sujud (prostration)',
      'আল্লাহু আকবার বলে সিজদায় যাও: কপাল, নাক, দুই হাত, দুই হাঁটু ও দুই পায়ের আঙুল মাটিতে। ৩ বার তাসবিহ পড়ো।',
      'Say Allahu Akbar and prostrate: forehead, nose, both hands, knees and toes on the ground. Recite the tasbih 3 times.',
      'سُبْحَانَ رَبِّيَ الْأَعْلَى',
      'সুবহানা রাব্বিয়াল আ\'লা',
      'আমার সর্বোচ্চ রব পবিত্র।',
      'Glory be to my Lord, the Most High.'),
  Step(
      Pose.sitting,
      'জলসা — দুই সিজদার মাঝে বসা',
      'Jalsa (sitting between sujuds)',
      'আল্লাহু আকবার বলে বসো, একটু থামো, তারপর আবার সিজদা করো। এভাবে এক রাকাত শেষ।',
      'Say Allahu Akbar and sit briefly, then prostrate again. That completes one rakat.',
      'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَعَافِنِي وَارْزُقْنِي',
      'আল্লাহুম্মাগফিরলী ওয়ারহামনী ওয়াহদিনী ওয়া আফিনী ওয়ারযুকনী',
      'হে আল্লাহ! আমাকে ক্ষমা করো, দয়া করো, হেদায়াত দাও, সুস্থ রাখো ও রিজিক দাও।',
      'O Allah, forgive me, have mercy on me, guide me, keep me well and provide for me.'),
  Step(
      Pose.folded,
      'দ্বিতীয় রাকাত',
      'Second rakat',
      'আল্লাহু আকবার বলে উঠে দাঁড়াও। বিসমিল্লাহ, ফাতিহা ও অন্য সূরা পড়ে একইভাবে রুকু ও দুই সিজদা করো।',
      'Stand up saying Allahu Akbar. Recite Bismillah, Al-Fatiha and another sura, then ruku and two sujuds as before.',
      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      'বিসমিল্লাহির রাহমানির রাহীম',
      'পরম দয়ালু আল্লাহর নামে শুরু করছি।',
      'In the name of Allah, the Most Gracious, the Most Merciful.'),
  Step(
      Pose.tashahhud,
      'তাশাহহুদ (আত্তাহিয়্যাতু)',
      'Tashahhud',
      'দুই রাকাতের পর বসে তাশাহহুদ পড়ো। শাহাদাতের জায়গায় ডান হাতের তর্জনী দিয়ে ইশারা করো। ৩/৪ রাকাতের নামাজ হলে এরপর উঠে বাকি রাকাত পড়ো।',
      'After two rakats, sit and recite the Tashahhud, pointing the right index finger at the shahada. For 3/4-rakat prayers, stand and complete the rest.',
      'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
      'আত্তাহিয়্যাতু লিল্লাহি ওয়াসসালাওয়াতু ওয়াত্তাইয়্যিবাত, আসসালামু আলাইকা আইয়ুহান নাবিয়্যু ওয়া রাহমাতুল্লাহি ওয়া বারাকাতুহ, আসসালামু আলাইনা ওয়া আলা ইবাদিল্লাহিস সালিহীন, আশহাদু আল্লা ইলাহা ইল্লাল্লাহু ওয়া আশহাদু আন্না মুহাম্মাদান আবদুহু ওয়া রাসূলুহ',
      'সব অভিবাদন, নামাজ ও পবিত্র কথা আল্লাহর জন্য। হে নবী! আপনার উপর সালাম, আল্লাহর রহমত ও বরকত। আমাদের ও আল্লাহর নেক বান্দাদের উপর সালাম। আমি সাক্ষ্য দিচ্ছি আল্লাহ ছাড়া ইলাহ নেই এবং মুহাম্মদ তাঁর বান্দা ও রাসূল।',
      'All greetings, prayers and pure words are for Allah. Peace, mercy and blessings of Allah be upon you, O Prophet. Peace be upon us and upon the righteous servants of Allah. I testify there is no god but Allah and Muhammad is His servant and Messenger.'),
  Step(
      Pose.sitting,
      'দরূদ শরীফ',
      'Durood (salawat)',
      'শেষ বৈঠকে তাশাহহুদের পর দরূদে ইবরাহীম পড়ো।',
      'In the final sitting, after Tashahhud, recite Durood-e-Ibrahim.',
      'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
      'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদিও ওয়া আলা আলি মুহাম্মাদ, কামা সাল্লাইতা আলা ইবরাহীমা ওয়া আলা আলি ইবরাহীম, ইন্নাকা হামীদুম মাজীদ। আল্লাহুম্মা বারিক আলা মুহাম্মাদিও ওয়া আলা আলি মুহাম্মাদ, কামা বারাকতা আলা ইবরাহীমা ওয়া আলা আলি ইবরাহীম, ইন্নাকা হামীদুম মাজীদ',
      'হে আল্লাহ! মুহাম্মদ ও তাঁর পরিবারের উপর রহমত বর্ষণ করো যেমন ইবরাহীম ও তাঁর পরিবারের উপর করেছ; তুমি প্রশংসিত, মহিমান্বিত। হে আল্লাহ! মুহাম্মদ ও তাঁর পরিবারকে বরকত দাও যেমন ইবরাহীম ও তাঁর পরিবারকে দিয়েছ।',
      'O Allah, send blessings upon Muhammad and his family as You blessed Ibrahim and his family; You are Praiseworthy, Glorious. O Allah, bless Muhammad and his family as You blessed Ibrahim and his family.'),
  Step(
      Pose.sitting,
      'দোয়া মাসূরা',
      'Dua Masura',
      'দরূদের পর দোয়া মাসূরা পড়ো।',
      'After Durood, recite Dua Masura.',
      'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ وَارْحَمْنِي إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
      'আল্লাহুম্মা ইন্নী যালামতু নাফসী যুলমান কাছীরা, ওয়া লা ইয়াগফিরুয যুনূবা ইল্লা আনতা, ফাগফিরলী মাগফিরাতাম মিন ইনদিকা ওয়ারহামনী, ইন্নাকা আনতাল গাফূরুর রাহীম',
      'হে আল্লাহ! আমি নিজের উপর অনেক জুলুম করেছি, তুমি ছাড়া গুনাহ ক্ষমা করার কেউ নেই। তোমার পক্ষ থেকে আমাকে ক্ষমা করো ও দয়া করো; তুমি ক্ষমাশীল, দয়ালু।',
      'O Allah, I have wronged myself greatly, and none forgives sins but You, so forgive me with forgiveness from You and have mercy on me; You are the Forgiving, the Merciful.'),
  Step(
      Pose.salamRight,
      'ডান দিকে সালাম',
      'Salam to the right',
      'ডান দিকে মুখ ফিরিয়ে সালাম বলো।',
      'Turn your face to the right and say salam.',
      'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
      'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ',
      'তোমাদের উপর শান্তি ও আল্লাহর রহমত বর্ষিত হোক।',
      'Peace and the mercy of Allah be upon you.'),
  Step(
      Pose.salamLeft,
      'বাম দিকে সালাম',
      'Salam to the left',
      'বাম দিকে মুখ ফিরিয়ে সালাম বলো। নামাজ শেষ।',
      'Turn your face to the left and say salam. The prayer is complete.',
      'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
      'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ',
      'তোমাদের উপর শান্তি ও আল্লাহর রহমত বর্ষিত হোক।',
      'Peace and the mercy of Allah be upon you.'),
  Step(
      Pose.duaHands,
      'নামাজের পর জিকির ও মোনাজাত',
      'Dhikr and dua after prayer',
      'আয়াতুল কুরসী পড়ো, সুবহানাল্লাহ ৩৩, আলহামদুলিল্লাহ ৩৩, আল্লাহু আকবার ৩৪ বার, তারপর দুই হাত তুলে মোনাজাত করো।',
      'Recite Ayatul Kursi, Subhanallah 33, Alhamdulillah 33, Allahu Akbar 34, then raise both hands and make dua.',
      'أَسْتَغْفِرُ اللَّهَ، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
      'আসতাগফিরুল্লাহ, আল্লাহুম্মা আনতাস সালামু ওয়া মিনকাস সালাম, তাবারাকতা ইয়া যাল জালালি ওয়াল ইকরাম',
      'আমি আল্লাহর ক্ষমা চাই। হে আল্লাহ! তুমিই শান্তি, তোমার থেকেই শান্তি; তুমি বরকতময়, হে মহিমা ও সম্মানের অধিকারী।',
      'I seek Allah\'s forgiveness. O Allah, You are Peace and from You comes peace; blessed are You, O Lord of majesty and honour.'),
];

class IllustratedGuidePage extends StatefulWidget {
  final bool bn;
  const IllustratedGuidePage({super.key, required this.bn});
  @override
  State<IllustratedGuidePage> createState() => _IllustratedGuidePageState();
}

class _IllustratedGuidePageState extends State<IllustratedGuidePage> {
  final _tts = FlutterTts();
  int _i = 0;
  bool _playing = false;
  String t(String a, String b) => widget.bn ? a : b;

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak(String text, String lang) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.42);
      setState(() => _playing = true);
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _playing = false);
      });
      await _tts.speak(text);
    } catch (_) {
      if (mounted) {
        setState(() => _playing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(t(
                'এই ফোনে উচ্চারণ শোনা যাচ্ছে না, উচ্চারণ লেখা দেখে পড়ো।',
                'Voice is not available on this phone; read the pronunciation.'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = steps[_i];
    return Scaffold(
      appBar: AppBar(
        title: Text(t('ছবিসহ নামাজ গাইড', 'Illustrated Salah Guide')),
        backgroundColor: _g,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
              value: (_i + 1) / steps.length,
              color: _gold,
              backgroundColor: _g.withValues(alpha: .15),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 8),
          Text(
              t('ধাপ ${_i + 1} / ${steps.length}',
                  'Step ${_i + 1} of ${steps.length}'),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFE8F4EC), Color(0xFFF7EFD2)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CustomPaint(painter: _PosePainter(s.pose)),
                  ),
                  const SizedBox(height: 16),
                  Text(t(s.bn, s.en),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(t(s.howBn, s.howEn),
                      style: const TextStyle(height: 1.55, fontSize: 16)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: _g.withValues(alpha: .07),
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text(t('আরবি', 'Arabic'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                          IconButton.filled(
                            icon: Icon(
                                _playing ? Icons.stop : Icons.volume_up),
                            tooltip: t('উচ্চারণ শুনুন', 'Listen'),
                            onPressed: () => _playing
                                ? _tts.stop().then((_) {
                                    if (mounted) {
                                      setState(() => _playing = false);
                                    }
                                  })
                                : _speak(s.ar, 'ar-SA'),
                          ),
                        ]),
                        Text(s.ar,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style:
                                const TextStyle(fontSize: 24, height: 2)),
                        const Divider(height: 24),
                        Text(t('বাংলা উচ্চারণ', 'Pronunciation'),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(s.pron, style: const TextStyle(height: 1.55)),
                        const SizedBox(height: 10),
                        Text(t('বাংলা অর্থ', 'Bangla meaning'),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(s.meanBn, style: const TextStyle(height: 1.55)),
                        const SizedBox(height: 10),
                        const Text('English meaning',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(s.meanEn, style: const TextStyle(height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: Text(t('আগের ধাপ', 'Previous')),
                onPressed: _i == 0
                    ? null
                    : () => setState(() {
                          _i--;
                          _tts.stop();
                          _playing = false;
                        }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: Text(_i == steps.length - 1
                    ? t('শেষ', 'Done')
                    : t('পরের ধাপ', 'Next')),
                onPressed: _i == steps.length - 1
                    ? () => Navigator.pop(context)
                    : () => setState(() {
                          _i++;
                          _tts.stop();
                          _playing = false;
                        }),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var j = 0; j < steps.length; j++)
                ChoiceChip(
                  label: Text('${j + 1}. ${t(steps[j].bn, steps[j].en)}'),
                  selected: j == _i,
                  onSelected: (_) => setState(() => _i = j),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Respectful vector silhouette of each prayer posture on a prayer mat.
/// No facial features; simple jointed figure so the posture is clear.
class _PosePainter extends CustomPainter {
  final Pose pose;
  const _PosePainter(this.pose);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset p(double x, double y) => Offset(w * x, h * y);
    // Prayer mat (perspective)
    final mat = Path()
      ..moveTo(w * .30, h * .18)
      ..lineTo(w * .70, h * .18)
      ..lineTo(w * .88, h * .96)
      ..lineTo(w * .12, h * .96)
      ..close();
    canvas.drawPath(mat, Paint()..color = const Color(0xFF0B6B4F));
    final inner = Path()
      ..moveTo(w * .35, h * .24)
      ..lineTo(w * .65, h * .24)
      ..lineTo(w * .80, h * .90)
      ..lineTo(w * .20, h * .90)
      ..close();
    canvas.drawPath(
        inner,
        Paint()
          ..color = _gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    // Mihrab arch at top of mat
    canvas.drawArc(
        Rect.fromCenter(
            center: p(.5, .30), width: w * .22, height: h * .22),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = _gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);

    final body = Paint()
      ..color = const Color(0xFFF3E9D2)
      ..strokeWidth = w * .045
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final limb = Paint()
      ..color = const Color(0xFF14532D)
      ..strokeWidth = w * .038
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    void line(Offset a, Offset b, [Paint? paint]) =>
        canvas.drawLine(a, b, paint ?? limb);
    void head(Offset c, [double r = .045]) {
      canvas.drawCircle(c, w * r, Paint()..color = const Color(0xFFE8C39E));
      canvas.drawArc(
          Rect.fromCircle(center: c, radius: w * r),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * .02);
    }

    switch (pose) {
      case Pose.stand:
      case Pose.qawmah:
        head(p(.5, .30));
        line(p(.5, .35), p(.5, .62), body);
        line(p(.5, .42), p(.40, .60));
        line(p(.5, .42), p(.60, .60));
        line(p(.5, .62), p(.44, .90));
        line(p(.5, .62), p(.56, .90));
        break;
      case Pose.takbir:
        head(p(.5, .30));
        line(p(.5, .35), p(.5, .62), body);
        line(p(.5, .42), p(.36, .30));
        line(p(.36, .30), p(.34, .20));
        line(p(.5, .42), p(.64, .30));
        line(p(.64, .30), p(.66, .20));
        line(p(.5, .62), p(.44, .90));
        line(p(.5, .62), p(.56, .90));
        break;
      case Pose.folded:
        head(p(.5, .30));
        line(p(.5, .35), p(.5, .62), body);
        line(p(.5, .42), p(.42, .54));
        line(p(.42, .54), p(.52, .58));
        line(p(.5, .42), p(.58, .54));
        line(p(.58, .54), p(.48, .58));
        line(p(.5, .62), p(.44, .90));
        line(p(.5, .62), p(.56, .90));
        break;
      case Pose.ruku:
        head(p(.34, .42));
        line(p(.38, .45), p(.62, .52), body);
        line(p(.42, .47), p(.40, .68));
        line(p(.46, .48), p(.48, .68));
        line(p(.62, .52), p(.60, .90));
        line(p(.62, .52), p(.68, .90));
        break;
      case Pose.sujud:
        head(p(.36, .78), .042);
        line(p(.40, .76), p(.64, .70), body);
        line(p(.44, .75), p(.36, .88));
        line(p(.50, .74), p(.46, .88));
        line(p(.64, .70), p(.72, .86));
        line(p(.72, .86), p(.84, .88));
        line(p(.64, .70), p(.66, .88));
        break;
      case Pose.sitting:
      case Pose.tashahhud:
        head(p(.5, .34));
        line(p(.5, .39), p(.5, .66), body);
        if (pose == Pose.tashahhud) {
          line(p(.5, .46), p(.60, .60));
          line(p(.60, .60), p(.64, .52));
          line(p(.5, .46), p(.42, .62));
        } else {
          line(p(.5, .46), p(.42, .64));
          line(p(.5, .46), p(.58, .64));
        }
        line(p(.5, .66), p(.36, .80));
        line(p(.36, .80), p(.58, .86));
        line(p(.5, .66), p(.64, .80));
        line(p(.64, .80), p(.44, .88));
        break;
      case Pose.salamRight:
      case Pose.salamLeft:
        final dx = pose == Pose.salamRight ? .045 : -.045;
        head(p(.5 + dx, .32));
        line(p(.5, .37), p(.5, .66), body);
        line(p(.5, .46), p(.42, .64));
        line(p(.5, .46), p(.58, .64));
        line(p(.5, .66), p(.36, .80));
        line(p(.36, .80), p(.58, .86));
        line(p(.5, .66), p(.64, .80));
        line(p(.64, .80), p(.44, .88));
        // direction arrow
        final ax = pose == Pose.salamRight ? .78 : .22;
        final dir = pose == Pose.salamRight ? 1 : -1;
        line(p(ax - .06 * dir, .30), p(ax + .06 * dir, .30),
            Paint()
              ..color = _gold
              ..strokeWidth = 5
              ..strokeCap = StrokeCap.round);
        line(p(ax + .02 * dir, .25), p(ax + .07 * dir, .30),
            Paint()
              ..color = _gold
              ..strokeWidth = 5
              ..strokeCap = StrokeCap.round);
        line(p(ax + .02 * dir, .35), p(ax + .07 * dir, .30),
            Paint()
              ..color = _gold
              ..strokeWidth = 5
              ..strokeCap = StrokeCap.round);
        break;
      case Pose.duaHands:
        head(p(.5, .34));
        line(p(.5, .39), p(.5, .66), body);
        line(p(.5, .46), p(.40, .58));
        line(p(.40, .58), p(.40, .48));
        line(p(.5, .46), p(.60, .58));
        line(p(.60, .58), p(.60, .48));
        canvas.drawCircle(p(.40, .46), w * .025,
            Paint()..color = const Color(0xFFE8C39E));
        canvas.drawCircle(p(.60, .46), w * .025,
            Paint()..color = const Color(0xFFE8C39E));
        line(p(.5, .66), p(.36, .80));
        line(p(.36, .80), p(.58, .86));
        line(p(.5, .66), p(.64, .80));
        line(p(.64, .80), p(.44, .88));
        break;
    }
  }

  @override
  bool shouldRepaint(_PosePainter old) => old.pose != pose;
}
