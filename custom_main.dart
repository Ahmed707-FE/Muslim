import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:adhan/adhan.dart';

void main() {
  runApp(const MuslimApp());
}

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

// ================= بيانات الأذكار =================
class ZekrModel {
  final String text;
  final int count;
  final String reward;
  ZekrModel({required this.text, required this.count, this.reward = ''});
}

final Map<String, List<ZekrModel>> allAzkar = {
  'أذكار الصباح': [
    ZekrModel(
      text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 1,
    ),
    ZekrModel(
      text: 'اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ',
      count: 1,
      reward: 'سيد الاستغفار: من قالها موقناً بها فمات من يومه دخل الجنة',
    ),
    ZekrModel(text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', count: 100, reward: 'حُطَّتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ'),
  ],
  'أذكار المساء': [
    ZekrModel(
      text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 1,
    ),
    ZekrModel(
      text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      count: 3,
      reward: 'لم يضره شيء في تلك الليلة',
    ),
  ],
  'أذكار بعد الصلاة': [
    ZekrModel(text: 'أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ، وَمِنْكَ السَّلاَمُ، تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ', count: 1),
    ZekrModel(text: 'سُبْحَانَ اللَّهِ', count: 33),
    ZekrModel(text: 'الْحَمْدُ لِلَّهِ', count: 33),
    ZekrModel(text: 'اللَّهُ أَكْبَرُ', count: 33),
  ],
  'أذكار قبل النوم': [
    ZekrModel(text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', count: 1),
    ZekrModel(text: 'آية الكرسي: اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ...', count: 1, reward: 'لا يزال عليك من الله حافظ'),
  ],
};

final List<String> reminderAzkar = [
  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
  'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
];

// ================= الشاشة الرئيسية =================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PrayerTimes? prayerTimes;
  String cityName = 'جاري تحديد الموقع...';
  bool isLoading = true;
  Timer? _zekrTimer;

  @override
  void initState() {
    super.initState();
    fetchLocationAndPrayers();
    // تنبيه ذكر تلقائي كل 30 دقيقة
    _zekrTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
      if (!mounted) return;
      final zekr = reminderAzkar[Random().nextInt(reminderAzkar.length)];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فَذَكِّرْ: $zekr', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16)),
          backgroundColor: Colors.teal.shade800,
          duration: const Duration(seconds: 6),
        ),
      );
    });
  }

  @override
  void dispose() {
    _zekrTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchLocationAndPrayers() async {
    try {
      final res = await http.get(Uri.parse('http://ip-api.com'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final coords = Coordinates(data['lat'], data['lon']);
        final params = CalculationMethod.egyptian.getParameters();
        params.madhab = Madhab.shafi;
        setState(() {
          cityName = data['city'] ?? 'موقعك الحالي';
          prayerTimes = PrayerTimes.today(coords, params);
          isLoading = false;
        });
        return;
      }
    } catch (_) {}
    // إحداثيات افتراضية (مكة المكرمة) في حال عدم توفر الإنترنت
    final coords = Coordinates(21.4225, 39.8262);
    final params = CalculationMethod.umm_al_qura.getParameters();
    setState(() {
      cityName = 'مكة المكرمة';
      prayerTimes = PrayerTimes.today(coords, params);
      isLoading = false;
    });
  }

  String formatTime(DateTime? time) {
    if (time == null) return '--:--';
    int hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    String period = time.hour >= 12 ? 'م' : 'ص';
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تطبيق المسلم'),
          centerTitle: true,
          backgroundColor: Colors.teal.shade700,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('مواقيت الصلاة ($cityName)', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.teal)),
                      const Divider(),
                      isLoading
                          ? const CircularProgressIndicator()
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _prayerCol('الفجر', formatTime(prayerTimes?.fajr)),
                                _prayerCol('الظهر', formatTime(prayerTimes?.dhuhr)),
                                _prayerCol('العصر', formatTime(prayerTimes?.asr)),
                                _prayerCol('المغرب', formatTime(prayerTimes?.maghrib)),
                                _prayerCol('العشاء', formatTime(prayerTimes?.isha)),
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
                      Icon(Icons.menu_book_rounded, color: Colors.white, size: 40),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('القرآن الكريم المجود', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text('قراءة بألوان التجويد واستماع للقراء', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, color: Colors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('حصن المسلم والأذكار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.5,
                children: allAzkar.keys.map((category) {
                  return InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AzkarListScreen(categoryName: category, azkarList: allAzkar[category]!)),
                    ),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.spa, color: Colors.teal, size: 30),
                          const SizedBox(height: 8),
                          Text(category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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

  Widget _prayerCol(String name, String time) {
    return Column(
      children: [
