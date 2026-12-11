import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

void main() => runApp(const MuslimApp());

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق المسلم',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00695C),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق المسلم الشامل')),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          _card(context, 'القرآن بالتجويد', Icons.menu_book, Colors.teal, const SurahListScreen(isAudio: false)),
          _card(context, 'تلاوات المقرئين', Icons.headphones, Colors.indigo, const SurahListScreen(isAudio: true)),
          _card(context, 'الأذكار الكاملة', Icons.favorite, Colors.green, const AdhkarCategoriesScreen()),
          _card(context, 'أصوات الأذان', Icons.mosque, Colors.orange, const AdhanScreen()),
        ],
      ),
    );
  }

  Widget _card(BuildContext ctx, String title, IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(
        ctx,
        MaterialPageRoute(
          builder: (_) => Directionality(textDirection: TextDirection.rtl, child: page),
        ),
      ),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class SurahListScreen extends StatefulWidget {
  final bool isAudio;
  const SurahListScreen({super.key, required this.isAudio});
  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  List<dynamic> surahs = [];

  @override
  void initState() {
    super.initState();
    final url = Uri.https('https://quran.com', '/api/v4/chapters', {'language': 'ar'});
    http.get(url).then((res) {
      if (res.statusCode == 200) {
        setState(() => surahs = json.decode(utf8.decode(res.bodyBytes))['chapters']);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isAudio ? 'اختر السورة للاستماع' : 'المصحف المجود')),
      body: surahs.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: surahs.length,
              itemBuilder: (_, i) {
                final s = surahs[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal,
                    child: Text('${s['id']}', style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text('سورة ${s['name_arabic']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: widget.isAudio
                            ? RecitersScreen(surahId: s['id'], name: s['name_arabic'])
                            : TajweedScreen(surahId: s['id'], name: s['name_arabic']),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class TajweedScreen extends StatefulWidget {
  final int surahId;
  final String name;
  const TajweedScreen({super.key, required this.surahId, required this.name});
  @override
  State<TajweedScreen> createState() => _TajweedScreenState();
}

class _TajweedScreenState extends State<TajweedScreen> {
  String htmlText = '';

  @override
  void initState() {
    super.initState();
    final url = Uri.https('https://quran.com', '/api/v4/quran/verses/uthmani_tajweed', {
      'chapter_number': '${widget.surahId}',
    });
    http.get(url).then((res) {
      if (res.statusCode == 200) {
        final verses = json.decode(utf8.decode(res.bodyBytes))['verses'] as List;
        String raw = verses.map((v) => '${v['text_uthmani_tajweed']} ﴿${v['verse_key'].split(':')[1]}﴾ ').join(' ');
        raw = raw
            .replaceAll('class=ghunnah', 'style="color:#169200"')
            .replaceAll('class=ikhafa', 'style="color:#169200"')
            .replaceAll('class=idgham_ghunnah', 'style="color:#169200"')
            .replaceAll('class=qalaqah', 'style="color:#0091FF"')
            .replaceAll('class=madda_normal', 'style="color:#D50000"')
            .replaceAll('class=madda_permissible', 'style="color:#FF6D00"')
            .replaceAll('class=madda_necessary', 'style="color:#B71C1C"')
            .replaceAll('class=ham_wasl', 'style="color:#9E9E9E"')
            .replaceAll('class=laam_shamsiyah', 'style="color:#9E9E9E"');
        setState(() => htmlText = raw);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${widget.name}')),
      body: htmlText.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.teal.shade50,
                  child: const Wrap(
                    spacing: 12,
                    children: [
                      Text('● غنة/إخفاء', style: TextStyle(color: Color(0xFF169200), fontWeight: FontWeight.bold)),
                      Text('● قلقلة', style: TextStyle(color: Color(0xFF0091FF), fontWeight: FontWeight.bold)),
                      Text('● مدود', style: TextStyle(color: Color(0xFFD50000), fontWeight: FontWeight.bold)),
                      Text('● لا يُنطق', style: TextStyle(color: Color(0xFF9E9E9E), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: HtmlWidget(
                      htmlText,
                      textStyle: const TextStyle(fontSize: 24, height: 2.2),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class RecitersScreen extends StatefulWidget {
  final int surahId;
  final String name;
  const RecitersScreen({super.key, required this.surahId, required this.name});
  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  List<dynamic> reciters = [];
  final player = AudioPlayer();
  String? current;

  @override
  void initState() {
    super.initState();
    final url = Uri.https('www.mp3quran.net', '/api/v3/reciters', {'language': 'ar'});
    http.get(url).then((res) {
      if (res.statusCode == 200) {
        setState(() => reciters = json.decode(utf8.decode(res.bodyBytes))['reciters']);
      }
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تلاوات سورة ${widget.name}')),
      body: Column(
        children: [
          if (current != null)
            ListTile(
              tileColor: Colors.teal.shade800,
              title: Text('يُتلى بصوت: $current', style: const TextStyle(color: Colors.white)),
              trailing: IconButton(
                icon: const Icon(Icons.stop, color: Colors.white),
                onPressed: () {
                  player.stop();
                  setState(() => current = null);
                },
              ),
            ),
          Expanded(
            child: reciters.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: reciters.length,
                    itemBuilder: (_, i) {
                      final r = reciters[i];
                      final m = r['moshaf'][0];
                      return ListTile(
                        title: Text(r['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(m['name']),
                        trailing: const Icon(Icons.play_circle, color: Colors.teal, size: 32),
                        onTap: () async {
                          final numStr = widget.surahId.toString().padLeft(3, '0');
                          setState(() => current = r['name']);
                          await player.play(UrlSource('${m['server']}$numStr.mp3'));
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AdhkarCategoriesScreen extends StatelessWidget {
  const AdhkarCategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final keys = adhkarData.keys.toList();
    return Scaffold(
