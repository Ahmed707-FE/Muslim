import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  runApp(const MuslimApp());
}

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مسلم',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D5C46),
          primary: const Color(0xFF0D5C46),
          secondary: const Color(0xFFD4AF37),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: SadaqahSplashScreen(),
      ),
    );
  }
}

// 1. شاشة الصدقة الجارية في بداية التطبيق
class SadaqahSplashScreen extends StatelessWidget {
  const SadaqahSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF083D2E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mosque, size: 80, color: Color(0xFFD4AF37)),
              const SizedBox(height: 20),
              const Text(
                'تطبيق مُسلم',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                ),
                child: const Column(
                  children: [
                    Text(
                      'صدقة جارية على روح المغفور لهم بإذن الله:',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'الحاج أحمد أبو عبده\nوعز أحمد عبده\nوحليمة حسن الكناني',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        height: 1.8,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'اللهم اغفر لهم وارحمهم واجعل هذا العمل في ميزان حسناتهم',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF083D2E),
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Directionality(
                        textDirection: TextDirection.rtl,
                        child: MainHomeScreen(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text(
                  'دخول التطبيق',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 2. الشاشة الرئيسية للتنقل بين الأقسام
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const QuranSectionScreen(),
    const AdhkarSectionScreen(),
    const AdhanSectionScreen(),
    const RemindersSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'القرآن والتجويد'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'حصن المسلم'),
          NavigationDestination(icon: Icon(Icons.volume_up), label: 'الأذان'),
          NavigationDestination(icon: Icon(Icons.notifications_active), label: 'تذكير الذكر'),
        ],
      ),
    );
  }
}

// 3. قسم القرآن الكريم كامل بالتجويد والاستماع لكل المقرئين
class QuranSectionScreen extends StatefulWidget {
  const QuranSectionScreen({super.key});

  @override
  State<QuranSectionScreen> createState() => _QuranSectionScreenState();
}

class _QuranSectionScreenState extends State<QuranSectionScreen> {
  List<dynamic> _surahs = [];
  bool _loading = true;
  String _selectedReciter = 'ar.alafasy';

  final Map<String, String> _reciters = {
    'ar.alafasy': 'مشاري راشد العفاسي',
    'ar.abdulbasitmurattal': 'عبد الباسط عبد الصمد (مرتل)',
    'ar.husary': 'محمود خليل الحصري',
    'ar.minshawi': 'محمد صديق المنشاوي',
    'ar.mahermuaiqly': 'ماهر المعيقلي',
    'ar.sudais': 'عبد الرحمن السديس',
    'ar.shuraim': 'سعود الشريم',
    'ar.ahmedajamy': 'أحمد بن علي العجمي',
    'ar.hudhaify': 'علي بن عبد الرحمن الحذيفي',
    'ar.shaatree': 'أبو بكر الشاطري',
  };

  @override
  void initState() {
    super.initState();
    _fetchSurahs();
  }

  Future<void> _fetchSurahs() async {
    try {
      final res = await http.get(Uri.parse('https://alquran.cloud'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          _surahs = data['data'];
          _loading = false;
        });
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم بالتجويد'),
        backgroundColor: const Color(0xFF0D5C46),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFE8F3F0),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over, color: Color(0xFF0D5C46)),
                const SizedBox(width: 10),
                const Text('القارئ:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedReciter,
                    items: _reciters.entries.map((e) {
                      return DropdownMenuItem(value: e.key, child: Text(e.value));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedReciter = val);
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _surahs.isEmpty
                    ? Center(
                        child: ElevatedButton(
                          onPressed: _fetchSurahs,
                          child: const Text('إعادة تحميل السور (تأكد من الإنترنت)'),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _surahs.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final surah = _surahs[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF0D5C46),
                              foregroundColor: Colors.white,
                              child: Text('${surah['number']}'),
                            ),
                            title: Text(
                              surah['name'],
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
