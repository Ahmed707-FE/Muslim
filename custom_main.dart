import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MuslimApp());
}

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF145338),
          primary: const Color(0xFF145338),
          secondary: const Color(0xFFD4AF37),
        ),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: SadaqaSplashScreen(),
      ),
    );
  }
}

// ==========================================
// 1. شاشة الصدقة الجارية
// ==========================================
class SadaqaSplashScreen extends StatelessWidget {
  const SadaqaSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145338),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 10),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.mosque, size: 40, color: Color(0xFF145338)),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'تطبيق مُسلم',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF10432D),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                ),
                child: const Column(
                  children: [
                    Text(
                      'صدقة جارية على روح المغفور لهم بإذن الله:',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37)),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'الحاج أحمد أبو عبده\nالأستاذ عماد السلسيلي\nالحاجة عز أحمد عبده\nالحاجة حليمة حسن الكناني',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, height: 1.6, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 16),
                    Divider(color: Color(0xFFD4AF37), thickness: 0.8),
                    SizedBox(height: 12),
                    Text(
                      '«اللَّهُمَّ اغْفِرْ لَهُمْ وَارْحَمْهُمْ، وَعَافِهِمْ وَاعْفُ عَنْهُمْ، وَأَكْرِمْ نُزُلَهُمْ، وَوَسِّعْ مُدْخَلَهُمْ، وَاغْسِلْهُمْ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِمْ مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الأَبْيَضُ مِنَ الدَّنَسِ، وَأَبْدِلْهُمْ دَاراً خَيْراً مِنْ دَارِهِمْ، وَأَهْلاً خَيْراً مِنْ أَهْلِهِمْ، وَأَدْخِلْهُمُ الْجَنَّةَ، وَأَعِذْهُمْ مِنْ عَذَابِ الْقَبْرِ وَعَذَابِ النَّارِ، اللَّهُمَّ اجْعَلْ هَذَا الْعَمَلَ فِي مِيزَانِ حَسَنَاتِهِمْ يَا أَرْحَمَ الرَّاحِمِينَ»',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, height: 1.7, color: Colors.white),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: const Color(0xFF145338),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Directionality(
                          textDirection: TextDirection.rtl,
                          child: MainNavigationScreen(),
                        ),
                      ),
                    );
                  },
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

// ==========================================
// 2. التنقل السفلي (4 تبويبات)
// ==========================================
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    QuranPage(),
    AdhkarPage(),
    PrayerTimesPage(),
    AdhanAudioPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD8EBE2),
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: Color(0xFF145338)),
            label: 'المصحف',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite, color: Color(0xFF145338)),
            label: 'الأذكار',
          ),
          NavigationDestination(
            icon: Icon(Icons.access_time),
            selectedIcon: Icon(Icons.access_time_filled, color: Color(0xFF145338)),
            label: 'المواقيت',
          ),
          NavigationDestination(
            icon: Icon(Icons.volume_up_outlined),
            selectedIcon: Icon(Icons.volume_up, color: Color(0xFF145338)),
            label: 'الأذان',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 3. صفحة المصحف المجود (روابط صور سريعة وموثوقة)
// ==========================================
class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  late PageController _pageController;
  int _currentPage = 1;

  final List<Map<String, dynamic>> _surahs = [
    {'name': 'الفاتحة', 'page': 1},
    {'name': 'البقرة', 'page': 2},
    {'name': 'آل عمران', 'page': 50},
    {'name': 'النساء', 'page': 77},
    {'name': 'المائدة', 'page': 106},
    {'name': 'الأنعام', 'page': 128},
    {'name': 'الأعراف', 'page': 151},
    {'name': 'الكهف', 'page': 293},
    {'name': 'مريم', 'page': 305},
    {'name': 'يس', 'page': 440},
    {'name': 'الرحمن', 'page': 531},
    {'name': 'الواقعة', 'page': 534},
    {'name': 'الملك', 'page': 562},
    {'name': 'النبأ', 'page': 582},
    {'name': 'الإخلاص', 'page': 604},
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadLastPage();
  }

  Future<void> _loadLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = prefs.getInt('last_quran_page') ?? 1;
    if (mounted) {
      setState(() => _currentPage = savedPage);
      _pageController.jumpToPage(savedPage - 1);
    }
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_quran_page', page);
  }

  String _getPageImageUrl(int pageNumber) {
    final formatted = pageNumber.toString().padLeft(3, '0');
    return 'https://islam-db.com';
  }

  void _showSurahIndex() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('فهرس السور', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _surahs.length,
                  itemBuilder: (context, index) {
                    final surah = _surahs[index];
                    return ListTile(
                      title: Text('سورة ${surah['name']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Text('صفحة ${surah['page']}'),
                      onTap: () {
                        Navigator.pop(context);
                        _pageController.jumpToPage(surah['page'] - 1);
