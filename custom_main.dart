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
                  'صدقة جارية على روح المغفور لهم بإذن الله:\n\nالحاج أحمد أبو عبده\nوالحاجة عز أحمد عبده\nوالحاجة حليمة حسن الكناني\n\nاللهم اغفر لهم وارحمهم واجعله في ميزان حسناتهم',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, height: 1.7, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF083D2E), padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12)),
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const Directionality(textDirection: TextDirection.rtl, child: HomeTabs()))),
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
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int idx = 0;
  Timer? timer;
  int dIdx = 0;
  final dhikr = [
    'سبحان الله وبحمده، سبحان الله العظيم',
    'الحمد لله رب العالمين حمداً كثيراً طيباً مباركاً فيه',
    'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',
    'الله أكبر كبيراً، والحمد لله كثيراً، وسبحان الله بكرة وأصيلاً',
    'أستغفر الله العظيم الذي لا إله إلا هو الحي القيوم وأتوب إليه',
    'اللهم صلِّ وسلم وبارك على نبينا محمد وعلى آله وصحبه أجمعين',
    'لا حول ولا قوة إلا بالله العلي العظيم'
  ];

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(minutes: 30), (t) {
      if (!mounted) return;
      dIdx = (dIdx + 1) % dhikr.length;
      showDialog(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: const Color(0xFFFFFDF7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFF0D5C46), width: 2)),
            title: const Row(children: [Icon(Icons.notifications_active, color: Color(0xFF0D5C46)), SizedBox(width: 8), Text('اذكر الله يذكرك 🌿', style: TextStyle(color: Color(0xFF0D5C46), fontWeight: FontWeight.bold))]),
            content: Text(dhikr[dIdx], style: const TextStyle(fontSize: 20, height: 1.6, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('تقبل الله', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0D5C46))))],
          ),
        ),
      );
    });
  }

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pages = [const QuranTab(), const AdhkarTab(), const PrayerTimesTab(), const AdhanTab()];
    return Scaffold(
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'الأذكار'),
          NavigationDestination(icon: Icon(Icons.access_time_filled), label: 'المواقيت'),
          NavigationDestination(icon: Icon(Icons.volume_up), label: 'الأذان'),
        ],
      ),
    );
  }
}
class QuranTab extends StatefulWidget {
  const QuranTab({super.key});
  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  List surahs = [];
  String reciter = 'ar.alafasy';
  final reciters = {
    'ar.alafasy': 'مشاري راشد العفاسي',
    'ar.abdulbasitmurattal': 'عبد الباسط عبد الصمد',
    'ar.husary': 'محمود خليل الحصري',
    'ar.minshawi': 'محمد صديق المنشاوي',
    'ar.mahermuaiqly': 'ماهر المعيقلي',
    'ar.sudais': 'عبد الرحمن السديس',
    'ar.shuraim': 'سعود الشريم',
    'ar.ahmedajamy': 'أحمد بن علي العجمي',
    'ar.hudhaify': 'علي الحذيفي',
    'ar.shaatree': 'أبو بكر الشاطري'
  };

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    final res = await http.get(Uri.https('api.alquran.cloud', '/v1/surah'));
    if (res.statusCode == 200 && mounted) setState(() => surahs = json.decode(res.body)['data']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المصحف الشريف بالتجويد'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFE8F3F0),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: DropdownButton<String>(
              isExpanded: true,
              value: reciter,
              items: reciters.entries.map((e) => DropdownMenuItem(value: e.key, child: Text('القارئ: ${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
              onChanged: (v) { if (v != null) setState(() => reciter = v); },
            ),
          ),
          Expanded(
            child: surahs.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    itemCount: surahs.length,
                    separatorBuilder: (c, i) => const Divider(height: 1),
                    itemBuilder: (c, i) {
                      final s = surahs[i];
                      return ListTile(
                        leading: CircleAvatar(backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white, child: Text('${s['number']}')),
                        title: Text(s['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        subtitle: Text('آياتها: ${s['numberOfAyahs']}'),
                        trailing: const Icon(Icons.menu_book, color: Color(0xFF0D5C46)),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => Directionality(textDirection: TextDirection.rtl, child: MushafPageView(num: s['number'], name: s['name'], reciter: reciter)))),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class MushafPageView extends StatefulWidget {
  final int num;
  final String name;
  final String reciter;
  const MushafPageView({super.key, required this.num, required this.name, required this.reciter});
  @override
  State<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<MushafPageView> {
  List ayahs = [];
  List audios = [];
  final player = AudioPlayer();
  int? playingIdx;

  @override
  void initState() { super.initState(); load(); }

  @override
  void dispose() { player.dispose(); super.dispose(); }

  Future<void> load() async {
    final t = await http.get(Uri.https('api.alquran.cloud', '/v1/surah/${widget.num}/quran-tajweed'));
    final a = await http.get(Uri.https('api.alquran.cloud', '/v1/surah/${widget.num}/${widget.reciter}'));
    if (t.statusCode == 200 && a.statusCode == 200 && mounted) {
      setState(() {
        ayahs = json.decode(t.body)['data']['ayahs'];
        audios = json.decode(a.body)['data']['ayahs'];
      });
    }
  }

  List<TextSpan> parseTajweed(String raw, bool isCurrent) {
    final List<TextSpan> spans = [];
    final exp = RegExp(r'\[([a-z]):?\d*\[([^\]]+)\]');
    int last = 0;
    for (final m in exp.allMatches(raw)) {
      if (m.start > last) spans.add(TextSpan(text: raw.substring(last, m.start)));
      final r = m.group(1);
      Color col = Colors.black87;
      if (r == 'g' || r == 'n') col = Colors.green.shade700;
      else if (r == 'q') col = Colors.blue.shade700;
      else if (r == 'm' || r == 'p' || r == 'o') col = Colors.red.shade700;
      else if (r == 'c' || r == 'f') col = Colors.orange.shade800;
      else if (r == 'h' || r == 'l') col = Colors.grey.shade500;
      spans.add(TextSpan(text: m.group(2), style: TextStyle(color: col, fontWeight: FontWeight.bold, backgroundColor: isCurrent ? Colors.amber.shade100 : null)));
      last = m.end;
    }
    if (last < raw.length) spans.add(TextSpan(text: raw.substring(last)));
    return spans;
  }

  Future<void> playFrom(int i) async {
    if (audios.isEmpty || i >= audios.length) {
      if (mounted) setState(() => playingIdx = null);
      return;
    }
    setState(() => playingIdx = i);
    await player.play(UrlSource(audios[i]['audio']));
    player.onPlayerComplete.first.then((v) {
      if (mounted && playingIdx != null) playFrom(i + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBE8),
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: const Color(0xFF0D5C46),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(playingIdx == null ? Icons.play_circle_fill : Icons.stop_circle),
            onPressed: () {
              if (playingIdx == null) { playFrom(0); }
              else { player.stop(); setState(() => playingIdx = null); }
            },
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            color: Colors.amber.shade50,
            child: Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
              Text('● غنة/إدغام', style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
              Text('● قلقلة', style: TextStyle(color: Colors.blue.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
              Text('● مدود', style: TextStyle(color: Colors.red.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
              Text('● إخفاء', style: TextStyle(color: Colors.orange.shade800, fontSize: 12, fontWeight: FontWeight.bold)),
            ]),
          ),
          Expanded(
            child: ayahs.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF5),
                        border: Border.all(color: const Color(0xFF0D5C46), width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: RichText(
                        textAlign: TextAlign.justify,
                        text: TextSpan(
                          style: const TextStyle(fontSize: 23, height: 2.0, color: Colors.black87),
                          children: [
                            for (int i = 0; i < ayahs.length; i++) ...[
                              ...parseTajweed(ayahs[i]['text'], playingIdx == i),
                              TextSpan(text: ' ﴿${ayahs[i]['numberInSurah']}﴾ ', style: const TextStyle(color: Color(0xFF0D5C46), fontWeight: FontWeight.bold)),
                            ]
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
class AdhkarTab extends StatefulWidget {
  const AdhkarTab({super.key});
  @override
  State<AdhkarTab> createState() => _AdhkarTabState();
}

class _AdhkarTabState extends State<AdhkarTab> {
  List categories = [];
  bool loading = true;

  @override
  void initState() { super.initState(); loadAdhkar(); }

  Future<void> loadAdhkar() async {
    try {
      final res = await http.get(Uri.https('https://githubusercontent.com', '/rn0x/Adhkar-json/main/adhkar.json'));
      if (res.statusCode == 200 && mounted) {
        setState(() { categories = json.decode(utf8.decode(res.bodyBytes)); loading = false; });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حصن المسلم والأذكار الكاملة'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: categories.length,
              itemBuilder: (c, i) {
                final cat = categories[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.auto_stories, color: Color(0xFF0D5C46)),
                    title: Text(cat['category'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => Directionality(textDirection: TextDirection.rtl, child: DhikrDetails(title: cat['category'], items: cat['array'])))),
                  ),
                );
              },
            ),
    );
  }
}

class DhikrDetails extends StatefulWidget {
  final String title;
  final List items;
  const DhikrDetails({super.key, required this.title, required this.items});
  @override
  State<DhikrDetails> createState() => _DhikrDetailsState();
}

class _DhikrDetailsState extends State<DhikrDetails> {
  late List counts;
  @override
  void initState() {
    super.initState();
    counts = widget.items.map((e) => int.tryParse(e['count'].toString()) ?? 1).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: widget.items.length,
        itemBuilder: (c, i) {
          final rem = counts[i];
          return Card(
            color: rem == 0 ? Colors.green.shade50 : Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () { if (rem > 0) setState(() => counts[i]--); },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(widget.items[i]['text'] ?? '', style: const TextStyle(fontSize: 19, height: 1.7), textAlign: TextAlign.justify),
                    const SizedBox(height: 10),
                    Chip(
                      backgroundColor: rem == 0 ? Colors.green : const Color(0xFF0D5C46),
                      label: Text(rem == 0 ? 'تم الذكر ✓' : 'التكرار: $rem (اضغط للعد)', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class PrayerTimesTab extends StatefulWidget {
  const PrayerTimesTab({super.key});
  @override
  State<PrayerTimesTab> createState() => _PrayerTimesTabState();
}

class _PrayerTimesTabState extends State<PrayerTimesTab> {
  Map? timings;
  String city = 'Cairo';
  String country = 'Egypt';

  @override
  void initState() { super.initState(); fetchTimes(); }

  Future<void> fetchTimes() async {
    final res = await http.get(Uri.https('https://aladhan.com', '/v1/timingsByCity', {'city': city, 'country': country, 'method': '5'}));
    if (res.statusCode == 200 && mounted) setState(() => timings = json.decode(res.body)['data']['timings']);
  }

  @override
  Widget build(BuildContext context) {
    final prayers = {'Fajr': 'الفجر', 'Sunrise': 'الشروق', 'Dhuhr': 'الظهر', 'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء'};
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: timings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: prayers.entries.map((e) => Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time, color: Color(0xFF0D5C46)),
                  title: Text(e.value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  trailing: Text(timings![e.key] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D5C46))),
                ),
              )).toList(),
            ),
    );
  }
}

class AdhanTab extends StatefulWidget {
  const AdhanTab({super.key});
  @override
  State<AdhanTab> createState() => _AdhanTabState();
}

class _AdhanTabState extends State<AdhanTab> {
  final player = AudioPlayer();
  int? playing;
  final paths = [
    '/audio/adhan/azan1.mp3',
    '/audio/adhan/azan2.mp3',
    '/audio/adhan/azan3.mp3',
    '/audio/adhan/azan6.mp3',
    '/audio/adhan/azan15.mp3',
    '/audio/adhan/azan16.mp3',
    '/audio/adhan/azan19.mp3',
    '/audio/adhan/azan20.mp3'
  ];
  final names = [
    'أذان الحرم المكي الشريف',
    'أذان المسجد النبوي الشريف',
    'أذان الشيخ مشاري راشد العفاسي',
    'أذان الشيخ عبد الباسط عبد الصمد',
    'أذان المسجد الأقصى المبارك',
    'أذان القاهرة',
    'أذان الشيخ ناصر القطامي',
    'أذان الشيخ محمد رفعت'
  ];

  @override
  void dispose() { player.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أصوات الأذان والمؤذنين'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: names.length,
        itemBuilder: (c, i) => Card(
          child: ListTile(
            leading: Icon(playing == i ? Icons.stop_circle : Icons.play_circle_fill, color: playing == i ? Colors.red : const Color(0xFF0D5C46), size: 36),
            title: Text(names[i], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            onTap: () async {
              if (playing == i) { await player.stop(); setState(() => playing = null); }
              else { await player.play(UrlSource(Uri.https('islamcan.com', paths[i]).toString())); setState(() => playing = i); }
            },
          ),
        ),
      ),
    );
  }
}
