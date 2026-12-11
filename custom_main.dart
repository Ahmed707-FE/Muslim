import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: Home())));

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق المسلم الشامل'), backgroundColor: Colors.teal),
      body: GridView.count(padding: const EdgeInsets.all(16), crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, children: [
        _b(context, 'القرآن بالتجويد', Icons.book, const Surahs(false)),
        _b(context, 'تلاوات المقرئين', Icons.headphones, const Surahs(true)),
        _b(context, 'الأذكار الكاملة', Icons.favorite, const Adhkar()),
        _b(context, 'أصوات الأذان', Icons.mosque, const Adhan()),
      ]),
    );
  }
  Widget _b(BuildContext c, String t, IconData i, Widget p) => Card(child: InkWell(onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: p))), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(i, size: 45, color: Colors.teal), const SizedBox(height: 10), Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))])));
}

class Surahs extends StatefulWidget {
  final bool a;
  const Surahs(this.a, {super.key});
  @override
  State<Surahs> createState() => _SState();
}

class _SState extends State<Surahs> {
  List l = [];
  @override
  void initState() {
    super.initState();
    final h = ['api', 'quran', 'com'].join('.');
    http.get(Uri.https(h, '/api/v4/chapters', {'language': 'ar'})).then((r) { if (r.statusCode == 200) setState(() => l = json.decode(utf8.decode(r.bodyBytes))['chapters']); });
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.a ? 'اختر السورة' : 'المصحف المجود'), backgroundColor: Colors.teal), body: l.isEmpty ? const Center(child: CircularProgressIndicator()) : ListView.builder(itemCount: l.length, itemBuilder: (_, i) => ListTile(leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('${l[i]['id']}', style: const TextStyle(color: Colors.white))), title: Text('سورة ${l[i]['name_arabic']}'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: widget.a ? Reciters(l[i]['id'], l[i]['name_arabic']) : Tajweed(l[i]['id'], l[i]['name_arabic'])))))));
}

class Tajweed extends StatefulWidget {
  final int id; final String n;
  const Tajweed(this.id, this.n, {super.key});
  @override
  State<Tajweed> createState() => _TState();
}

class _TState extends State<Tajweed> {
  List<InlineSpan> sp = [];
  @override
  void initState() {
    super.initState();
    final h = ['api', 'quran', 'com'].join('.');
    http.get(Uri.https(h, '/api/v4/quran/verses/uthmani_tajweed', {'chapter_number': '${widget.id}'})).then((r) {
      if (r.statusCode == 200) {
        final v = json.decode(utf8.decode(r.bodyBytes))['verses'] as List;
        final full = v.map((e) => '${e['text_uthmani_tajweed']} ﴿${e['verse_key'].split(':')[1]}﴾ ').join(' ');
        setState(() => sp = _p(full));
      }
    });
  }
  List<InlineSpan> _p(String t) {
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
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('سورة ${widget.n}'), backgroundColor: Colors.teal), body: sp.isEmpty ? const Center(child: CircularProgressIndicator()) : SingleChildScrollView(padding: const EdgeInsets.all(16), child: RichText(text: TextSpan(style: const TextStyle(fontSize: 24, height: 2.2, color: Colors.black), children: sp))));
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

class Adhkar extends StatelessWidget {
  const Adhkar({super.key});
  @override
  Widget build(BuildContext context) {
    final d = {
      'أذكار الصباح': ['أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ', 'سيد الاستغفار: اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ...', 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ (3 مرات)', 'رَضِيتُ بِاللَّهِ رَبَّاً وَبِالْإِسْلَامِ دِيناً (3 مرات)', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ (100 مرة)'],
      'أذكار المساء': ['أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ', 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ (3 مرات)', 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ (3 مرات)', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ (100 مرة)'],
      'أذكار بعد الصلاة': ['أَسْتَغْفِرُ اللَّهَ (ثلاثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ', 'سُبْحَانَ اللَّهِ (33) - الْحَمْدُ لِلَّهِ (33) - اللَّهُ أَكْبَرُ (33)', 'آية الكرسي: اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ'],
      'أذكار قبل النوم': ['بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 'قراءة الإخلاص والمعوذتين (3 مرات)', 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ (3 مرات)']
    };
    final k = d.keys.toList();
    return Scaffold(appBar: AppBar(title: const Text('الأذكار الكاملة'), backgroundColor: Colors.teal), body: ListView.builder(itemCount: k.length, itemBuilder: (_, i) => ListTile(title: Text(k[i], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(appBar: AppBar(title: Text(k[i]), backgroundColor: Colors.teal), body: ListView(children: d[k[i]]!.map((e) => Card(margin: const EdgeInsets.all(8), child: ListTile(title: Text(e, style: const TextStyle(fontSize: 18))))).toList()))))))));
  }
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
