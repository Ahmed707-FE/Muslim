import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MuslimApp());
}

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مسلم',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF145338),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145338)),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    QuranPage(),
    AdhkarPage(),
    TasbihPage(),
    PrayerTimesPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF145338),
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'المصحف'),
          BottomNavigationBarItem(icon: Icon(Icons.wb_sunny), label: 'الأذكار'),
          BottomNavigationBarItem(icon: Icon(Icons.fingerprint), label: 'السبحة'),
          BottomNavigationBarItem(icon: Icon(Icons.access_time_filled), label: 'الصلاة والقبلة'),
        ],
      ),
    );
  }
}

// ==================== 1. صفحة المصحف بالتجويد والصوت ====================
class QuranPage extends StatefulWidget {
  const QuranPage({super.key});
  @override
  State<QuranPage> createState() => QuranPageState();
}

class QuranPageState extends State<QuranPage> {
  final PageController ctrl = PageController();
  final AudioPlayer _player = AudioPlayer();
  int page = 1;
  bool isPlaying = false;

  final List<Map<String, dynamic>> surahs = [
    {'n': 'الفاتحة', 'p': 1}, {'n': 'البقرة', 'p': 2}, {'n': 'آل عمران', 'p': 50},
    {'n': 'النساء', 'p': 77}, {'n': 'المائدة', 'p': 106}, {'n': 'الأنعام', 'p': 128},
    {'n': 'الأعراف', 'p': 151}, {'n': 'الأنفال', 'p': 177}, {'n': 'التوبة', 'p': 187},
    {'n': 'يونس', 'p': 208}, {'n': 'هود', 'p': 221}, {'n': 'يوسف', 'p': 235},
    {'n': 'الرعد', 'p': 249}, {'n': 'إبراهيم', 'p': 255}, {'n': 'الحجر', 'p': 262},
    {'n': 'النحل', 'p': 267}, {'n': 'الإسراء', 'p': 282}, {'n': 'الكهف', 'p': 293},
    {'n': 'مريم', 'p': 305}, {'n': 'طه', 'p': 312}, {'n': 'الأنبياء', 'p': 322},
    {'n': 'الحج', 'p': 332}, {'n': 'المؤمنون', 'p': 342}, {'n': 'النور', 'p': 350},
    {'n': 'الفرقان', 'p': 359}, {'n': 'الشعراء', 'p': 367}, {'n': 'النمل', 'p': 377},
    {'n': 'القصص', 'p': 385}, {'n': 'العنكبوت', 'p': 396}, {'n': 'الروم', 'p': 404},
    {'n': 'لقمان', 'p': 411}, {'n': 'السجدة', 'p': 415}, {'n': 'الأحزاب', 'p': 418},
    {'n': 'سبأ', 'p': 428}, {'n': 'فاطر', 'p': 434}, {'n': 'يس', 'p': 440},
    {'n': 'الصافات', 'p': 446}, {'n': 'ص', 'p': 453}, {'n': 'الزمر', 'p': 458},
    {'n': 'غافر', 'p': 467}, {'n': 'فصلت', 'p': 477}, {'n': 'الشورى', 'p': 483},
    {'n': 'الزخرف', 'p': 489}, {'n': 'الدخان', 'p': 496}, {'n': 'الجاثية', 'p': 499},
    {'n': 'الأحقاف', 'p': 502}, {'n': 'محمد', 'p': 507}, {'n': 'الفتح', 'p': 511},
    {'n': 'الحجرات', 'p': 515}, {'n': 'ق', 'p': 518}, {'n': 'الذاريات', 'p': 520},
    {'n': 'الطور', 'p': 523}, {'n': 'النجم', 'p': 526}, {'n': 'القمر', 'p': 528},
    {'n': 'الرحمن', 'p': 531}, {'n': 'الواقعة', 'p': 534}, {'n': 'الحديد', 'p': 537},
    {'n': 'المجادلة', 'p': 542}, {'n': 'الحشر', 'p': 545}, {'n': 'الممتحنة', 'p': 549},
    {'n': 'الصف', 'p': 551}, {'n': 'الجمعة', 'p': 553}, {'n': 'المنافقون', 'p': 554},
    {'n': 'التغابن', 'p': 556}, {'n': 'الطلاق', 'p': 558}, {'n': 'التحريم', 'p': 560},
    {'n': 'الملك', 'p': 562}, {'n': 'القلم', 'p': 564}, {'n': 'الحاقة', 'p': 566},
    {'n': 'المعارج', 'p': 568}, {'n': 'نوح', 'p': 570}, {'n': 'الجن', 'p': 572},
    {'n': 'المزمل', 'p': 574}, {'n': 'المدثر', 'p': 575}, {'n': 'القيامة', 'p': 577},
    {'n': 'الإنسان', 'p': 578}, {'n': 'المرسلات', 'p': 580}, {'n': 'النبأ', 'p': 582},
    {'n': 'النازعات', 'p': 583}, {'n': 'عبس', 'p': 585}, {'n': 'التكوير', 'p': 586},
    {'n': 'الانفطار', 'p': 587}, {'n': 'المطففين', 'p': 587}, {'n': 'الانشقاق', 'p': 589},
    {'n': 'البروج', 'p': 590}, {'n': 'الطارق', 'p': 591}, {'n': 'الأعلى', 'p': 591},
    {'n': 'الغاشية', 'p': 592}, {'n': 'الفجر', 'p': 593}, {'n': 'البلد', 'p': 594},
    {'n': 'الشمس', 'p': 595}, {'n': 'الليل', 'p': 595}, {'n': 'الضحى', 'p': 596},
    {'n': 'الشرح', 'p': 596}, {'n': 'التين', 'p': 597}, {'n': 'العلق', 'p': 597},
    {'n': 'القدر', 'p': 598}, {'n': 'البينة', 'p': 598}, {'n': 'الزلزلة', 'p': 599},
    {'n': 'العاديات', 'p': 599}, {'n': 'القارعة', 'p': 600}, {'n': 'التكاثر', 'p': 600},
    {'n': 'العصر', 'p': 601}, {'n': 'الهمزة', 'p': 601}, {'n': 'الفيل', 'p': 601},
    {'n': 'قريش', 'p': 602}, {'n': 'الماعون', 'p': 602}, {'n': 'الكوثر', 'p': 602},
    {'n': 'الكافرون', 'p': 603}, {'n': 'النصر', 'p': 603}, {'n': 'المسد', 'p': 603},
    {'n': 'الإخلاص', 'p': 604}, {'n': 'الفلق', 'p': 604}, {'n': 'الناس', 'p': 604},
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
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => isPlaying = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (isPlaying) {
      await _player.pause();
      setState(() => isPlaying = false);
    } else {
      final pStr = page.toString().padLeft(3, '0');
      await _player.play(UrlSource('https://mp3quran.net'));
      setState(() => isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF145338),
        foregroundColor: Colors.white,
        title: Text('المصحف بالتجويد (ص $page)'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, size: 30),
          onPressed: _toggleAudio,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.volunteer_activism, color: Color(0xFFD4AF37)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) => const Directionality(
                  textDirection: TextDirection.rtl,
                  child: SadaqaScreen(),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (ctx) => Directionality(
                textDirection: TextDirection.rtl,
                child: ListView.separated(
                  itemCount: surahs.length,
                  separatorBuilder: (c, i) => const Divider(height: 1),
                  itemBuilder: (c, i) {
                    final s = surahs[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF145338),
                        foregroundColor: Colors.white,
                        child: Text('${i + 1}', style: const TextStyle(fontSize: 12)),
                      ),
                      title: Text('سورة ${s['n']}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Text('ص ${s['p']}'),
                      onTap: () {
                        Navigator.pop(ctx);
                        ctrl.jumpToPage((s['p'] as int) - 1);
                      },
                    );
                  },
                ),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            color: const Color(0xFFE8F1ED),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('● غنة', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● مد لازم', style: TextStyle(color: Color(0xFF8B0000), fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● مد فرعي', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● قلقلة', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● إدغام/إخفاء', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: ctrl,
              itemCount: 604,
              onPageChanged: (i) {
                if (isPlaying) {
                  _player.stop();
                  setState(() => isPlaying = false);
                }
