import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MuslimApp());

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق مُسلم',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF145338),
        scaffoldBackgroundColor: const Color(0xFFF3F6F4),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145338), primary: const Color(0xFF145338)),
        useMaterial3: true,
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: SadaqaScreen()),
    );
  }
}

class SadaqaScreen extends StatelessWidget {
  const SadaqaScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145338),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                children: [
                  SizedBox(height: 10),
                  Icon(Icons.mosque, size: 55, color: Color(0xFFD4AF37)),
                  SizedBox(height: 8),
                  Text('تطبيق مُسلم', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF10432D),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                ),
                child: const Column(
                  children: [
                    Text('صدقة جارية على روح المغفور لهم بإذن الله:', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
                    SizedBox(height: 12),
                    Text('الحاج أحمد أبو عبده\nالأستاذ عماد السلسيلي\nالحاجة عز أحمد عبده\nالحاجة حليمة حسن الكناني', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, height: 1.6, fontWeight: FontWeight.bold, color: Colors.white)),
                    Divider(color: Color(0xFFD4AF37), height: 24),
                    Text('«اللَّهُمَّ اغْفِرْ لَهُمْ وَارْحَمْهُمْ، وَعَافِهِمْ وَاعْفُ عَنْهُمْ، وَأَكْرِمْ نُزُلَهُمْ، وَوَسِّعْ مُدْخَلَهُمْ، وَاغْسِلْهُمْ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِمْ مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الأَبْيَضُ مِنَ الدَّنَسِ، وَأَدْخِلْهُمُ الْجَنَّةَ، وَأَعِذْهُمْ مِنْ عَذَابِ الْقَبْرِ وَعَذَابِ النَّارِ»', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.7, color: Colors.white)),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF145338)),
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const Directionality(textDirection: TextDirection.rtl, child: HomeScreen()))),
                  child: const Text('آمين - دخول التطبيق', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int idx = 0;
  final pages = const [QuranPage(), AdhkarPage(), PrayerPage(), AudioPage(), AsmaPage()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: idx, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'الأذكار'),
          NavigationDestination(icon: Icon(Icons.access_time), label: 'المواقيت'),
          NavigationDestination(icon: Icon(Icons.volume_up), label: 'الصوتيات'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'الأسماء'),
        ],
      ),
    );
  }
}

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});
  @override
  State<QuranPage> createState() => QuranPageState();
}

class QuranPageState extends State<QuranPage> {
  final ctrl = PageController();
  int page = 1;
  final surahs = [
    {'n': 'الفاتحة', 'p': 1}, {'n': 'البقرة', 'p': 2}, {'n': 'آل عمران', 'p': 50},
    {'n': 'النساء', 'p': 77}, {'n': 'المائدة', 'p': 106}, {'n': 'الأنعام', 'p': 128},
    {'n': 'الأعراف', 'p': 151}, {'n': 'الكهف', 'p': 293}, {'n': 'مريم', 'p': 305},
    {'n': 'يس', 'p': 440}, {'n': 'الرحمن', 'p': 531}, {'n': 'الواقعة', 'p': 534},
    {'n': 'الملك', 'p': 562}, {'n': 'النبأ', 'p': 582}, {'n': 'الإخلاص', 'p': 604}
  ];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final saved = p.getInt('qpage') ?? 1;
      if (mounted) {
        setState(() => page = saved);
        ctrl.jumpToPage(saved - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF145338),
        foregroundColor: Colors.white,
        title: Text('المصحف الشريف (ص $page)'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (ctx) => Directionality(
                textDirection: TextDirection.rtl,
                child: ListView(
                  children: surahs.map((s) => ListTile(
                    title: Text('سورة ${s['n']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Text('ص ${s['p']}'),
                    onTap: () {
                      Navigator.pop(ctx);
                      ctrl.jumpToPage((s['p'] as int) - 1);
                    },
                  )).toList(),
                ),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            color: const Color(0xFFE8F1ED),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('● غنة', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                Text('● مدود', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                Text('● قلقلة', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                Text('● تفخيم', style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: ctrl,
              itemCount: 604,
              onPageChanged: (i) {
                setState(() => page = i + 1);
                SharedPreferences.getInstance().then((p) => p.setInt('qpage', i + 1));
              },
              itemBuilder: (ctx, i) {
                final numStr = (i + 1).toString().padLeft(3, '0');
                final imgUrl = 'https://quran.com';
                return InteractiveViewer(
                  child: Image.network(
                    imgUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (c, child, prog) => prog == null ? child : const Center(child: CircularProgressIndicator()),
                    errorBuilder: (c, e, s) => Center(
                      child: ElevatedButton(onPressed: () => setState(() {}), child: const Text('تأكد من الإنترنت - اضغط للإعادة')),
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

class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});
  @override
  State<PrayerPage> createState() => PrayerPageState();
}

class PrayerPageState extends State<PrayerPage> {
  String city = 'Dubai';
  Map<String, String>? times;
  String hijri = '';
  bool loading = true;

  final cities = {
    'Dubai': ['دبي - الإمارات', 'Dubai', 'UAE'],
    'AbuDhabi': ['أبوظبي - الإمارات', 'Abu Dhabi', 'UAE'],
    'Sharjah': ['الشارقة - الإمارات', 'Sharjah', 'UAE'],
    'Cairo': ['القاهرة - مصر', 'Cairo', 'Egypt'],
    'Makkah': ['مكة المكرمة', 'Makkah', 'Saudi Arabia'],
    'Riyadh': ['الرياض', 'Riyadh', 'Saudi Arabia'],
    'Kuwait': ['الكويت', 'Kuwait City', 'Kuwait'],
  };

  @override
  void initState() {
    super.initState();
    loadTimes();
  }

  String fmt(String t) {
    final p = t.split(' ')[0].split(':');
    int h = int.parse(p[0]);
    final m = p[1];
    final ap = h >= 12 ? 'م' : 'ص';
    if (h > 12) h -= 12;
    if (h == 0) h = 12;
    return '$h:$m $ap';
  }

  Future<void> loadTimes() async {
    setState(() => loading = true);
    final info = cities[city]!;
    final prefs = await SharedPreferences.getInstance();
    try {
      final uri = Uri.https('https://aladhan.com', '/v1/timingsByCity', {
        'city': info[1],
        'country': info[2],
        'method': '8',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
