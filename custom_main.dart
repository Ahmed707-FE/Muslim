import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'extra_pages.dart';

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
  Timer? _timer;
  int _intervalMin = 60;
  bool _autoZikr = true;
  bool _autoAzan = true;
  int _lastMin = -1;
  int _ticks = 0;
  Coordinates _coords = Coordinates(25.2048, 55.2708);
  String _locStatus = 'جاري تحديد موقعك بالـ GPS...';

  final _shortZikr = [
    'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
  ];

  @override
  void initState() {
    super.initState();
    _detectGps();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _checkEvents());
  }

  Future<void> _detectGps() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
        setState(() { _coords = Coordinates(pos.latitude, pos.longitude); _locStatus = 'محدث تلقائياً حسب موقعك (GPS) ✔'; });
      } else {
        setState(() => _locStatus = 'يرجى تفعيل إذن الموقع لحساب مواقيت مدينتك');
      }
    } catch (_) {
      setState(() => _locStatus = 'تم استخدام التوقيت الافتراضي');
    }
  }

  void _checkEvents() {
    final now = DateTime.now();
    if (now.minute == _lastMin) return;
    _lastMin = now.minute;
    _ticks++;
    if (_autoAzan) {
      final t = PrayerTimes.today(_coords, CalculationMethod.muslim_world_league.getParameters());
      final p = {'الفجر': t.fajr, 'الظهر': t.dhuhr, 'العصر': t.asr, 'المغرب': t.maghrib, 'العشاء': t.isha};
      p.forEach((k, v) { if (now.hour == v.hour && now.minute == v.minute) _triggerAzan(k); });
    }
    if (_autoZikr && _ticks % _intervalMin == 0) _sendZikr();
  }

  Future<void> _triggerAzan(String name) async {
    const d = NotificationDetails(android: AndroidNotificationDetails('azan_ch', 'الأذان', importance: Importance.max, priority: Priority.high));
    await notifPlugin.show(999, 'حان الآن موعد أذان $name 🕌', 'الله أكبر، الله أكبر...', d);
    await azanPlayer.play(UrlSource(Uri.https('https://islamcan.com', '/audio/adhan/azan1.mp3').toString()));
  }

  Future<void> _sendZikr() async {
    final txt = _shortZikr[Random().nextInt(_shortZikr.length)];
    const d = NotificationDetails(android: AndroidNotificationDetails('zikr_ch', 'تذكير الأذكار', importance: Importance.high, priority: Priority.high));
    await notifPlugin.show(Random().nextInt(900), 'اذكر الله 🌿', txt, d);
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  void _openSettings() {
    showModalBottomSheet(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setM) => Directionality(textDirection: TextDirection.rtl, child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('إعدادات الأذان وإشعارات الأذكار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
      SwitchListTile(title: const Text('تشغيل الأذان تلقائياً وقت الصلاة'), value: _autoAzan, onChanged: (v) { setState(() => _autoAzan = v); setM(() {}); }),
      SwitchListTile(title: const Text('إشعارات الأذكار التلقائية'), value: _autoZikr, onChanged: (v) { setState(() => _autoZikr = v); setM(() {}); }),
      Wrap(spacing: 8, children: [30, 60, 120, 180].map((m) => ChoiceChip(label: Text(m == 30 ? '30 د' : '${m ~/ 60} س'), selected: _intervalMin == m, onSelected: (_) { setState(() => _intervalMin = m); setM(() {}); })).toList()),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        ElevatedButton(onPressed: () => _triggerAzan('التجربة'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132)), child: const Text('تجربة الأذان', style: TextStyle(color: Colors.white))),
        ElevatedButton(onPressed: _sendZikr, style: ElevatedButton.styleFrom(backgroundColor: Colors.teal), child: const Text('تجربة ذكر', style: TextStyle(color: Colors.white))),
      ]),
    ])))));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [const QuranIndexPage(), const TajweedMushafPage(), const AzkarPage(), const TasbihPage(), PrayerPage(coords: _coords, status: _locStatus, onRefresh: _detectGps, player: azanPlayer)];
    return Scaffold(
      appBar: AppBar(title: const Text('مسلم - رفيقك اليومي', style: TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), centerTitle: true, actions: [IconButton(icon: const Icon(Icons.notifications_active, color: Colors.white), onPressed: _openSettings)]),
      body: screens[_idx],
      bottomNavigationBar: NavigationBar(selectedIndex: _idx, onDestinationSelected: (v) => setState(() => _idx = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.menu_book), label: 'السور'),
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
  int _p = 1;
  @override
  Widget build(BuildContext context) {
    final url = Uri.https('www.mp3quran.net', '/api/quran_pages_tajweed/${_p.toString().padLeft(3, '0')}.jpg').toString();
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: _p < 604 ? () => setState(() => _p++) : null),
        Text('مصحف التجويد - $_p / 604', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
        IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: _p > 1 ? () => setState(() => _p--) : null),
      ]),
      Expanded(child: InteractiveViewer(child: Center(child: Image.network(url, errorBuilder: (c, e, s) => const Text('يرجى الاتصال بالإنترنت'))))),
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
      Padding(padding: const EdgeInsets.all(8), child: TextField(decoration: const InputDecoration(hintText: 'بحث عن سورة...', prefixIcon: Icon(Icons.search)), onChanged: (v) => setState(() => _q = v))),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        final s = list[i];
        return ListTile(title: Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('آياتها: ${quran.getVerseCount(s)}'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: SurahDetailPage(surah: s)))));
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
  final _player = AudioPlayer();
  bool _play = false;
  String _rec = 'ar.alafasy';
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  Future<void> _toggle() async {
    if (_play) { await _player.pause(); setState(() => _play = false); }
    else { await _player.play(UrlSource(Uri.https('cdn.islamic.network', '/quran/audio-surah/128/$_rec/${widget.surah}.mp3').toString())); setState(() => _play = true); }
  }
  Future<void> _tafsir(int v) async {
    final res = await http.get(Uri.https('api.alquran.cloud', '/v1/ayah/${widget.surah}:$v/ar.muyassar'));
    if (!mounted) return;
    showModalBottomSheet(context: context, builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Padding(padding: const EdgeInsets.all(20), child: SingleChildScrollView(child: Text(jsonDecode(res.body)['data']['text'], style: const TextStyle(fontSize: 18))))));
  }
  @override
  Widget build(BuildContext context) {
