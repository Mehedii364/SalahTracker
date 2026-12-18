import 'package:flutter/material.dart';
import 'sura_data.dart';
import 'illustrated.dart';

// নামাজ শেখা (Learn Salah) — v1.1.0
// MD. MEHEDI HASAN · Mehedi364 · WAFA ZONE
// পদ্ধতি সাধারণ হানাফি ফিকহ অনুযায়ী সহজ ভাষায়; মতভেদের জায়গায়
// নিজের মসজিদের ইমাম/আলেমের পরামর্শ নেওয়ার কথা বলা আছে।

const _g = Color(0xFF0B6B4F);
const _gold = Color(0xFFC9A227);

class _Sec {
  final String h, b;
  final String? ar, tr;
  const _Sec(this.h, this.b, [this.ar, this.tr]);
}

class _Topic {
  final String bn, en, sub;
  final IconData icon;
  final List<_Sec> secs;
  const _Topic(this.bn, this.en, this.sub, this.icon, this.secs);
}

const _topics = <_Topic>[
  _Topic('অজু', 'Wudu', 'ফরজ, সুন্নত, ধাপে ধাপে পদ্ধতি, ভাঙার কারণ', Icons.water_drop, [
    _Sec('অজুর ফরজ ৪টি',
        '১. সমস্ত মুখ ধোয়া\n২. দুই হাত কনুইসহ ধোয়া\n৩. মাথার চার ভাগের এক ভাগ মাসেহ করা\n৪. দুই পা টাখনুসহ ধোয়া'),
    _Sec('শুরুতে', 'বিসমিল্লাহ বলে দুই হাত কবজি পর্যন্ত ৩ বার ধুয়ে নাও। মিসওয়াক/ব্রাশ থাকলে দাঁত পরিষ্কার করো।',
        'بِسْمِ اللَّهِ', 'বিসমিল্লাহ'),
    _Sec('ধাপে ধাপে পদ্ধতি',
        '১. কুলি ৩ বার, নাকে পানি ৩ বার\n২. মুখ ৩ বার (কপালের চুলের গোড়া থেকে থুতনি, এক কান থেকে আরেক কান)\n৩. ডান হাত কনুইসহ ৩ বার, তারপর বাম হাত ৩ বার; আঙুল খিলাল করো\n৪. ভেজা হাতে পুরো মাথা একবার মাসেহ, কান মাসেহ, ঘাড় মাসেহ\n৫. ডান পা টাখনুসহ ৩ বার, তারপর বাম পা ৩ বার; পায়ের আঙুল খিলাল করো\nপ্রতিটি অঙ্গ ভালো করে ঘষে ধোও, যেন শুকনো জায়গা না থাকে।'),
    _Sec('অজু শেষের দোয়া', 'অজু শেষে কালেমা শাহাদাত ও এই দোয়া পড়ো।',
        'اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ',
        'আল্লাহুম্মাজআলনী মিনাত তাওয়্যাবীনা ওয়াজআলনী মিনাল মুতাতাহহিরীন'),
    _Sec('অজু ভাঙার কারণ',
        'পেশাব-পায়খানা, বায়ু নির্গত, গভীর ঘুম, অজ্ঞান হওয়া, শরীর থেকে রক্ত/পুঁজ গড়িয়ে পড়া, মুখ ভরে বমি, নামাজে শব্দ করে হাসা (প্রাপ্তবয়স্কের)। সন্দেহ হলে নিশ্চিত না হয়ে অজু ভাঙা ধরে নিও না।'),
    _Sec('মোজার উপর মাসেহ',
        'অজু অবস্থায় পরা চামড়ার মোজায় মুকিমের জন্য ১ দিন ১ রাত, মুসাফিরের জন্য ৩ দিন ৩ রাত মাসেহ করা যায়।'),
  ]),
  _Topic('গোসল', 'Ghusl', 'ফরজ গোসলের পদ্ধতি', Icons.shower, [
    _Sec('গোসলের ফরজ ৩টি', '১. কুলি করা\n২. নাকে পানি পৌঁছানো\n৩. সমস্ত শরীর ধোয়া'),
    _Sec('পদ্ধতি',
        '১. নিয়ত করে বিসমিল্লাহ বলো, দুই হাত ধোও\n২. লজ্জাস্থান ও শরীরের নাপাকি ধুয়ে ফেলো\n৩. নামাজের অজুর মতো অজু করো (পা পরে ধুলেও চলবে)\n৪. মাথায় ৩ বার পানি ঢালো, চুলের গোড়ায় পৌঁছাও\n৫. প্রথমে ডান দিকে, তারপর বাম দিকে, তারপর সমস্ত শরীরে পানি ঢেলে ঘষে ধোও\nশরীরের কোনো অংশ শুকনো রাখা যাবে না।'),
    _Sec('কখন ফরজ হয়',
        'স্বপ্নদোষ/বীর্যপাত, সহবাস, হায়েজ ও নিফাস শেষ হলে। জুমার দিন গোসল সুন্নত।'),
  ]),
  _Topic('তায়াম্মুম', 'Tayammum', 'পানি না থাকলে/ব্যবহারে ক্ষতি হলে', Icons.landscape, [
    _Sec('কখন করবে',
        'পানি পাওয়া না গেলে, পানি ব্যবহারে রোগ বাড়ার ভয় থাকলে, বা পানি অনেক দূরে থাকলে পবিত্র মাটি/ধুলা দিয়ে তায়াম্মুম করা যায়।'),
    _Sec('পদ্ধতি',
        '১. নিয়ত করে বিসমিল্লাহ বলো\n২. দুই হাত পবিত্র মাটিতে মেরে ঝেড়ে মুখ মাসেহ করো\n৩. আবার হাত মেরে ডান হাত কনুইসহ, তারপর বাম হাত কনুইসহ মাসেহ করো'),
    _Sec('ভাঙার কারণ', 'অজু ভাঙার সব কারণে তায়াম্মুমও ভাঙে; পানি পাওয়া গেলে/সুস্থ হলে তায়াম্মুম শেষ।'),
  ]),
  _Topic('নামাজের পদ্ধতি', 'How to pray', 'তাকবীর থেকে সালাম — ধাপে ধাপে', Icons.mosque, [
    _Sec('নিয়ত ও তাকবীরে তাহরীমা',
        'কিবলামুখী দাঁড়িয়ে মনে মনে নিয়ত করো (কোন ওয়াক্ত, কত রাকাত, ফরজ/সুন্নত)। দুই হাত কান পর্যন্ত (মেয়েরা কাঁধ পর্যন্ত) তুলে বলো:',
        'اللَّهُ أَكْبَرُ', 'আল্লাহু আকবার'),
    _Sec('কিয়াম ও ছানা', 'হাত বেঁধে (পুরুষ নাভির নিচে, মেয়েরা বুকে) ছানা পড়ো:',
        'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَلَا إِلَهَ غَيْرُكَ',
        'সুবহানাকাল্লাহুম্মা ওয়া বিহামদিকা ওয়া তাবারাকাসমুকা ওয়া তাআলা জাদ্দুকা ওয়া লা ইলাহা গাইরুক'),
    _Sec('সূরা ফাতিহা ও অন্য সূরা',
        'আউযুবিল্লাহ ও বিসমিল্লাহ পড়ে সূরা ফাতিহা পড়ো, শেষে আমীন বলো। তারপর অন্য একটি সূরা বা কমপক্ষে ৩ আয়াত পড়ো। (সূরা পেজে ফাতিহাসহ নামাজের সূরা অর্থসহ আছে।)'),
    _Sec('রুকু', 'আল্লাহু আকবার বলে রুকুতে যাও, পিঠ সোজা রেখে ৩ বার বলো:',
        'سُبْحَانَ رَبِّيَ الْعَظِيمِ', 'সুবহানা রাব্বিয়াল আযীম'),
    _Sec('কওমা', 'রুকু থেকে উঠে বলো, তারপর সোজা দাঁড়িয়ে বলো:',
        'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ ۝ رَبَّنَا لَكَ الْحَمْدُ',
        'সামিআল্লাহু লিমান হামিদাহ, রাব্বানা লাকাল হামদ'),
    _Sec('সিজদা', 'আল্লাহু আকবার বলে সিজদায় যাও (কপাল, নাক, দুই হাত, দুই হাঁটু, দুই পায়ের আঙুল মাটিতে), ৩ বার বলো:',
        'سُبْحَانَ رَبِّيَ الْأَعْلَى', 'সুবহানা রাব্বিয়াল আ\'লা'),
    _Sec('জলসা ও দ্বিতীয় সিজদা',
        'আল্লাহু আকবার বলে বসো, একটু থেমে আবার সিজদা করো। এভাবে এক রাকাত শেষ। পরের রাকাতে ফাতিহা ও সূরা পড়ে একইভাবে রুকু-সিজদা করো।'),
    _Sec('তাশাহহুদ (আত্তাহিয়্যাতু)', 'দুই রাকাতের পর বসে পড়ো:',
        'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
        'আত্তাহিয়্যাতু লিল্লাহি ওয়াসসালাওয়াতু ওয়াত্তাইয়্যিবাত, আসসালামু আলাইকা আইয়ুহান নাবিয়্যু ওয়া রাহমাতুল্লাহি ওয়া বারাকাতুহ, আসসালামু আলাইনা ওয়া আলা ইবাদিল্লাহিস সালিহীন, আশহাদু আল্লা ইলাহা ইল্লাল্লাহু ওয়া আশহাদু আন্না মুহাম্মাদান আবদুহু ওয়া রাসূলুহ'),
    _Sec('দরূদ শরীফ', 'শেষ বৈঠকে তাশাহহুদের পর দরূদে ইবরাহীম পড়ো:',
        'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
        'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদিও ওয়া আলা আলি মুহাম্মাদ, কামা সাল্লাইতা আলা ইবরাহীমা ওয়া আলা আলি ইবরাহীম, ইন্নাকা হামীদুম মাজীদ। আল্লাহুম্মা বারিক আলা মুহাম্মাদিও ওয়া আলা আলি মুহাম্মাদ, কামা বারাকতা আলা ইবরাহীমা ওয়া আলা আলি ইবরাহীম, ইন্নাকা হামীদুম মাজীদ'),
    _Sec('দোয়া মাসূরা', 'তারপর এই দোয়া পড়ো:',
        'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ وَارْحَمْنِي إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
        'আল্লাহুম্মা ইন্নী যালামতু নাফসী যুলমান কাছীরা, ওয়া লা ইয়াগফিরুয যুনূবা ইল্লা আনতা, ফাগফিরলী মাগফিরাতাম মিন ইনদিকা ওয়ারহামনী, ইন্নাকা আনতাল গাফূরুর রাহীম'),
    _Sec('সালাম', 'প্রথমে ডান দিকে, তারপর বাম দিকে মুখ ফিরিয়ে বলো:',
        'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ', 'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ'),
    _Sec('নামাজের পর', 'আয়াতুল কুরসী, তাসবিহে ফাতেমী (সুবহানাল্লাহ ৩৩, আলহামদুলিল্লাহ ৩৩, আল্লাহু আকবার ৩৪), তারপর মোনাজাত করো।'),
  ]),
  _Topic('রাকাতের তালিকা', 'Rakats', 'পাঁচ ওয়াক্ত ও জুমা', Icons.format_list_numbered, [
    _Sec('ফজর', 'সুন্নত ২ + ফরজ ২ = মোট ৪ রাকাত'),
    _Sec('যোহর', 'সুন্নত ৪ + ফরজ ৪ + সুন্নত ২ + নফল ২ = মোট ১২ রাকাত'),
    _Sec('আসর', 'সুন্নত ৪ + ফরজ ৪ = মোট ৮ রাকাত'),
    _Sec('মাগরিব', 'ফরজ ৩ + সুন্নত ২ + নফল ২ = মোট ৭ রাকাত'),
    _Sec('ইশা', 'সুন্নত ৪ + ফরজ ৪ + সুন্নত ২ + নফল ২ + বিতর ৩ = মোট ১৫ রাকাত'),
    _Sec('জুমা', 'কাবলাল জুমা ৪ + ফরজ ২ (খুতবার পর জামাতে) + বাদাল জুমা ৪ = মোট ১০ রাকাত'),
    _Sec('বিতর', 'ইশার পর ৩ রাকাত ওয়াজিব। তৃতীয় রাকাতে ফাতিহা-সূরার পর তাকবীর বলে হাত বেঁধে দোয়া কুনূত পড়তে হয়।',
        'اللَّهُمَّ إِنَّا نَسْتَعِينُكَ وَنَسْتَغْفِرُكَ وَنُؤْمِنُ بِكَ وَنَتَوَكَّلُ عَلَيْكَ وَنُثْنِي عَلَيْكَ الْخَيْرَ وَنَشْكُرُكَ وَلَا نَكْفُرُكَ وَنَخْلَعُ وَنَتْرُكُ مَنْ يَفْجُرُكَ، اللَّهُمَّ إِيَّاكَ نَعْبُدُ وَلَكَ نُصَلِّي وَنَسْجُدُ وَإِلَيْكَ نَسْعَى وَنَحْفِدُ وَنَرْجُو رَحْمَتَكَ وَنَخْشَى عَذَابَكَ إِنَّ عَذَابَكَ بِالْكُفَّارِ مُلْحِقٌ',
        'আল্লাহুম্মা ইন্না নাস্তাঈনুকা ওয়া নাস্তাগফিরুকা ওয়া নু\'মিনু বিকা ওয়া নাতাওয়াক্কালু আলাইকা ওয়া নুছনী আলাইকাল খাইর, ওয়া নাশকুরুকা ওয়া লা নাকফুরুকা ওয়া নাখলাউ ওয়া নাতরুকু মাইঁ ইয়াফজুরুক। আল্লাহুম্মা ইয়্যাকা না\'বুদু ওয়া লাকা নুসাল্লী ওয়া নাসজুদু ওয়া ইলাইকা নাসআ ওয়া নাহফিদু ওয়া নারজূ রাহমাতাকা ওয়া নাখশা আযাবাক, ইন্না আযাবাকা বিল কুফফারি মুলহিক'),
  ]),
  _Topic('জানাজা নামাজ', 'Janaza', 'পদ্ধতি ও দোয়া', Icons.people, [
    _Sec('পদ্ধতি',
        'জানাজায় রুকু-সিজদা নেই, ৪ তাকবীরে দাঁড়িয়ে পড়তে হয়:\n১. প্রথম তাকবীরের পর ছানা (ওয়া জাল্লা ছানাউকা সহ)\n২. দ্বিতীয় তাকবীরের পর দরূদ শরীফ\n৩. তৃতীয় তাকবীরের পর মৃতের জন্য দোয়া\n৪. চতুর্থ তাকবীরের পর ডান-বাম সালাম'),
    _Sec('প্রাপ্তবয়স্কের দোয়া', '',
        'اللَّهُمَّ اغْفِرْ لِحَيِّنَا وَمَيِّتِنَا وَشَاهِدِنَا وَغَائِبِنَا وَصَغِيرِنَا وَكَبِيرِنَا وَذَكَرِنَا وَأُنْثَانَا، اللَّهُمَّ مَنْ أَحْيَيْتَهُ مِنَّا فَأَحْيِهِ عَلَى الْإِسْلَامِ وَمَنْ تَوَفَّيْتَهُ مِنَّا فَتَوَفَّهُ عَلَى الْإِيمَانِ',
        'আল্লাহুম্মাগফির লিহাইয়্যিনা ওয়া মাইয়্যিতিনা ওয়া শাহিদিনা ওয়া গাইবিনা ওয়া সাগীরিনা ওয়া কাবীরিনা ওয়া যাকারিনা ওয়া উনছানা, আল্লাহুম্মা মান আহইয়াইতাহু মিন্না ফাআহয়িহি আলাল ইসলাম, ওয়া মান তাওয়াফফাইতাহু মিন্না ফাতাওয়াফফাহু আলাল ঈমান'),
    _Sec('নাবালক ছেলের দোয়া', '',
        'اللَّهُمَّ اجْعَلْهُ لَنَا فَرَطًا وَاجْعَلْهُ لَنَا أَجْرًا وَذُخْرًا وَاجْعَلْهُ لَنَا شَافِعًا وَمُشَفَّعًا',
        'আল্লাহুম্মাজআলহু লানা ফারাতাও ওয়াজআলহু লানা আজরাও ওয়া যুখরাও ওয়াজআলহু লানা শাফিআও ওয়া মুশাফ্ফাআ'),
    _Sec('নাবালিকা মেয়ের দোয়া', '',
        'اللَّهُمَّ اجْعَلْهَا لَنَا فَرَطًا وَاجْعَلْهَا لَنَا أَجْرًا وَذُخْرًا وَاجْعَلْهَا لَنَا شَافِعَةً وَمُشَفَّعَةً',
        'আল্লাহুম্মাজআলহা লানা ফারাতাও ওয়াজআলহা লানা আজরাও ওয়া যুখরাও ওয়াজআলহা লানা শাফিআতাও ওয়া মুশাফ্ফাআহ'),
  ]),
  _Topic('ঈদের নামাজ', 'Eid prayer', 'অতিরিক্ত তাকবীরসহ পদ্ধতি', Icons.celebration, [
    _Sec('পদ্ধতি (হানাফি)',
        'ঈদের নামাজ ২ রাকাত ওয়াজিব, আজান-ইকামত নেই, খুতবা নামাজের পর।\nপ্রথম রাকাত: তাকবীরে তাহরীমা ও ছানার পর অতিরিক্ত ৩ তাকবীর (প্রতিবার হাত কান পর্যন্ত তুলে ছেড়ে দাও, তৃতীয়বার হাত বাঁধো), তারপর ফাতিহা ও সূরা (সূরা আ\'লা), রুকু-সিজদা।\nদ্বিতীয় রাকাত: ফাতিহা ও সূরা (সূরা গাশিয়া) পড়ার পর রুকুর আগে অতিরিক্ত ৩ তাকবীর (হাত ছেড়ে দাও), চতুর্থ তাকবীরে রুকুতে যাও।'),
    _Sec('ঈদের দিনের সুন্নত',
        'গোসল, মিসওয়াক, উত্তম পোশাক, সুগন্ধি, ঈদুল ফিতরে নামাজের আগে মিষ্টি খাওয়া ও ফিতরা আদায়, ঈদুল আযহায় নামাজের পর কুরবানি, এক রাস্তায় যাওয়া অন্য রাস্তায় ফেরা, তাকবীর বলা।'),
  ]),
  _Topic('নফল নামাজসমূহ', 'Nafl prayers', 'তাহাজ্জুদ, ইশরাক, চাশত, আওয়াবীন, ইস্তিখারা', Icons.nightlight, [
    _Sec('তাহাজ্জুদ',
        'রাতের শেষ তৃতীয়াংশে ঘুম থেকে উঠে ২ রাকাত করে ৪, ৬, ৮ বা ১২ রাকাত। ফজরের আগে বিতর পড়ে নাও (ইশার পর না পড়লে)। তাহাজ্জুদের দোয়া কবুলের বিশেষ সময়।'),
    _Sec('ইশরাক', 'সূর্যোদয়ের প্রায় ১৫-২০ মিনিট পর ২ বা ৪ রাকাত। ফজরের পর জায়নামাজে বসে জিকির করে পড়লে পূর্ণ হজ-উমরার সওয়াবের হাদিস আছে।'),
    _Sec('চাশত (দোহা)', 'সূর্য উপরে উঠলে (সকাল ৯টা-১১টা নাগাদ) ২, ৪, ৮ বা ১২ রাকাত।'),
    _Sec('আওয়াবীন', 'মাগরিবের পর ৬ রাকাত (২ রাকাত করে)।'),
    _Sec('ইস্তিখারা',
        'কোনো গুরুত্বপূর্ণ সিদ্ধান্তে ২ রাকাত নফল পড়ে ইস্তিখারার দোয়া পড়ো, তারপর মনের ঝোঁক অনুযায়ী কাজ করো। দোয়ায় নিজের প্রয়োজন মনে মনে উল্লেখ করো।',
        'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ، فَإِنَّكَ تَقْدِرُ وَلَا أَقْدِرُ وَتَعْلَمُ وَلَا أَعْلَمُ وَأَنْتَ عَلَّامُ الْغُيُوبِ، اللَّهُمَّ إِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الْأَمْرَ خَيْرٌ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي فَاقْدُرْهُ لِي وَيَسِّرْهُ لِي ثُمَّ بَارِكْ لِي فِيهِ، وَإِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الْأَمْرَ شَرٌّ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي فَاصْرِفْهُ عَنِّي وَاصْرِفْنِي عَنْهُ وَاقْدُرْ لِيَ الْخَيْرَ حَيْثُ كَانَ ثُمَّ أَرْضِنِي بِهِ',
        'আল্লাহুম্মা ইন্নী আসতাখীরুকা বিইলমিকা ওয়া আসতাকদিরুকা বিকুদরাতিকা ওয়া আসআলুকা মিন ফাদলিকাল আযীম, ফাইন্নাকা তাকদিরু ওয়া লা আকদিরু ওয়া তা\'লামু ওয়া লা আ\'লামু ওয়া আনতা আল্লামুল গুয়ূব। আল্লাহুম্মা ইন কুনতা তা\'লামু আন্না হাযাল আমরা খাইরুল লী ফী দীনী ওয়া মাআশী ওয়া আকিবাতি আমরী ফাকদুরহু লী ওয়া ইয়াসসিরহু লী ছুম্মা বারিক লী ফীহ, ওয়া ইন কুনতা তা\'লামু আন্না হাযাল আমরা শাররুল লী ফী দীনী ওয়া মাআশী ওয়া আকিবাতি আমরী ফাসরিফহু আন্নী ওয়াসরিফনী আনহু ওয়াকদুর লিয়াল খাইরা হাইছু কানা ছুম্মা আরদিনী বিহ'),
    _Sec('তারাবীহ', 'রমজানে ইশার পর ২০ রাকাত (২ রাকাত করে), তারপর বিতর।'),
    _Sec('সালাতুত তাসবিহ',
        '৪ রাকাত; প্রতি রাকাতে ছানা, ফাতিহা-সূরার পর ও রুকু, কওমা, সিজদা, জলসা, দ্বিতীয় সিজদায় নির্দিষ্ট সংখ্যায় তাসবিহ পড়তে হয় (মোট ৩০০ বার)। বিস্তারিত পদ্ধতি আলেমের কাছ থেকে শিখে নাও।',
        'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلَهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ',
        'সুবহানাল্লাহি ওয়ালহামদু লিল্লাহি ওয়া লা ইলাহা ইল্লাল্লাহু ওয়াল্লাহু আকবার'),
  ]),
  _Topic('কাজা, সিজদায়ে সাহু ও অন্যান্য', 'Qaza & more', 'কাজা নামাজ, ভুলের সিজদা, মুসাফির, জামাত', Icons.rule, [
    _Sec('কাজা নামাজ',
        'ছুটে যাওয়া ফরজ ও বিতর কাজা আদায় করা ফরজ/ওয়াজিব। যত দ্রুত সম্ভব পড়ো। নিয়ত: অমুক ওয়াক্তের কাজা ফরজ। সুন্নতের কাজা সাধারণত নেই (ফজরের সুন্নত যোহরের আগে কাজা করা যায়)। ট্র্যাকার পেজে কাজার হিসাব রাখতে পারো।'),
    _Sec('সিজদায়ে সাহু',
        'নামাজে ওয়াজিব ছুটে গেলে বা ভুলে বাড়তি/কমতি হলে শেষ বৈঠকে তাশাহহুদ পড়ে ডান দিকে সালাম ফিরিয়ে ২ সিজদা দাও, তারপর আবার তাশাহহুদ, দরূদ, দোয়া পড়ে সালাম ফেরাও।'),
    _Sec('সিজদায়ে তিলাওয়াত',
        'কুরআনের ১৪টি সিজদার আয়াত পড়লে/শুনলে এক সিজদা ওয়াজিব: আল্লাহু আকবার বলে সিজদায় যাও, সিজদার তাসবিহ পড়ে আল্লাহু আকবার বলে উঠো।'),
    _Sec('মুসাফিরের নামাজ (কসর)',
        'প্রায় ৭৮ কিমি বা তার বেশি দূরত্বের সফরে ৪ রাকাত ফরজ ২ রাকাত পড়তে হয় (যোহর, আসর, ইশা)। ফজর ও মাগরিব পূর্ণ। গন্তব্যে ১৫ দিনের কম থাকার নিয়ত থাকলে কসর চলবে।'),
    _Sec('জামাতে নামাজ',
        'ইমামের পেছনে নিয়ত করে তাকবীর বলো, ছানা পড়ো, ইমামের কিরাত শোনো। ইমাম রুকুতে গেলে রুকুতে যাও। রাকাত ছুটে গেলে ইমামের সালামের পর উঠে বাকি রাকাত পূর্ণ করো।'),
    _Sec('জুমা',
        'যোহরের বদলে জুমা ফরজ (পুরুষ, মুকিম, সুস্থদের জন্য)। গোসল, পরিষ্কার পোশাক, সুগন্ধি, আগেভাগে মসজিদে যাওয়া, খুতবা মন দিয়ে শোনা, সূরা কাহফ পড়া সুন্নত।'),
    _Sec('নিষিদ্ধ সময়',
        'সূর্যোদয়ের সময়, ঠিক দ্বিপ্রহরে, সূর্যাস্তের সময় নামাজ পড়া নিষেধ। ফজরের পর সূর্যোদয় পর্যন্ত ও আসরের পর সূর্যাস্ত পর্যন্ত নফল পড়া মাকরূহ।'),
  ]),
];

