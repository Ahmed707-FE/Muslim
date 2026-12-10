import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:adhan/adhan.dart';

void main() => runApp(const MuslimApp());

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق المسلم',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomeScreen(),
    );
  }
}

final Map<String, List<Map<String, dynamic>>> azkar = {
  'أذكار الصباح': [
    {'t': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ', 'c': 1},
    {'t': 'اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ', 'c': 1},
    {'t': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'c': 100},
  ],
  'أذكار المساء': [
    {'t': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ', 'c': 1},
    {'t': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', 'c': 3},
  ],
  'أذكار بعد الصلاة': [
    {'t': 'أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ', 'c': 1},
    {'t': 'سُبْحَانَ اللَّهِ (33) - الْحَمْدُ لِلَّهِ (33) - اللَّهُ أَكْبَرُ (33)', 'c': 1},
  ],
  'أذكار قبل النوم': [
    {'t': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 'c': 1},
    {'t': 'آية الكرسي: اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ...', 'c': 1},
  ],
};

final List<String> reminders = [
  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
  'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
];
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PrayerTimes prayerTimes;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    final coords = Coordinates(25.2048, 55.2708);
    final params = CalculationMethod.dubai.getParameters()..madhab = Madhab.shafi;
    prayerTimes = PrayerTimes.today(coords, params);

    timer = Timer.periodic(const Duration(minutes: 30), (_) {
      if (!mounted) return;
      final z = reminders[Random().nextInt(reminders.length)];
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فَذَكِّرْ: $z', textDirection: TextDirection.rtl)));
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String fmt(DateTime t) {
    int h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'م' : 'ص'}';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تطبيق المسلم'), centerTitle: true, backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('مواقيت الصلاة (دبي)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _col('الفجر', fmt(prayerTimes.fajr)),
                          _col('الظهر', fmt(prayerTimes.dhuhr)),
                          _col('العصر', fmt(prayerTimes.asr)),
                          _col('المغرب', fmt(prayerTimes.maghrib)),
                          _col('العشاء', fmt(prayerTimes.isha)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranListScreen())),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.teal.shade700, borderRadius: BorderRadius.circular(16)),
                  child: const Row(
                    children: [
                      Icon(Icons.menu_book, color: Colors.white, size: 36),
                      SizedBox(width: 16),
                      Expanded(child: Text('القرآن الكريم كاملاً (قراءة واستماع)', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
                      Icon(Icons.arrow_forward_ios, color: Colors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('الأذكار وحصن المسلم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: azkar.keys.map((k) {
                  return InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AzkarScreen(title: k, list: azkar[k]!))),
                    child: Card(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.spa, color: Colors.teal),
                          const SizedBox(height: 6),
                          Text(k, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _col(String n, String t) => Column(children: [Text(n, style: const TextStyle(fontWeight: FontWeight.bold)), Text(t, style: const TextStyle(fontSize: 12))]);
}
class QuranListScreen extends StatelessWidget {
  const QuranListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('سور القرآن الكريم'), backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
        body: ListView.builder(
          itemCount: 114,
          itemBuilder: (c, i) {
            int surahNum = i + 1;
            return ListTile(
              leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('$surahNum', style: const TextStyle(color: Colors.white))),
              title: Text(quran.getSurahNameArabic(surahNum), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text('عدد الآيات: ${quran.getVerseCount(surahNum)}'),
              onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => SurahReadScreen(surahNum: surahNum))),
            );
          },
        ),
      ),
    );
  }
}

class SurahReadScreen extends StatelessWidget {
  final int surahNum;
  const SurahReadScreen({super.key, required this.surahNum});

  @override
  Widget build(BuildContext context) {
    int count = quran.getVerseCount(surahNum);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(quran.getSurahNameArabic(surahNum)),
          backgroundColor: Colors.teal.shade700,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            List.generate(count, (i) => '${quran.getVerse(surahNum, i + 1)} ﴿${i + 1}﴾').join(' '),
            textAlign: TextAlign.justify,
            style: const TextStyle(fontSize: 23, height: 2.0),
          ),
        ),
      ),
    );
  }
}

class AzkarScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> list;
  const AzkarScreen({super.key, required this.title, required this.list});
  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  late List<int> counts;
  @override
  void initState() {
    super.initState();
    counts = widget.list.map((e) => e['c'] as int).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: widget.list.length,
          itemBuilder: (c, i) => Card(
            child: InkWell(
              onTap: () {
                if (counts[i] > 0) setState(() => counts[i]--);
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(widget.list[i]['t'], style: const TextStyle(fontSize: 18, height: 1.6), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Chip(
                      backgroundColor: counts[i] == 0 ? Colors.grey : Colors.teal,
                      label: Text(counts[i] == 0 ? 'تم بحمد الله ✓' : 'التكرار: ${counts[i]}', style: const TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
