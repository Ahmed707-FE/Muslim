import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

void main() {
  runApp(const MuslimApp());
}

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق المسلم',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildMenuCard(
              context,
              title: 'القرآن بالتجويد',
              icon: Icons.menu_book,
              color: Colors.teal,
              page: const SurahListScreen(isAudioMode: false),
            ),
            _buildMenuCard(
              context,
              title: 'تلاوات المقرئين',
              icon: Icons.headphones,
              color: Colors.indigo,
              page: const SurahListScreen(isAudioMode: true),
            ),
            _buildMenuCard(
              context,
              title: 'الأذكار الكاملة',
              icon: Icons.favorite,
              color: Colors.green.shade700,
              page: const AdhkarCategoriesScreen(),
            ),
            _buildMenuCard(
              context,
              title: 'أصوات الأذان',
              icon: Icons.mosque,
              color: Colors.amber.shade800,
              page: const AdhanSelectorScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Color color,
      required Widget page}) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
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
            CircleAvatar(
              radius: 30,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, size: 35, color: color),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// ================= 1. قائمة السور =================
class SurahListScreen extends StatefulWidget {
  final bool isAudioMode;
  const SurahListScreen({super.key, required this.isAudioMode});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  List<dynamic> surahs = [];

  @override
  void initState() {
    super.initState();
    fetchSurahs();
  }

  Future<void> fetchSurahs() async {
    final res = await http.get(Uri.parse('https://quran.com'));
    if (res.statusCode == 200) {
      setState(() {
        surahs = json.decode(utf8.decode(res.bodyBytes))['chapters'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isAudioMode ? 'اختر السورة للاستماع' : 'المصحف المجود')),
      body: surahs.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: surahs.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final s = surahs[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal,
                    child: Text('${s['id']}', style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text('سورة ${s['name_arabic']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  subtitle: Text('عدد الآيات: ${s['verses_count']}'),
                  trailing: Icon(widget.isAudioMode ? Icons.play_arrow : Icons.chrome_reader_mode),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Directionality(
                          textDirection: TextDirection.rtl,
                          child: widget.isAudioMode
                              ? RecitersScreen(surahNumber: s['id'], surahName: s['name_arabic'])
                              : TajweedSurahScreen(surahNumber: s['id'], surahName: s['name_arabic']),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

// ================= 2. شاشة القرآن بالتجويد الملون =================
class TajweedSurahScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  const TajweedSurahScreen({super.key, required this.surahNumber, required this.surahName});

  @override
  State<TajweedSurahScreen> createState() => _TajweedSurahScreenState();
}

class _TajweedSurahScreenState extends State<TajweedSurahScreen> {
  List<dynamic> verses = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTajweedSurah();
  }

  Future<void> fetchTajweedSurah() async {
    final url = Uri.parse('https://quran.com{widget.surahNumber}');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      setState(() {
        verses = data['verses'];
        isLoading = false;
      });
    }
  }

  String formatTajweedHtml(String rawHtml) {
    return rawHtml
        .replaceAll('class=ghunnah', 'style="color: #169200;"')
        .replaceAll('class=ikhafa', 'style="color: #169200;"')
        .replaceAll('class=idgham_ghunnah', 'style="color: #169200;"')
        .replaceAll('class=qalaqah', 'style="color: #0091FF;"')
        .replaceAll('class=madda_normal', 'style="color: #D50000;"')
        .replaceAll('class=madda_permissible', 'style="color: #FF6D00;"')
        .replaceAll('class=madda_necessary', 'style="color: #B71C1C;"')
        .replaceAll('class=ham_wasl', 'style="color: #9E9E9E;"')
        .replaceAll('class=laam_shamsiyah', 'style="color: #9E9E9E;"');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${widget.surahName}')),
      body: isLoading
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
                      verses.map((v) => '${formatTajweedHtml(v['text_uthmani_tajweed'])} ﴿${v['verse_key'].split(':')[1]}﴾ ').join(' '),
                      textStyle: const TextStyle(fontSize: 24, height: 2.2),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// ================= 3. شاشة المقرئين والصوتيات =================
class RecitersScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  const RecitersScreen({super.key, required this.surahNumber, required this.surahName});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  List<dynamic> reciters = [];
  final AudioPlayer _player = AudioPlayer();
  String? playingReciterName;

  @override
  void initState() {
    super.initState();
    fetchReciters();
  }

  Future<void> fetchReciters() async {
    final response = await http.get(Uri.parse('https://mp3quran.net'));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      setState(() {
        reciters = data['reciters'];
      });
    }
  }

  Future<void> playSurah(String serverUrl, String name) async {
    String formattedSurah = widget.surahNumber.toString().padLeft(3, '0');
    String fullUrl = '$serverUrl$formattedSurah.mp3';