const _duas = <_Sec>[
  _Sec('ঘুম থেকে ওঠার দোয়া', 'সকালে উঠে', 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ', 'আলহামদু লিল্লাহিল্লাযী আহইয়ানা বা\'দা মা আমাতানা ওয়া ইলাইহিন নুশূর'),
  _Sec('ঘুমানোর দোয়া', 'রাতে শোয়ার সময়', 'اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا', 'আল্লাহুম্মা বিসমিকা আমূতু ওয়া আহইয়া'),
  _Sec('খাবারের আগে', '', 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ', 'বিসমিল্লাহি ওয়া আলা বারাকাতিল্লাহ'),
  _Sec('খাবারের পরে', '', 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ', 'আলহামদু লিল্লাহিল্লাযী আতআমানা ওয়া সাকানা ওয়া জাআলানা মুসলিমীন'),
  _Sec('টয়লেটে ঢোকার দোয়া', 'বাম পা দিয়ে ঢোকো', 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ', 'আল্লাহুম্মা ইন্নী আঊযু বিকা মিনাল খুবুছি ওয়াল খাবাইছ'),
  _Sec('টয়লেট থেকে বের হওয়ার দোয়া', 'ডান পা দিয়ে বের হও', 'غُفْرَانَكَ، الْحَمْدُ لِلَّهِ الَّذِي أَذْهَبَ عَنِّي الْأَذَى وَعَافَانِي', 'গুফরানাক, আলহামদু লিল্লাহিল্লাযী আযহাবা আন্নিল আযা ওয়া আফানী'),
  _Sec('মসজিদে ঢোকার দোয়া', 'ডান পা দিয়ে ঢোকো', 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ', 'আল্লাহুম্মাফতাহ লী আবওয়াবা রাহমাতিক'),
  _Sec('মসজিদ থেকে বের হওয়ার দোয়া', 'বাম পা দিয়ে বের হও', 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ', 'আল্লাহুম্মা ইন্নী আসআলুকা মিন ফাদলিক'),
  _Sec('ঘর থেকে বের হওয়ার দোয়া', '', 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', 'বিসমিল্লাহি তাওয়াক্কালতু আলাল্লাহ, লা হাওলা ওয়া লা কুওয়াতা ইল্লা বিল্লাহ'),
  _Sec('ঘরে ঢোকার দোয়া', '', 'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى رَبِّنَا تَوَكَّلْنَا', 'বিসমিল্লাহি ওয়ালাজনা ওয়া বিসমিল্লাহি খারাজনা ওয়া আলা রাব্বিনা তাওয়াক্কালনা'),
  _Sec('সফরের দোয়া', 'যানবাহনে উঠে', 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ', 'সুবহানাল্লাযী সাখখারা লানা হাযা ওয়া মা কুন্না লাহু মুকরিনীন, ওয়া ইন্না ইলা রাব্বিনা লামুনকালিবূন'),
  _Sec('বাবা-মায়ের জন্য দোয়া', '', 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا', 'রাব্বির হামহুমা কামা রাব্বাইয়ানী সাগীরা'),
  _Sec('ক্ষমা চাওয়ার দোয়া (সাইয়্যিদুল ইস্তিগফার)', 'সকাল-সন্ধ্যায় পড়ো', 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ', 'আল্লাহুম্মা আনতা রাব্বী লা ইলাহা ইল্লা আনতা খালাকতানী ওয়া আনা আবদুকা ওয়া আনা আলা আহদিকা ওয়া ওয়া\'দিকা মাসতাতা\'তু, আঊযু বিকা মিন শাররি মা সানা\'তু, আবূউ লাকা বিনি\'মাতিকা আলাইয়্যা ওয়া আবূউ বিযাম্বী ফাগফিরলী ফাইন্নাহু লা ইয়াগফিরুয যুনূবা ইল্লা আনতা'),
  _Sec('বৃষ্টির দোয়া', '', 'اللَّهُمَّ صَيِّبًا نَافِعًا', 'আল্লাহুম্মা সাইয়্যিবান নাফিআ'),
  _Sec('অসুস্থকে দেখার দোয়া', '', 'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ', 'লা বা\'সা তাহূরুন ইন শাআল্লাহ'),
  _Sec('সেহরির নিয়ত', 'রোজার নিয়ত মনে মনে করলেই হয়', 'وَبِصَوْمِ غَدٍ نَوَيْتُ مِنْ شَهْرِ رَمَضَانَ', 'ওয়া বিসাওমি গাদিন নাওয়াইতু মিন শাহরি রামাদান'),
  _Sec('ইফতারের দোয়া', '', 'اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ', 'আল্লাহুম্মা লাকা সুমতু ওয়া আলা রিযকিকা আফতারতু'),
  _Sec('লাইলাতুল কদরের দোয়া', '', 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي', 'আল্লাহুম্মা ইন্নাকা আফুওউন তুহিব্বুল আফওয়া ফা\'ফু আন্নী'),
  _Sec('আয়নায় দেখার দোয়া', '', 'اللَّهُمَّ أَنْتَ حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي', 'আল্লাহুম্মা আনতা হাসসানতা খালকী ফাহাসসিন খুলুকী'),
  _Sec('হাঁচির জবাব', 'হাঁচি দিয়ে আলহামদুলিল্লাহ, শুনে ইয়ারহামুকাল্লাহ', 'يَرْحَمُكَ اللَّهُ', 'ইয়ারহামুকাল্লাহ'),
  _Sec('জ্ঞান বৃদ্ধির দোয়া', '', 'رَّبِّ زِدْنِي عِلْمًا', 'রাব্বি যিদনী ইলমা'),
  _Sec('দুনিয়া-আখিরাতের কল্যাণ', '', 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ', 'রাব্বানা আতিনা ফিদ্দুনইয়া হাসানাতাও ওয়া ফিল আখিরাতি হাসানাতাও ওয়া কিনা আযাবান নার'),
];

class LearnPage extends StatelessWidget {
  final bool bn;
  final VoidCallback onQuran, onAzkar, onNames, onMunajat, onTasbih, onQibla;
  const LearnPage(
      {super.key,
      required this.bn,
      required this.onQuran,
      required this.onAzkar,
      required this.onNames,
      required this.onMunajat,
      required this.onTasbih,
      required this.onQibla});
  String t(String a, String b) => bn ? a : b;

  @override
  Widget build(BuildContext context) {
    final quick = <(IconData, String, VoidCallback)>[
      (Icons.book, t('কুরআন', 'Quran'), onQuran),
      (Icons.wb_twilight, t('আজকার', 'Azkar'), onAzkar),
      (Icons.star, t('৯৯ নাম', '99 Names'), onNames),
      (Icons.volunteer_activism, t('মোনাজাত', 'Munajat'), onMunajat),
      (Icons.touch_app, t('তাসবিহ', 'Tasbih'), onTasbih),
      (Icons.explore, t('কিবলা', 'Qibla'), onQibla),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF0B6B4F), Color(0xFF06402E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.mosque, color: _gold, size: 34),
              const SizedBox(height: 8),
              Text(t('নামাজের সবকিছু শিখুন', 'Learn everything about Salah'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                  t('অজু, গোসল, পদ্ধতি, সূরা, দোয়া, জানাজা, ঈদ, তাহাজ্জুদ — সব এক জায়গায়, অফলাইন।',
                      'Wudu, ghusl, method, suras, duas, janaza, eid, tahajjud — all offline.'),
                  style: const TextStyle(color: Colors.white70, height: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.15,
          children: [
            for (final q in quick)
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: q.$3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(q.$1, color: _g, size: 28),
                      const SizedBox(height: 6),
                      Text(q.$2,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          color: _gold.withValues(alpha: .18),
          child: ListTile(
            leading: const CircleAvatar(
                backgroundColor: _g,
                child: Icon(Icons.image, color: Colors.white)),
            title: Text(t('ছবিসহ নামাজ গাইড', 'Illustrated Salah Guide'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t(
                'জায়নামাজে দাঁড়ানো থেকে সালাম — প্রতিটি ধাপে ছবি, আরবি, উচ্চারণ, অর্থ ও speaker',
                'Standing to salam — picture, Arabic, pronunciation, meaning & speaker')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(
                    builder: (_) => IllustratedGuidePage(bn: bn))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
                backgroundColor: _g,
                child: Icon(Icons.menu_book, color: Colors.white)),
            title: Text(t('নামাজের সূরা ও আয়াত', 'Suras & ayahs for Salah'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t(
                'ফাতিহা, ইয়াসীন, মুলক, ছোট সূরাসহ ২১টি সূরা + আয়াতুল কুরসী, আরবি + বাংলা অর্থ',
                '21 suras + Ayatul Kursi, Arabic + Bangla meaning')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => SuraListPage(bn: bn))),
          ),
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
                backgroundColor: _gold,
                child: Icon(Icons.favorite, color: Colors.white)),
            title: Text(t('দৈনন্দিন দোয়া', 'Daily duas'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t('${_duas.length}টি দোয়া আরবি + বাংলা উচ্চারণসহ',
                '${_duas.length} duas with transliteration')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => DuaPage(bn: bn))),
          ),
        ),
        const SizedBox(height: 6),
        for (final topic in _topics)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: _g.withValues(alpha: .12),
                  child: Icon(topic.icon, color: _g)),
              title: Text(t(topic.bn, topic.en),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(topic.sub),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => _TopicPage(topic, bn))),
            ),
          ),
        const SizedBox(height: 8),
        Text(
            t('পদ্ধতি সাধারণ হানাফি ফিকহ অনুযায়ী সহজ ভাষায় দেওয়া। মতভেদের বিষয়ে নিজের মসজিদের ইমাম/আলেমের পরামর্শ নিন।',
                'Method follows common Hanafi fiqh in simple words. Ask your local imam/scholar on disputed matters.'),
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
            textAlign: TextAlign.center),
      ],
    );
  }
}

class _TopicPage extends StatelessWidget {
  final _Topic topic;
  final bool bn;
  const _TopicPage(this.topic, this.bn);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(bn ? topic.bn : topic.en),
          backgroundColor: _g,
          foregroundColor: Colors.white),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: topic.secs.length,
        itemBuilder: (_, i) => _secCard(context, topic.secs[i], i + 1),
      ),
    );
  }
}

Widget _secCard(BuildContext context, _Sec s, int n) {
  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
                radius: 14,
                backgroundColor: _g,
                child: Text('$n',
                    style: const TextStyle(color: Colors.white, fontSize: 13))),
            const SizedBox(width: 10),
            Expanded(
                child: Text(s.h,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold))),
          ]),
          if (s.b.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(s.b, style: const TextStyle(height: 1.55)),
          ],
          if (s.ar != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: _g.withValues(alpha: .07),
                  borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.ar!,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 21, height: 1.9, fontFamily: 'NotoNaskhArabic')),
                  if (s.tr != null) ...[
                    const SizedBox(height: 8),
                    Text(s.tr!, style: const TextStyle(height: 1.5)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class DuaPage extends StatefulWidget {
  final bool bn;
  const DuaPage({super.key, required this.bn});
  @override
  State<DuaPage> createState() => _DuaPageState();
}

class _DuaPageState extends State<DuaPage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = _duas
        .where((d) => _q.isEmpty || d.h.contains(_q) || d.b.contains(_q))
        .toList();
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.bn ? 'দৈনন্দিন দোয়া' : 'Daily duas'),
          backgroundColor: _g,
          foregroundColor: Colors.white),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => _q = v.trim()),
            decoration: InputDecoration(
              hintText: widget.bn ? 'দোয়া খুঁজুন…' : 'Search dua…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: list.length,
            itemBuilder: (_, i) => _secCard(context, list[i], i + 1),
          ),
        ),
      ]),
    );
  }
}

