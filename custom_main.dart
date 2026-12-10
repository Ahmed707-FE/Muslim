import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'azkar_data.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: MainScreen())));

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  @override
  Widget build(BuildContext context) {
    final screens = [const QuranIndexPage(), const TajweedMushafPage(), const AzkarPage(), const TasbihPage(), const PrayerPage()];
    return Scaffold(
      appBar: AppBar(title: const Text('مسلم - رفيقك اليومي', style: TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), centerTitle: true),
      body: screens[_idx],
      bottomNavigationBar: NavigationBar(selectedIndex: _idx, onDestinationSelected: (v) => setState(() => _idx = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.menu_book), label: 'السور والصوت'),
        NavigationDestination(icon: Icon(Icons.palette), label: 'مصحف التجويد'),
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
    final imgUrl = 'https://mp3quran.net';
    return Column(children: [
      Container(
        color: Colors.green.shade50,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: _page < 604 ? () => setState(() => _page++) : null),
          Text('مصحف التجويد - صفحة $_page / 604', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F5132))),
          IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: _page > 1 ? () => setState(() => _page--) : null),
        ]),
      ),
      Expanded(
        child: InteractiveViewer(
          child: Center(
            child: Image.network(
              imgUrl,
              loadingBuilder: (c, child, p) => p == null ? child : const CircularProgressIndicator(),
              errorBuilder: (c, e, s) => const Text('يرجى الاتصال بالإنترنت لعرض صفحة التجويد'),
            ),
          ),
        ),
      ),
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
      Padding(padding: const EdgeInsets.all(8), child: TextField(decoration: const InputDecoration(hintText: 'بحث عن سورة (للتلاوة والتفسير)...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()), onChanged: (v) => setState(() => _q = v))),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        final s = list[i];
        return ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFF0F5132), child: Text('$s', style: const TextStyle(color: Colors.white))),
          title: Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          subtitle: Text('آياتها: ${quran.getVerseCount(s)} • اضغط للتلاوة والتفسير'),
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
      final url = 'https://islamic.network{widget.surah}.mp3';
      await _player.play(UrlSource(url));
      setState(() => _playing = true);
    }
  }

  Future<void> _showTafsir(int verse) async {
    showDialog(context: context, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final res = await http.get(Uri.parse('https://alquran.cloud{widget.surah}:$verse/ar.muyassar'));
      if (!mounted) return;
      Navigator.pop(context);
      final text = jsonDecode(res.body)['data']['text'];
      showModalBottomSheet(context: context, builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('التفسير الميسر - آية $verse', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
          const Divider(),
          Text(text, style: const TextStyle(fontSize: 18, height: 1.7)),
        ])),
      )));
    } catch (_) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = quran.getVerseCount(widget.surah);
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${quran.getSurahNameArabic(widget.surah)}', style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), iconTheme: const IconThemeData(color: Colors.white)),
      body: Column(children: [
        Container(
          color: Colors.green.shade50,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            DropdownButton<String>(
              value: _reciter,
              items: _reciters.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) async { await _player.stop(); setState(() { _reciter = v!; _playing = false; }); },
            ),
            ElevatedButton.icon(
              onPressed: _toggleAudio,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132)),
              icon: Icon(_playing ? Icons.pause : Icons.play_arrow, color: Colors.white),
              label: Text(_playing ? 'إيقاف' : 'استماع للسورة', style: const TextStyle(color: Colors.white)),
            ),
          ]),
        ),
        const Padding(padding: EdgeInsets.all(6), child: Text('اضغط على أي آية لعرض التفسير الميسر', style: TextStyle(color: Colors.grey, fontSize: 13))),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: count,
          itemBuilder: (ctx, i) {
            final v = i + 1;
            return ListTile(
              onTap: () => _showTafsir(v),
              title: Text('${quran.getVerse(widget.surah, v)} ﴿$v﴾', textAlign: TextAlign.justify, style: const TextStyle(fontSize: 21, height: 1.9)),
            );
          },
        )),
      ]),
    );
  }
}

class AzkarPage extends StatefulWidget {
  const AzkarPage({super.key});
  @override
  State<AzkarPage> createState() => _AzkarPageState();
}

class _AzkarPageState extends State<AzkarPage> {
  String _cat = 'الصباح';
  final _items = fullAzkarData.map((e) => Map<String, dynamic>.from(e)).toList();
  @override
  Widget build(BuildContext context) {
    final list = _items.where((e) => e['c'] == _cat).toList();
    return Column(children: [
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['الصباح', 'المساء', 'النوم', 'بعد الصلاة'].map((c) => Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(c), selected: _cat == c, onSelected: (_) => setState(() => _cat = c)))).toList())),
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: list.length, itemBuilder: (ctx, i) {
        final item = list[i];
        return Card(child: ListTile(onTap: () { if ((item['n'] as int) > 0) setState(() => item['n'] = (item['n'] as int) - 1); }, title: Text(item['t'] as String, style: const TextStyle(fontSize: 18, height: 1.5)), trailing: CircleAvatar(backgroundColor: item['n'] == 0 ? Colors.green : const Color(0xFF0F5132), child: Text(item['n'] == 0 ? '✔' : '${item['n']}', style: const TextStyle(color: Colors.white)))));
      })),
    ]);
  }
}

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});
  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int _c = 0;
  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
