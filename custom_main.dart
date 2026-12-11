import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin notif = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const initAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  await notif.initialize(const InitializationSettings(android: initAndroid));
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(textDirection: TextDirection.rtl, child: Home()),
  ));
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool reminderOn = false;
  Timer? _timer;

  void toggleReminder(bool val) {
    setState(() => reminderOn = val);
    _timer?.cancel();
    if (val) {
      notif.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      _sendNotif('تذكير المسلم', 'تم تفعيل التذكير بالذكر كل نصف ساعة 🌿');
      _timer = Timer.periodic(const Duration(minutes: 30), (_) {
        const adhkar = ['سبحان الله وبحمده، سبحان الله العظيم', 'أستغفر الله العظيم وأتوب إليه', 'اللهم صلِّ وسلم على نبينا محمد', 'لا إله إلا الله وحده لا شريك له'];
        final msg = adhkar[DateTime.now().minute % adhkar.length];
        _sendNotif('اذكر الله 🌿', msg);
      });
    }
  }

  Future<void> _sendNotif(String title, String body) async {
    const details = NotificationDetails(android: AndroidNotificationDetails('muslim_ch', 'تذكير الأذكار', importance: Importance.max, priority: Priority.high));
    await notif.show(0, title, body, details);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق المسلم الشامل'), backgroundColor: Colors.teal),
      body: Column(
        children: [
          SwitchListTile(
            tileColor: Colors.teal.shade50,
            title: const Text('تذكير بإشعار كل نصف ساعة', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('يرسل ذكراً تلقائياً كل 30 دقيقة'),
            value: reminderOn,
            activeColor: Colors.teal,
            onChanged: toggleReminder,
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _btn(context, 'القرآن بالتجويد والتفسير', Icons.menu_book, const Surahs(mode: 0)),
                _btn(context, 'تلاوات المقرئين', Icons.headphones, const Surahs(mode: 1)),
                _btn(context, 'حصن المسلم (الأذكار كاملة)', Icons.favorite, const FullAdhkarCats()),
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
    appBar: AppBar(title: Text(mode == 1 ? 'اختر السورة للاستماع' : 'المصحف المجود والتفسير'), backgroundColor: Colors.teal),
    body: ListView.builder(itemCount: surahNames.length, itemBuilder: (_, i) => ListTile(
      leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('${i + 1}', style: const TextStyle(color: Colors.white))),
      title: Text('سورة ${surahNames[i]}', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(mode == 0 ? 'اضغط لعرض التجويد + التفسير الميسر' : 'اضغط لاختيار القارئ'),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: mode == 1 ? Reciters(i + 1, surahNames[i]) : TajweedAndTafsir(i + 1, surahNames[i])))),
    )),
  );
}
class TajweedAndTafsir extends StatefulWidget {
  final int id; final String n;
  const TajweedAndTafsir(this.id, this.n, {super.key});
  @override
  State<TajweedAndTafsir> createState() => _TTState();
}

