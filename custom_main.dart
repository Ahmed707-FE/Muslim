import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const MuslimApp());

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مسلم',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D5C46)), useMaterial3: true),
      home: const Directionality(textDirection: TextDirection.rtl, child: SplashScreen()),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF083D2E),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mosque, size: 70, color: Color(0xFFD4AF37)),
              const SizedBox(height: 12),
              const Text('تطبيق مُسلم', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFD4AF37))),
                child: const Text(
                  'صدقة جارية على روح المغفور لهم بإذن الله:\n\nالحاج أحمد أبو عبده\nوعز أحمد عبده\nوحليمة حسن الكناني\n\nاللهم اغفر لهم وارحمهم واجعله في ميزان حسناتهم',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, height: 1.7, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF083D2E), padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12)),
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Directionality(textDirection: TextDirection.rtl, child: HomeTabs()))),
                child: const Text('دخول التطبيق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});
  @override
  State createState() => _HomeTabsState();
}

class _HomeTabsState extends State {
  int _idx = 0;
  Timer? _timer;
  int _dIdx = 0;
  final _dhikr = List.of(['سبحان الله وبحمده', 'الحمد لله رب العالمين', 'لا إله إلا الله', 'الله أكبر كبيراً', 'أستغفر الله العظيم', 'اللهم صل على نبينا محمد']);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 30), (_) {
      if (!mounted) return;
      _dIdx = (_dIdx + 1) % _dhikr.length;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: const Color(0xFF0D5C46), content: Text('اذكر الله 🌿: ${_dhikr[_dIdx]}', style: const TextStyle(fontSize: 16))));
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pages = List.of([const QuranTab(), const AdhkarTab(), const AdhanTab()]);
    return Scaffold(
      body: pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'القرآن والتجويد'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'الأذكار والحصن'),
          NavigationDestination(icon: Icon(Icons.volume_up), label: 'الأذان'),
        ],
      ),
    );
  }
}

class QuranTab extends StatefulWidget {
  const QuranTab({super.key});
  @override
  State createState() => _QuranTabState();
}

class _QuranTabState extends State {
  List _surahs = List.empty();
  String _reciter = 'ar.alafasy';
  final _reciters = {'ar.alafasy': 'مشاري العفاسي', 'ar.abdulbasitmurattal': 'عبد الباسط', 'ar.husary': 'الحصري', 'ar.minshawi': 'المنشاوي', 'ar.mahermuaiqly': 'ماهر المعيقلي', 'ar.sudais': 'السديس'};

  @override
  void initState() { super.initState(); _load(); }

  Future _load() async {
    final res = await http.get(Uri.https('api.alquran.cloud', '/v1/surah'));
    if (res.statusCode == 200 && mounted) setState(() => _surahs = json.decode(res.body)['data']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('القرآن الكريم بالتجويد'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: DropdownButton(
              isExpanded: true,
              value: _reciter,
              items: _reciters.entries.map((e) => DropdownMenuItem(value: e.key, child: Text('القارئ: ${e.value}'))).toList(),
              onChanged: (v) { if (v != null) setState(() => _reciter = v.toString()); },
            ),
          ),
          Expanded(
            child: _surahs.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _surahs.length,
                    itemBuilder: (_, i) {
                      final s = _surahs[i];
                      return ListTile(
                        leading: CircleAvatar(backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white, child: Text('${s['number']}')),
                        title: Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: const Icon(Icons.play_arrow, color: Color(0xFF0D5C46)),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: SurahView(num: s['number'], name: s['name'], reciter: _reciter)))),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class SurahView extends StatefulWidget {
  final int num;
  final String name;
  final String reciter;
  const SurahView({super.key, required this.num, required this.name, required this.reciter});
  @override
  State createState() => _SurahViewState();
}

class _SurahViewState extends State {
  List _ayahs = List.empty();
  List _audios = List.empty();
  final _player = AudioPlayer();
  int? _playing;

  @override
  void initState() { super.initState(); _load(); }

  @override
  void dispose() { _player.dispose(); super.dispose(); }

  Future _load() async {
    final t = await http.get(Uri.https('api.alquran.cloud', '/v1/surah/${widget.num}/quran-tajweed'));
    final a = await http.get(Uri.https('api.alquran.cloud', '/v1/surah/${widget.num}/${widget.reciter}'));
    if (t.statusCode == 200 && a.statusCode == 200 && mounted) {
      setState(() {
        _ayahs = json.decode(t.body)['data']['ayahs'];
        _audios = json.decode(a.body)['data']['ayahs'];
      });
    }
  }

  String _cleanTajweed(String text) => text.replaceAll(RegExp(r'\[[a-z]:?\d*\['), '').replaceAll(']', '');

  Future _play(int i) async {
    if (_audios.isEmpty) return;
    setState(() => _playing = i);
    await _player.play(UrlSource(_audios[i]['audio']));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: _ayahs.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _ayahs.length,
              itemBuilder: (_, i) => Card(
                color: _playing == i ? const Color(0xFFE8F3F0) : Colors.white,
                child: ListTile(
                  title: Text('${_cleanTajweed(_ayahs[i]['text'])} ﴿${_ayahs[i]['numberInSurah']}﴾', style: const TextStyle(fontSize: 20, height: 1.8)),
                  trailing: IconButton(icon: Icon(_playing == i ? Icons.volume_up : Icons.play_arrow, color: const Color(0xFF0D5C46)), onPressed: () => _play(i)),
                ),
              ),
            ),
    );
  }
}

class AdhkarTab extends StatelessWidget {
  const AdhkarTab({super.key});
  @override
  Widget build(BuildContext context) {
    final list = List.of([
      'أذكار الصباح: أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَـهَ إِلاَّ اللهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.',
      'أذكار الصباح: بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ (3 مرات).',
      'أذكار المساء: أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَـهَ إِلاَّ اللهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.',
      'أذكار المساء: أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ (3 مرات).',
      'أذكار بعد الصلاة: أَسْتَغْفِرُ اللَّهَ (ثلاثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ، وَمِنْكَ السَّلاَمُ، تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ.',
      'أذكار النوم: بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا.',
      'حصن المسلم (الخروج): بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.',
      'حصن المسلم (الهم): اللَّهُمَّ إِنِّي عَبْدُكَ ابْنُ عَبْدِكَ ابْنُ أَمَتِكَ نَاصِيَتِي بِيَدِكَ، مَاضٍ فِيَّ حُكْمُكَ.',
    ]);
    return Scaffold(
