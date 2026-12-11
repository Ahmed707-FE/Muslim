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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              const Icon(Icons.mosque, size: 60, color: Color(0xFFD4AF37)),
              const SizedBox(height: 8),
              const Text('تطبيق مُسلم', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                ),
                child: const Column(
                  children: [
                    Text(
                      'صدقة جارية على روح المغفور لهم بإذن الله:',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: Color(0xFFD4AF37), fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'الحاج أحمد أبو عبده\nالأستاذ عماد السلسيلي\nالحاجة عز أحمد عبده\nالحاجة حليمة حسن الكناني',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, height: 1.7, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Divider(color: Color(0xFFD4AF37), height: 28, thickness: 1),
                    Text(
                      '«اللَّهُمَّ اغْفِرْ لَهُمْ وَارْحَمْهُمْ، وَعَافِهِمْ وَاعْفُ عَنْهُمْ، وَأَكْرِمْ نُزُلَهُمْ، وَوَسِّعْ مُدْخَلَهُمْ، وَاغْسِلْهُمْ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِمْ مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الأَبْيَضُ مِنَ الدَّنَسِ، وَأَبْدِلْهُمْ دَاراً خَيْراً مِنْ دَارِهِمْ، وَأَهْلاً خَيْراً مِنْ أَهْلِهِمْ، وَأَدْخِلْهُمُ الْجَنَّةَ، وَأَعِذْهُمْ مِنْ عَذَابِ الْقَبْرِ وَعَذَابِ النَّارِ، اللَّهُمَّ اجْعَلْ هَذَا الْعَمَلَ فِي مِيزَانِ حَسَنَاتِهِمْ يَا أَرْحَمَ الرَّاحِمِينَ»',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, height: 1.8, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF083D2E),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const Directionality(textDirection: TextDirection.rtl, child: HomeTabs()))),
                child: const Text('آمين - دخول التطبيق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

  void showDhikrPopup() {
    if (!mounted) return;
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
    dIdx = (dIdx + 1) % dhikr.length;
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), showDhikrPopup);
    timer = Timer.periodic(const Duration(minutes: 30), (t) => showDhikrPopup());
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

  final List<int> surahStartPages = [
    1, 2, 50, 77, 106, 128, 151, 177, 187, 208, 221, 235, 249, 255, 262, 267, 282, 293, 305, 312,
    322, 332, 342, 350, 359, 367, 377, 385, 396, 404, 411, 415, 418, 428, 434, 440, 446, 453, 458, 467,
    477, 483, 489, 496, 499, 502, 507, 511, 515, 518, 520, 523, 526, 528, 531, 534, 537, 542, 545, 549,
    551, 553, 554, 556, 558, 560, 562, 564, 566, 568, 570, 572, 574, 575, 577, 578, 580, 582, 583, 585,
    586, 587, 587, 589, 590, 591, 591, 592, 593, 594, 595, 595, 596, 596, 597, 597, 598, 598, 599, 599,
    600, 600, 601, 601, 601, 602, 602, 602, 603, 603, 603, 604, 604, 604
  ];

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    final res = await http.get(Uri.https('api.alquran.cloud', '/v1/surah'));
    if (res.statusCode == 200 && mounted) setState(() => surahs = json.decode(res.body)['data']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المصحف المجود الملون'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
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
                      final startPage = surahStartPages[i];
                      return ListTile(
                        leading: CircleAvatar(backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white, child: Text('${s['number']}')),
                        title: Text(s['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        subtitle: Text('صفحة: $startPage | آياتها: ${s['numberOfAyahs']}'),
                        trailing: const Icon(Icons.auto_stories, color: Color(0xFF0D5C46)),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => Directionality(textDirection: TextDirection.rtl, child: TajweedMushafViewer(initialPage: startPage, surahNum: s['number'], surahName: s['name'], reciter: reciter)))),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class TajweedMushafViewer extends StatefulWidget {
  final int initialPage;
  final int surahNum;
  final String surahName;
  final String reciter;
  const TajweedMushafViewer({super.key, required this.initialPage, required this.surahNum, required this.surahName, required this.reciter});
  @override
  State<TajweedMushafViewer> createState() => _TajweedMushafViewerState();
}

class _TajweedMushafViewerState extends State<TajweedMushafViewer> {
  late PageController _pageController;
  late int currentPage;
  final player = AudioPlayer();
  bool isPlaying = false;
  List audios = [];
  int audioIndex = 0;

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage - 1);
    loadAudio();
  }

  @override
  void dispose() {
    player.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> loadAudio() async {
    final res = await http.get(Uri.https('api.alquran.cloud', '/v1/surah/${widget.surahNum}/${widget.reciter}'));
    if (res.statusCode == 200 && mounted) {
      setState(() => audios = json.decode(res.body)['data']['ayahs']);
    }
  }

  Future<void> togglePlay() async {
    if (isPlaying) {
      await player.stop();
      setState(() => isPlaying = false);
    } else if (audios.isNotEmpty) {
      setState(() => isPlaying = true);
      playTrack(audioIndex);
    }
  }

  Future<void> playTrack(int idx) async {
    if (!isPlaying || idx >= audios.length) {
      if (mounted) setState(() => isPlaying = false);
      return;
    }
    audioIndex = idx;
    await player.play(UrlSource(audios[idx]['audio']));
    player.onPlayerComplete.first.then((v) {
      if (mounted && isPlaying) playTrack(idx + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8E4),
      appBar: AppBar(
        title: Text('${widget.surahName} (ص $currentPage)'),
        backgroundColor: const Color(0xFF0D5C46),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(isPlaying ? Icons.stop_circle : Icons.play_circle_fill, size: 30),
            onPressed: togglePlay,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            color: const Color(0xFFE8F3F0),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('● غنة/إدغام', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● مدود', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● قلقلة', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
                Text('● تفخيم', style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: 604,
              onPageChanged: (p) => setState(() => currentPage = p + 1),
              itemBuilder: (context, index) {
                final pageNum = (index + 1).toString().padLeft(3, '0');
                final imgUrl = 'https://mp3quran.net';
                return InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 3.0,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF0D5C46), width: 3),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Image.network(
                        imgUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (c, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator()),
                        errorBuilder: (c, e, s) => const Center(child: Text('تأكد من الاتصال بالإنترنت لتحميل صفحة المصحف')),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            color: const Color(0xFF0D5C46),
            child: const Center(
              child: Text('اسحب لليمين أو اليسار لتقليب صفحات المصحف المجود', style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

class AdhkarTab extends StatelessWidget {
  const AdhkarTab({super.key});

  static final Map<String, List<Map<String, dynamic>>> data = {
    'أذكار الصباح كاملة': [
      {'t': 'آية الكرسي: اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.', 'c': 1},
      {'t': 'قراءة سورة الإخلاص (قُلْ هُوَ اللَّهُ أَحَدٌ...) ثلاث مرات.', 'c': 3},
      {'t': 'قراءة سورة الفلق (قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ...) ثلاث مرات.', 'c': 3},
      {'t': 'قراءة سورة الناس (قُلْ أَعُوذُ بِرَبِّ النَّاسِ...) ثلاث مرات.', 'c': 3},
      {'t': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَـهَ إِلاَّ اللهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ.', 'c': 1},
      {'t': 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ.', 'c': 1},
      {'t': 'سيد الاستغفار: اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لا يَغْفِرُ الذُّنُوبَ إِلا أَنْتَ.', 'c': 1},
      {'t': 'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّداً عَبْدُكَ وَرَسُولُكَ.', 'c': 4},
      {'t': 'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ.', 'c': 1},
      {'t': 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.', 'c': 3},
      {'t': 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.', 'c': 7},
      {'t': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'c': 3},
      {'t': 'رَضِيتُ بِاللَّهِ رَبَّاً، وَبِالْإِسْلَامِ دِيناً، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيّاً.', 'c': 3},
      {'t': 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.', 'c': 1},
      {'t': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.', 'c': 3},
      {'t': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْماً نَافِعاً، وَرِزْقاً طَيِّباً، وَعَمَلاً مُتَقَبَّلاً.', 'c': 1},
      {'t': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.', 'c': 100},
      {'t': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ.', 'c': 100},
    ],
    'أذكار المساء كاملة': [
      {'t': 'آية الكرسي وسورة الإخلاص والفلق والناس ثلاث مرات.', 'c': 3},
      {'t': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَـهَ إِلاَّ اللهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا.', 'c': 1},
      {'t': 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.', 'c': 1},
      {'t': 'سيد الاستغفار: اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لا يَغْفِرُ الذُّنُوبَ إِلا أَنْتَ.', 'c': 1},
      {'t': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 'c': 3},
      {'t': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'c': 3},
      {'t': 'حَسْبِيَ اللَّهُ لا إِلَـهَ إِلاَّ هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.', 'c': 7},
      {'t': 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لاَ إِلَهَ إِلاَّ أَنْتَ.', 'c': 3},
      {'t': 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.', 'c': 10},
    ],
    'أذكار بعد الصلاة المفروضة': [
      {'t': 'أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ، وَمِنْكَ السَّلاَمُ، تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ.', 'c': 1},
      {'t': 'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لاَ مَانِعَ لِمَا أَعْطَيْتَ، وَلاَ مُعْطِيَ لِمَا مَنَعْتَ، وَلاَ يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ.', 'c': 1},
      {'t': 'سُبْحَانَ اللَّهِ (33) - الْحَمْدُ لِلَّهِ (33) - اللَّهُ أَكْبَرُ (33) وتمام المائة: لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', 'c': 1},
      {'t': 'قراءة آية الكرسي والمعوذات بعد كل صلاة.', 'c': 1},
    ],
    'أذكار النوم والاستيقاظ': [
      {'t': 'بِاسْمِكَ رَبِّـي وَضَعْـتُ جَنْـبي، وَبِكَ أَرْفَعُـهُ، فَإِن أَمْسَـكْتَ نَفْسـي فارْحَـمْها، وَإِنْ أَرْسَلْتَـها فاحْفَظْـها بِمـا تَحْفَـظُ بِه عِبـادَكَ الصّـالِحـين.', 'c': 1},
      {'t': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.', 'c': 3},
      {'t': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.', 'c': 1},
      {'t': 'سُبْحَانَ اللَّهِ (33) - الْحَمْدُ لِلَّهِ (33) - اللَّهُ أَكْبَرُ (34).', 'c': 1},
      {'t': 'عند الاستيقاظ: الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.', 'c': 1},
    ],
    'حصن المسلم (أدعية وأذكار شاملة)': [
      {'t': 'الخروج من المنزل: بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.', 'c': 1},
      {'t': 'دخول المنزل: بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى رَبِّنَا تَوَكَّلْنَا.', 'c': 1},
      {'t': 'الهم والحزن: اللَّهُمَّ إِنِّي عَبْدُكَ ابْنُ عَبْدِكَ ابْنُ أَمَتِكَ نَاصِيَتِي بِيَدِكَ، مَاضٍ فِيَّ حُكْمُكَ، عَدْلٌ فِيَّ قَضَاؤُكَ.', 'c': 1},
      {'t': 'دعاء الكرب: لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ.', 'c': 1},
      {'t': 'دعاء السفر: اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ.', 'c': 1},
      {'t': 'دعاء المريض: أَذْهِبِ الْبَأْسَ رَبَّ النَّاسِ، اشْفِ وَأَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَماً.', 'c': 3},
      {'t': 'دعاء الاستخارة: اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ، وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ، وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ...', 'c': 1},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final cats = data.keys.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('حصن المسلم والأذكار'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: cats.length,
        itemBuilder: (c, i) => Card(
          child: ListTile(
            leading: const Icon(Icons.auto_stories, color: Color(0xFF0D5C46)),
            title: Text(cats[i], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => Directionality(textDirection: TextDirection.rtl, child: DhikrDetails(title: cats[i], items: data[cats[i]]!)))),
          ),
        ),
      ),
    );
  }
}

class DhikrDetails extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> items;
  const DhikrDetails({super.key, required this.title, required this.items});
  @override
  State<DhikrDetails> createState() => _DhikrDetailsState();
}

class _DhikrDetailsState extends State<DhikrDetails> {
  late List<int> counts;
  @override
  void initState() {
    super.initState();
    counts = widget.items.map((e) => e['c'] as int).toList();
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
                    Text(widget.items[i]['t'], style: const TextStyle(fontSize: 19, height: 1.7), textAlign: TextAlign.justify),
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
  String selectedCity = 'Dubai';
  final cities = {'Dubai': 'دبي - الإمارات', 'Abu Dhabi': 'أبوظبي - الإمارات', 'Cairo': 'القاهرة - مصر', 'Makkah': 'مكة المكرمة', 'Madinah': 'المدينة المنورة', 'Riyadh': 'الرياض - السعودية'};
  final countries = {'Dubai': 'United Arab Emirates', 'Abu Dhabi': 'United Arab Emirates', 'Cairo': 'Egypt', 'Makkah': 'Saudi Arabia', 'Madinah': 'Saudi Arabia', 'Riyadh': 'Saudi Arabia'};

  @override
  void initState() { super.initState(); fetchTimes(); }

  Future<void> fetchTimes() async {
    setState(() => timings = null);
    final uri = Uri.parse('https://aladhan.com{countries[selectedCity]}&method=8');
    final res = await http.get(uri);
    if (res.statusCode == 200 && mounted) setState(() => timings = json.decode(res.body)['data']['timings']);
  }

  @override
  Widget build(BuildContext context) {
    final prayers = {'Fajr': 'الفجر', 'Sunrise': 'الشروق', 'Dhuhr': 'الظهر', 'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء'};
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة'), backgroundColor: const Color(0xFF0D5C46), foregroundColor: Colors.white),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFE8F3F0),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedCity,
              items: cities.entries.map((e) => DropdownMenuItem(value: e.key, child: Text('المدينة: ${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
              onChanged: (v) { if (v != null) { setState(() => selectedCity = v); fetchTimes(); } },
            ),
          ),
          Expanded(
            child: timings == null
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
          ),
        ],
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
  final paths = ['/audio/adhan/azan1.mp3', '/audio/adhan/azan2.mp3', '/audio/adhan/azan3.mp3', '/audio/adhan/azan6.mp3', '/audio/adhan/azan15.mp3', '/audio/adhan/azan16.mp3', '/audio/adhan/azan19.mp3', '/audio/adhan/azan20.mp3'];
  final names = ['أذان الحرم المكي الشريف', 'أذان المسجد النبوي الشريف', 'أذان الشيخ مشاري راشد العفاسي', 'أذان الشيخ عبد الباسط عبد الصمد', 'أذان المسجد الأقصى المبارك', 'أذان القاهرة', 'أذان الشيخ ناصر القطامي', 'أذان الشيخ محمد رفعت'];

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

