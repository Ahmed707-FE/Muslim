import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'azkar_data.dart';

final FlutterLocalNotificationsPlugin notifPlugin = FlutterLocalNotificationsPlugin();
final AudioPlayer azanPlayer = AudioPlayer();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  await notifPlugin.initialize(const InitializationSettings(android: androidInit));
  await notifPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: MainScreen())));
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  Timer? _mainTimer;
  int _intervalMin = 15;
  bool _autoZikr = true;
  bool _autoAzan = true;
  int _lastMinuteChecked = -1;
  int _ticks = 0;

  final _shortZikr = [
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
  ];

  @override
  void initState() {
    super.initState();
    _mainTimer = Timer.periodic(const Duration(seconds: 15), (_) => _checkEvents());
  }

  void _checkEvents() {
    final now = DateTime.now();
    if (now.minute == _lastMinuteChecked) return;
    _lastMinuteChecked = now.minute;
    _ticks++;

    if (_autoAzan) {
      final t = PrayerTimes.today(Coordinates(25.2048, 55.2708), CalculationMethod.dubai.getParameters());
      final prayers = {'الفجر': t.fajr, 'الظهر': t.dhuhr, 'العصر': t.asr, 'المغرب': t.maghrib, 'العشاء': t.isha};
      prayers.forEach((name, time) {
        if (now.hour == time.hour && now.minute == time.minute) _triggerAzan(name);
      });
    }

    if (_autoZikr && _ticks % _intervalMin == 0) _sendZikrNotification();
  }

  Future<void> _triggerAzan(String prayerName) async {
    const details = NotificationDetails(android: AndroidNotificationDetails('azan_ch', 'الأذان', importance: Importance.max, priority: Priority.high));
    await notifPlugin.show(999, 'حان الآن موعد أذان $prayerName 🕌', 'الله أكبر، الله أكبر...', details);
    final azanUri = Uri.https('https://islamcan.com', '/audio/adhan/azan1.mp3').toString();
    await azanPlayer.play(UrlSource(azanUri));
  }

  Future<void> _sendZikrNotification() async {
    final text = _shortZikr[Random().nextInt(_shortZikr.length)];
    const details = NotificationDetails(android: AndroidNotificationDetails('zikr_ch', 'تذكير الأذكار', importance: Importance.high, priority: Priority.high));
    await notifPlugin.show(Random().nextInt(900), 'اذكر الله 🌿', text, details);
  }

  @override
  void dispose() {
    _mainTimer?.cancel();
    super.dispose();
  }

  void _showSettings() {
    showModalBottomSheet(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setModal) => Directionality(textDirection: TextDirection.rtl, child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('إعدادات الأذان والتذكير بالأذكار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
        SwitchListTile(title: const Text('تشغيل الأذان تلقائياً وقت الصلاة'), value: _autoAzan, onChanged: (v) { setState(() => _autoAzan = v); setModal(() {}); }),
        SwitchListTile(title: const Text('تفعيل إشعارات الأذكار التلقائية'), value: _autoZikr, onChanged: (v) { setState(() => _autoZikr = v); setModal(() {}); }),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [15, 30, 60].map((m) => ChoiceChip(label: Text('كل $m د'), selected: _intervalMin == m, onSelected: (_) { setState(() => _intervalMin = m); setModal(() {}); })).toList()),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          ElevatedButton.icon(onPressed: () => _triggerAzan('التجربة'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132)), icon: const Icon(Icons.volume_up, color: Colors.white), label: const Text('تجربة الأذان', style: TextStyle(color: Colors.white))),
          ElevatedButton.icon(onPressed: () => azanPlayer.stop(), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), icon: const Icon(Icons.stop, color: Colors.white), label: const Text('إيقاف الصوت', style: TextStyle(color: Colors.white))),
        ]),
      ]),
    ))));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [const QuranIndexPage(), const TajweedMushafPage(), const AzkarPage(), const TasbihPage(), const PrayerPage()];
    return Scaffold(
      appBar: AppBar(title: const Text('مسلم - رفيقك اليومي', style: TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), centerTitle: true, actions: [IconButton(icon: const Icon(Icons.notifications_active, color: Colors.white), onPressed: _showSettings)]),
      body: screens[_idx],
      bottomNavigationBar: NavigationBar(selectedIndex: _idx, onDestinationSelected: (v) => setState(() => _idx = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.menu_book), label: 'السور والصوت'),
        NavigationDestination(icon: Icon(Icons.palette), label: 'التجويد'),
        NavigationDestination(icon: Icon(Icons.wb_sunny), label: 'الأذكار'),
        NavigationDestination(icon: Icon(Icons.fingerprint), label: 'السبحة'),
        NavigationDestination(icon: Icon(Icons.mosque), label: 'المواقيت'),
      ]),
    );
  }
}

class TajweedMushafPage extends StatefulWidget {
  const TajweedMushafPage({super.key});
  @override
  State<TajweedMushafPage> createState() => _TajweedMushafPageState();
}

class _TajweedMushafPageState extends State<TajweedMushafPage> {
  int _page = 1;
  @override
  Widget build(BuildContext context) {
    final pStr = _page.toString().padLeft(3, '0');
    final imgUrl = Uri.https('www.mp3quran.net', '/api/quran_pages_tajweed/$pStr.jpg').toString();
    return Column(children: [
      Container(color: Colors.green.shade50, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: _page < 604 ? () => setState(() => _page++) : null),
        Text('مصحف التجويد - صفحة $_page / 604', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F5132))),
        IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: _page > 1 ? () => setState(() => _page--) : null),
      ])),
      Expanded(child: InteractiveViewer(child: Center(child: Image.network(imgUrl, loadingBuilder: (c, child, p) => p == null ? child : const CircularProgressIndicator(), errorBuilder: (c, e, s) => const Text('يرجى الاتصال بالإنترنت لعرض الصفحة'))))),
    ]);
  }
}

class QuranIndexPage extends StatefulWidget {
  const QuranIndexPage({super.key});
  @override
  State<QuranIndexPage> createState() => _QuranIndexPageState();
}

class _QuranIndexPageState extends State<QuranIndexPage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = List.generate(114, (i) => i + 1).where((n) => quran.getSurahNameArabic(n).contains(_q)).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.all(8), child: TextField(decoration: const InputDecoration(hintText: 'بحث عن سورة...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()), onChanged: (v) => setState(() => _q = v))),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        final s = list[i];
        return ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFF0F5132), child: Text('$s', style: const TextStyle(color: Colors.white))),
          title: Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          subtitle: Text('آياتها: ${quran.getVerseCount(s)} • للتلاوة والتفسير'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: SurahDetailPage(surah: s)))),
        );
      })),
    ]);
  }
}

class SurahDetailPage extends StatefulWidget {
  final int surah;
  const SurahDetailPage({super.key, required this.surah});
  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  String _reciter = 'ar.alafasy';
  final _reciters = {'ar.alafasy': 'مشاري العفاسي', 'ar.husary': 'محمود الحصري', 'ar.minshawi': 'محمد المنشاوي'};

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (_playing) {
      await _player.pause();
      setState(() => _playing = false);
    } else {
      final audioUri = Uri.https('cdn.islamic.network', '/quran/audio-surah/128/$_reciter/${widget.surah}.mp3').toString();
      await _player.play(UrlSource(audioUri));
      setState(() => _playing = true);
    }
  }

  Future<void> _showTafsir(int verse) async {
    showDialog(context: context, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final tafsirUri = Uri.https('api.alquran.cloud', '/v1/ayah/${widget.surah}:$verse/ar.muyassar');
