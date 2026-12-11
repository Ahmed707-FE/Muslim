import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: Home()),
    ));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool reminderOn = true;
  Timer? _timer;
  int dhikrIndex = 0;

  final List<String> reminders = [
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
  ];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (reminderOn) {
      _timer = Timer.periodic(const Duration(minutes: 30), (_) {
        if (!mounted) return;
        setState(() => dhikrIndex = (dhikrIndex + 1) % reminders.length);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.teal.shade800,
            duration: const Duration(seconds: 8),
            content: Text('تذكير كل نصف ساعة 🌿: ${reminders[dhikrIndex]}', style: const TextStyle(fontSize: 16)),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق المسلم الشامل'), backgroundColor: Colors.teal),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.teal.shade800, Colors.teal.shade600]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 3))],
            ),
            child: const Column(
              children: [
                Text(
                  'صدقة جارية عن روح المغفور لهم',
                  style: TextStyle(color: Colors.amberAccent, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'الحاج احمد ابو عبده\nالحاجه عز احمد عبده\nالحاجه حليمه حسن الكناني',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                Text(
                  'نسألكم الدعاء لهم بالرحمة والمغفرة والفردوس الأعلى',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          SwitchListTile(
            dense: true,
            title: const Text('تذكير بالذكر كل نصف ساعة', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(reminders[dhikrIndex], maxLines: 1, overflow: TextOverflow.ellipsis),
            value: reminderOn,
            activeColor: Colors.teal,
            onChanged: (v) {
              setState(() => reminderOn = v);
              _startTimer();
            },
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _btn(context, 'القرآن بالتجويد', Icons.menu_book, const Surahs(mode: 0)),
                _btn(context, 'تلاوات المقرئين', Icons.headphones, const Surahs(mode: 1)),
                _btn(context, 'حصن المسلم الكامل', Icons.favorite, const FullAdhkarCats()),
                _btn(context, 'أصوات الأذان', Icons.mosque, const Adhan()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(BuildContext c, String t, IconData i, Widget p) => Card(
        elevation: 3,
        child: InkWell(
          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: p))),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(i, size: 42, color: Colors.teal),
              const SizedBox(height: 10),
              Text(t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      );
}

const surahNames = ['الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس','هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه','الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم','لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر','فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق','الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة','الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج','نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس','التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد','الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات','القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر','المسد','الإخلاص','الفلق','الناس'];

class Surahs extends StatelessWidget {
  final int mode;
  const Surahs({super.key, required this.mode});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(mode == 1 ? 'اختر السورة للاستماع' : 'المصحف المجود'), backgroundColor: Colors.teal),
    body: ListView.builder(itemCount: surahNames.length, itemBuilder: (_, i) => ListTile(
      leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('${i + 1}', style: const TextStyle(color: Colors.white))),
      title: Text('سورة ${surahNames[i]}', style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: mode == 1 ? Reciters(i + 1, surahNames[i]) : TajweedPage(i + 1, surahNames[i])))),
    )),
  );
}
class TajweedPage extends StatefulWidget {
  final int id; final String n;
  const TajweedPage(this.id, this.n, {super.key});
  @override
  State<TajweedPage> createState() => _TPState();
}

class _TPState extends State<TajweedPage> {
  List<InlineSpan> spans = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    final h = ['api', 'quran', 'com'].join('.');
    http.get(Uri.https(h, '/api/v4/quran/verses/uthmani_tajweed', {'chapter_number': '${widget.id}'})).then((res) {
      if (res.statusCode == 200) {
        final verses = json.decode(utf8.decode(res.bodyBytes))['verses'] as List;
        final List<InlineSpan> all = [];
        for (var v in verses) {
          all.addAll(_parseTajweed(v['text_uthmani_tajweed']));
          all.add(TextSpan(text: ' ﴿${v['verse_key'].split(':')[1]}﴾ ', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)));
        }
        setState(() {
          spans = all;
          loading = false;
        });
      }
    });
  }

  List<InlineSpan> _parseTajweed(String t) {
    t = t.replaceAll(RegExp(r'<span class=end>.*?</span>'), '');
    final res = <InlineSpan>[];
    final reg = RegExp(r'<tajweed class=([^>]+)>(.*?)</tajweed>');
    int last = 0;
    for (final m in reg.allMatches(t)) {
      if (m.start > last) {
        res.add(TextSpan(text: t.substring(last, m.start).replaceAll(RegExp(r'<[^>]*>'), '')));
      }
      final c = m.group(1) ?? '';
      Color col = Colors.black;
      if (c.contains('ghunnah') || c.contains('ikhafa') || c.contains('idgham')) col = const Color(0xFF169200);
      if (c.contains('qalaqah')) col = const Color(0xFF0091FF);
      if (c.contains('madda')) col = const Color(0xFFD50000);
      if (c.contains('ham_wasl') || c.contains('laam_shamsiyah')) col = Colors.grey;
      res.add(TextSpan(text: m.group(2), style: TextStyle(color: col, fontWeight: FontWeight.bold)));
      last = m.end;
    }
    if (last < t.length) {
      res.add(TextSpan(text: t.substring(last).replaceAll(RegExp(r'<[^>]*>'), '')));
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${widget.n}'), backgroundColor: Colors.teal),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.teal.shade50,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('● غنة/إخفاء', style: TextStyle(color: Color(0xFF169200), fontWeight: FontWeight.bold)),
                      Text('● قلقلة', style: TextStyle(color: Color(0xFF0091FF), fontWeight: FontWeight.bold)),
                      Text('● مدود', style: TextStyle(color: Color(0xFFD50000), fontWeight: FontWeight.bold)),
                      Text('● لا يُنطق', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: RichText(
                      textAlign: TextAlign.justify,
                      text: TextSpan(style: const TextStyle(fontSize: 25, height: 2.3, color: Colors.black), children: spans),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class Reciters extends StatefulWidget {
  final int id; final String n;
  const Reciters(this.id, this.n, {super.key});
  @override
  State<Reciters> createState() => _RState();
}

class _RState extends State<Reciters> {
  List l = [];
  final player = AudioPlayer();
  String? playingName;

  @override
  void initState() {
    super.initState();
    final h = ['www', 'mp3quran', 'net'].join('.');
    http.get(Uri.https(h, '/api/v3/reciters', {'language': 'ar'})).then((r) {
      if (r.statusCode == 200) setState(() => l = json.decode(utf8.decode(r.bodyBytes))['reciters']);
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('تلاوات ${widget.n}'), backgroundColor: Colors.teal),
    body: Column(children: [
      if (playingName != null)
        Container(
          color: Colors.teal.shade800,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            const Icon(Icons.volume_up, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text('يُتلى الآن: $playingName', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            IconButton(icon: const Icon(Icons.stop_circle, color: Colors.white, size: 30), onPressed: () { player.stop(); setState(() => playingName = null); }),
          ]),
        ),
      Expanded(
        child: l.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: l.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(l[i]['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(l[i]['moshaf'][0]['name']),
                  trailing: Icon(playingName == l[i]['name'] ? Icons.graphic_eq : Icons.play_circle_fill, color: Colors.teal, size: 34),
                  onTap: () async {
                    final url = '${l[i]['moshaf'][0]['server']}${widget.id.toString().padLeft(3, '0')}.mp3';
                    setState(() => playingName = l[i]['name']);
                    await player.setUrl(url);
                    player.play();
                  },
                ),
              ),
      ),
    ]),
  );
}

class FullAdhkarCats extends StatefulWidget {
  const FullAdhkarCats({super.key});
  @override
  State<FullAdhkarCats> createState() => _FACState();
}

class _FACState extends State<FullAdhkarCats> {
  List cats = [];
  @override
  void initState() {
    super.initState();
    final h = ['raw', 'githubusercontent', 'com'].join('.');
    http.get(Uri.https(h, '/rn0x/Adhkar-json/main/adhkar.json')).then((r) {
      if (r.statusCode == 200) setState(() => cats = json.decode(utf8.decode(r.bodyBytes)));
    });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حصن المسلم (جميع الأذكار)'), backgroundColor: Colors.teal),
    body: cats.isEmpty ? const Center(child: CircularProgressIndicator()) : ListView.builder(itemCount: cats.length, itemBuilder: (_, i) => ListTile(
      title: Text(cats[i]['category'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: AdhkarItems(title: cats[i]['category'], items: cats[i]['array'])))),
    )),
  );
}

class AdhkarItems extends StatefulWidget {
  final String title; final List items;
  const AdhkarItems({super.key, required this.title, required this.items});
  @override
  State<AdhkarItems> createState() => _AIState();
}

class _AIState extends State<AdhkarItems> {
  late List<int> counts;
  @override
  void initState() {
    super.initState();
    counts = widget.items.map((e) => int.tryParse(e['count'].toString()) ?? 1).toList();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.teal),
    body: ListView.builder(itemCount: widget.items.length, itemBuilder: (_, i) => Card(
      color: counts[i] == 0 ? Colors.green.shade50 : Colors.white,
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(widget.items[i]['text'], style: const TextStyle(fontSize: 18, height: 1.6)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 8), child: Text(counts[i] == 0 ? 'تم بحمد الله ✓' : 'التكرار المتبقي: ${counts[i]} (اضغط للعد)', style: TextStyle(color: counts[i] == 0 ? Colors.green : Colors.teal, fontWeight: FontWeight.bold))),
        onTap: () { if (counts[i] > 0) setState(() => counts[i]--); },
      ),
    )),
  );
}

class Adhan extends StatefulWidget {
  const Adhan({super.key});
  @override
  State<Adhan> createState() => _AdhanState();
}

class _AdhanState extends State<Adhan> {
  final player = AudioPlayer();
  int sel = -1;

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = ['www', 'islamcan', 'com'].join('.');
    final m = [
      {'n': 'أذان الحرم المكي - الشيخ علي ملا', 'u': 'https://$h/audio/adhan/azan1.mp3'},
      {'n': 'أذان المسجد النبوي الشريف', 'u': 'https://$h/audio/adhan/azan2.mp3'},
      {'n': 'الشيخ مشاري راشد العفاسي', 'u': 'https://$h/audio/adhan/azan21.mp3'},
      {'n': 'الشيخ عبد الباسط عبد الصمد', 'u': 'https://$h/audio/adhan/azan11.mp3'},
      {'n': 'الشيخ ناصر القطامي', 'u': 'https://$h/audio/adhan/azan15.mp3'},
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('أصوات الأذان'),
        backgroundColor: Colors.teal,
        actions: [
          if (sel != -1) IconButton(icon: const Icon(Icons.stop_circle, size: 30), onPressed: () { player.stop(); setState(() => sel = -1); }),
        ],
      ),
      body: ListView.builder(
        itemCount: m.length,
        itemBuilder: (_, i) => ListTile(
          leading: Icon(sel == i ? Icons.pause_circle_filled : Icons.play_circle_fill, color: Colors.teal, size: 34),
          title: Text(m[i]['n']!, style: const TextStyle(fontWeight: FontWeight.bold)),