class SuraListPage extends StatefulWidget {
  final bool bn;
  const SuraListPage({super.key, required this.bn});
  @override
  State<SuraListPage> createState() => _SuraListPageState();
}

class _SuraListPageState extends State<SuraListPage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = namazSuras
        .where((s) =>
            _q.isEmpty ||
            s.en.toLowerCase().contains(_q.toLowerCase()) ||
            '${s.n}'.contains(_q))
        .toList();
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.bn ? 'নামাজের সূরা ও আয়াত' : 'Suras for Salah'),
          backgroundColor: _g,
          foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _q = v.trim()),
            decoration: InputDecoration(
              hintText: widget.bn ? 'সূরা খুঁজুন…' : 'Search sura…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: _gold.withValues(alpha: .15),
            child: ListTile(
              leading: const Icon(Icons.shield, color: _g),
              title: Text(
                  widget.bn
                      ? 'আয়াতুল কুরসী ও বিশেষ আয়াত'
                      : 'Ayatul Kursi & special ayahs',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(widget.bn
                  ? '২:২৫৫, সূরা বাকারার শেষ ২ আয়াতসহ'
                  : '2:255 and last 2 ayahs of Baqarah'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => _SpecialAyahPage(widget.bn))),
            ),
          ),
          for (final s in list)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                    backgroundColor: _g,
                    child: Text('${s.n}',
                        style: const TextStyle(color: Colors.white))),
                title: Text(s.en,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(widget.bn
                    ? '${s.ayahs.length} আয়াত · আরবি + বাংলা অর্থ'
                    : '${s.ayahs.length} ayahs'),
                trailing: Text(s.name,
                    style: const TextStyle(fontSize: 17, color: _g)),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => _SuraPage(s, widget.bn))),
              ),
            ),
        ],
      ),
    );
  }
}