class _TTState extends State<TajweedAndTafsir> {
  List verses = [];
  List tafsir = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    final h = ['api', 'quran', 'com'].join('.');
    Future.wait([
      http.get(Uri.https(h, '/api/v4/quran/verses/uthmani_tajweed', {'chapter_number': '${widget.id}'})),
      http.get(Uri.https(h, '/api/v4/quran/tafsirs/16', {'chapter_number': '${widget.id}'})),
    ]).then((res) {
      if (res[0].statusCode == 200 && res[1].statusCode == 200) {
        setState(() {
          verses = json.decode(utf8.decode(res[0].bodyBytes))['verses'];
          tafsir = json.decode(utf8.decode(res[1].bodyBytes))['tafsirs'];
          loading = false;
        });
      }
    });
  }

  List<InlineSpan> _parseTajweed(String t) {
    final res = <InlineSpan>[]; final reg = RegExp(r'<tajweed class=([^>]+)>(.*?)</tajweed>'); int last = 0;
    for (final m in reg.allMatches(t)) {
      if (m.start > last) res.add(TextSpan(text: t.substring(last, m.start).replaceAll(RegExp(r'<[^>]*>'), '')));
      final c = m.group(1) ?? ''; Color col = Colors.black;
      if (c.contains('ghunnah') || c.contains('ikhafa') || c.contains('idgham')) col = const Color(0xFF169200);
      if (c.contains('qalaqah')) col = const Color(0xFF0091FF);
      if (c.contains('madda')) col = const Color(0xFFD50000);
      if (c.contains('ham_wasl') || c.contains('laam_shamsiyah')) col = Colors.grey;
      res.add(TextSpan(text: m.group(2), style: TextStyle(color: col, fontWeight: FontWeight.bold))); last = m.end;
    }
    if (last < t.length) res.add(TextSpan(text: t.substring(last).replaceAll(RegExp(r'<[^>]*>'), '')));
    return res;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${widget.n}'), backgroundColor: Colors.teal),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: verses.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, i) {
                final v = verses[i];
                final tText = i < tafsir.length ? tafsir[i]['text'].toString().replaceAll(RegExp(r'<[^>]*>'), '') : '';
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  RichText(text: TextSpan(style: const TextStyle(fontSize: 23, height: 2.0, color: Colors.black), children: [..._parseTajweed(v['text_uthmani_tajweed']), TextSpan(text: ' ﴿${v['verse_key'].split(':')[1]}﴾', style: const TextStyle(color: Colors.teal))])),
                  const SizedBox(height: 6),
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(8)), child: Text('التفسير الميسر: $tText', style: const TextStyle(fontSize: 15, color: Colors.black87))),
                ]);
              },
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
  @override
  void initState() {
    super.initState();
    final h = ['www', 'mp3quran', 'net'].join('.');
    http.get(Uri.https(h, '/api/v3/reciters', {'language': 'ar'})).then((r) { if (r.statusCode == 200) setState(() => l = json.decode(utf8.decode(r.bodyBytes))['reciters']); });
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('تلاوات ${widget.n}'), backgroundColor: Colors.teal), body: l.isEmpty ? const Center(child: CircularProgressIndicator()) : ListView.builder(itemCount: l.length, itemBuilder: (_, i) => ListTile(title: Text(l[i]['name']), subtitle: Text(l[i]['moshaf'][0]['name']), trailing: const Icon(Icons.copy, color: Colors.teal), onTap: () { Clipboard.setData(ClipboardData(text: '${l[i]['moshaf'][0]['server']}${widget.id.toString().padLeft(3, '0')}.mp3')); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط التلاوة'))); })));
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

class Adhan extends StatelessWidget {
  const Adhan({super.key});
  @override
  Widget build(BuildContext context) {
    final h = ['www', 'islamcan', 'com'].join('.');
    final m = [{'n': 'أذان الحرم المكي - علي ملا', 'u': 'https://$h/audio/adhan/azan1.mp3'}, {'n': 'أذان المسجد النبوي', 'u': 'https://$h/audio/adhan/azan2.mp3'}, {'n': 'مشاري راشد العفاسي', 'u': 'https://$h/audio/adhan/azan21.mp3'}, {'n': 'عبد الباسط عبد الصمد', 'u': 'https://$h/audio/adhan/azan11.mp3'}, {'n': 'ناصر القطامي', 'u': 'https://$h/audio/adhan/azan15.mp3'}];
    return Scaffold(appBar: AppBar(title: const Text('أصوات الأذان'), backgroundColor: Colors.teal), body: ListView.builder(itemCount: m.length, itemBuilder: (_, i) => ListTile(leading: const Icon(Icons.mosque, color: Colors.teal), title: Text(m[i]['n']!), trailing: const Icon(Icons.copy, color: Colors.teal), onTap: () { Clipboard.setData(ClipboardData(text: m[i]['u']!)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الأذان'))); })));
  }
}
