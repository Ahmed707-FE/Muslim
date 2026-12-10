import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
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

class Zekr {
  final String text;
  final int count;
  Zekr(this.text, this.count);
}

final Map<String, List<Zekr>> azkarData = {
  'أذكار الصباح': [
    Zekr('أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ', 1),
    Zekr('اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ', 1),
    Zekr('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 100),
  ],
  'أذكار المساء': [
    Zekr('أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ', 1),
    Zekr('أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', 3),
  ],
  'أذكار بعد الصلاة': [
    Zekr('أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ', 1),
    Zekr('سُبْحَانَ اللَّهِ', 33),
    Zekr('الْحَمْدُ لِلَّهِ', 33),
    Zekr('اللَّهُ أَكْبَرُ', 33),
  ],
  'أذكار قبل النوم': [
    Zekr('بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 1),
    Zekr('آية الكرسي: اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ...', 1),
  ],
};

final List<String> shortAzkar = [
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
  PrayerTimes? prayerTimes;
  String city = 'دبي';
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadPrayers();
    timer = Timer.periodic(const Duration(minutes: 30), (_) {
      if (!mounted) return;
      final z = shortAzkar[Random().nextInt(shortAzkar.length)];
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فَذَكِّرْ: $z', textDirection: TextDirection.rtl)));
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> loadPrayers() async {
    final coords = Coordinates(25.2048, 55.2708);
    final params = CalculationMethod.dubai.getParameters()..madhab = Madhab.shafi;
    setState(() {
      prayerTimes = PrayerTimes.today(coords, params);
    });
    try {
      final res = await http.get(Uri.parse('http://ip-api.com'));
      if (res.statusCode == 200) {
        final d = json.decode(res.body);
        final liveCoords = Coordinates(d['lat'], d['lon']);
        setState(() {
          city = d['city'] ?? 'موقعك';
          prayerTimes = PrayerTimes.today(liveCoords, params);
        });
      }
    } catch (_) {}
  }

  String fmt(DateTime? t) {
    if (t == null) return '--:--';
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
                      Text('مواقيت الصلاة ($city)', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.teal)),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _col('الفجر', fmt(prayerTimes?.fajr)),
                          _col('الظهر', fmt(prayerTimes?.dhuhr)),
                          _col('العصر', fmt(prayerTimes?.asr)),
                          _col('المغرب', fmt(prayerTimes?.maghrib)),
                          _col('العشاء', fmt(prayerTimes?.isha)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranScreen())),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.teal.shade700, borderRadius: BorderRadius.circular(16)),
                  child: const Row(
                    children: [
                      Icon(Icons.menu_book, color: Colors.white, size: 36),
                      SizedBox(width: 16),
                      Expanded(child: Text('القرآن الكريم المجود (قراءة واستماع)', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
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
                children: azkarData.keys.map((k) {
                  return InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AzkarScreen(title: k, list: azkarData[k]!))),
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

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});
  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  List surahs = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    http.get(Uri.parse('https://alquran.cloud')).then((res) {
      if (res.statusCode == 200) {
        setState(() {
          surahs = json.decode(res.body)['data'];
          loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('سور القرآن الكريم'), backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: surahs.length,
                itemBuilder: (c, i) => ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('${surahs[i]['number']}', style: const TextStyle(color: Colors.white))),
                  title: Text(surahs[i]['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => SurahScreen(num: surahs[i]['number'], name: surahs[i]['name']))),
                ),
              ),
      ),
    );
  }
}

class SurahScreen extends StatefulWidget {
  final int num;
  final String name;
  const SurahScreen({super.key, required this.num, required this.name});
  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  List ayahs = [];
  bool loading = true;
  final AudioPlayer player = AudioPlayer();
  String reciter = 'ar.alafasy';
  bool playing = false;

  final Map<String, String> reciters = {
    'العفاسي': 'ar.alafasy',
    'السديس': 'ar.abdurrahmaansudais',
    'الحصري': 'ar.husary',
    'المنشاوي': 'ar.minshawi',
    'المعيقلي': 'ar.mahermuaiqly',
  };

  @override
  void initState() {
    super.initState();
    http.get(Uri.parse('https://alquran.cloud{widget.num}/quran-tajweed')).then((res) {
      if (res.statusCode == 200) {
        setState(() {
          ayahs = json.decode(res.body)['data']['ayahs'];
          loading = false;
        });
      }
    });
  }

  Future<void> toggleAudio() async {
    if (playing) {
      await player.stop();
      setState(() => playing = false);
    } else {