class _SuraPage extends StatefulWidget {
  final SuraText sura;
  final bool bn;
  const _SuraPage(this.sura, this.bn);
  @override
  State<_SuraPage> createState() => _SuraPageState();
}

class _SuraPageState extends State<_SuraPage> {
  double _fs = 24;
  bool _meaning = true;
  @override
  Widget build(BuildContext context) {
    final s = widget.sura;
    return Scaffold(
      appBar: AppBar(
          title: Text('${s.n}. ${s.en}'),
          backgroundColor: _g,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
                icon: const Icon(Icons.text_decrease),
                onPressed: () => setState(() => _fs = (_fs - 2).clamp(18, 40))),
            IconButton(
                icon: const Icon(Icons.text_increase),
                onPressed: () => setState(() => _fs = (_fs + 2).clamp(18, 40))),
            IconButton(
                icon: Icon(_meaning ? Icons.translate : Icons.translate_outlined),
                onPressed: () => setState(() => _meaning = !_meaning)),
          ]),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: s.ayahs.length,
        itemBuilder: (_, i) {
          final a = s.ayahs[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(label: Text('${s.n}:${i + 1}')),
                  ),
                  const SizedBox(height: 8),
                  Text(a[0],
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: _fs, height: 2, fontFamily: 'NotoNaskhArabic')),
                  if (_meaning) ...[
                    const Divider(height: 24),
                    Text(a[1], style: const TextStyle(height: 1.55)),
                    const SizedBox(height: 4),
                    Text(a[2],
                        style: TextStyle(
                            color: Theme.of(context).hintColor, height: 1.4)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SpecialAyahPage extends StatelessWidget {
  final bool bn;
  const _SpecialAyahPage(this.bn);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(bn ? 'বিশেষ আয়াত' : 'Special ayahs'),
          backgroundColor: _g,
          foregroundColor: Colors.white),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: specialAyahs.length,
        itemBuilder: (_, i) {
          final a = specialAyahs[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(label: Text(a[0]))),
                  const SizedBox(height: 8),
                  Text(a[1],
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 24, height: 2, fontFamily: 'NotoNaskhArabic')),
                  const Divider(height: 24),
                  Text(a[2], style: const TextStyle(height: 1.55)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
