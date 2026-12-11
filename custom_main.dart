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
                _btn(context, 'مواقيت الصلاة', Icons.access_time, const PrayerTimesPage(), color: Colors.red.shade800),
                _btn(context, 'أسماء الله الحسنى', Icons.auto_awesome, const AsmaAllahPage()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(BuildContext c, String t, IconData i, Widget p, {Color color = Colors.teal}) => Card(
        elevation: 3,
        child: InkWell(
          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: p))),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(i, size: 42, color: color),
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
