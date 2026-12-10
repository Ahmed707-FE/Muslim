import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  List surahs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSurahs();
  }

  Future<void> fetchSurahs() async {
    final res = await http.get(Uri.parse('https://alquran.cloud'));
    if (res.statusCode == 200) {
      setState(() {
        surahs = json.decode(res.body)['data'];
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('القرآن الكريم المجود')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: surahs.length,
              itemBuilder: (context, index) {
                final surah = surahs[index];
                return ListTile(
                  leading: CircleAvatar(child: Text('${surah['number']}')),
                  title: Text(surah['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text('عدد الآيات: ${surah['numberOfAyahs']}'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SurahDetailScreen(
                        surahNumber: surah['number'],
                        surahName: surah['name'],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class SurahDetailScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;

  const SurahDetailScreen({super.key, required this.surahNumber, required this.surahName});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  List ayahs = [];
  bool isLoading = true;
  final AudioPlayer _player = AudioPlayer();
  String selectedReciter = 'ar.alafasy'; // الافتراضي: العفاسي
  bool isPlaying = false;

  final Map<String, String> reciters = {
    'مشاري العفاسي': 'ar.alafasy',
    'عبدالرحمن السديس': 'ar.abdurrahmaansudais',
    'محمود خليل الحصري': 'ar.husary',
    'محمد صديق المنشاوي': 'ar.minshawi',
    'ماهر المعيقلي': 'ar.mahermuaiqly',
  };

  @override
  void initState() {
    super.initState();
    fetchSurahText();
  }

  Future<void> fetchSurahText() async {
    // جلب النص مع رموز التجويد
    final res = await http.get(Uri.parse('https://alquran.cloud{widget.surahNumber}/quran-tajweed'));
    if (res.statusCode == 200) {
      setState(() {
        ayahs = json.decode(res.body)['data']['ayahs'];
        isLoading = false;
      });
    }
  }

  Future<void> playSurahAudio() async {
    String url = 'https://islamic.network{widget.surahNumber}.mp3';
    await _player.setUrl(url);
    _player.play();
    setState(() => isPlaying = true);
  }

  // دالة مبسطة لتحويل رموز التجويد إلى ألوان
  List<TextSpan> parseTajweed(String text) {
    final RegExp exp = RegExp(r'\[([a-z]):?\d*\[([^\]]+)\]');
    List<TextSpan> spans = [];
    int lastMatchEnd = 0;

    for (final Match m in exp.allMatches(text)) {
      if (m.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, m.start)));
      }
      String rule = m.group(1) ?? '';
      String letter = m.group(2) ?? '';
      Color color = Colors.black;

      if (rule == 'g' || rule == 'n') color = Colors.green.shade700; // غنة
      if (rule == 'q') color = Colors.blue.shade700;  // قلقلة
      if (rule == 'm' || rule == 'p') color = Colors.red.shade700;   // مد
      if (rule == 'i' || rule == 'c') color = Colors.orange.shade800; // إخفاء وإقلاب

      spans.add(TextSpan(text: letter, style: TextStyle(color: color, fontWeight: FontWeight.bold)));
      lastMatchEnd = m.end;
    }
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd)));
    }
    return spans;
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surahName),
        actions: [
          DropdownButton<String>(
            value: selectedReciter,
            dropdownColor: Colors.teal,
            style: const TextStyle(color: Colors.white),
            underline: const SizedBox(),
            items: reciters.entries.map((e) {
              return DropdownMenuItem(value: e.value, child: Text(e.key, style: const TextStyle(color: Colors.black)));
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => selectedReciter = val);
                if (isPlaying) playSurahAudio();
              }
            },
          ),
          IconButton(
            icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
            onPressed: () {
              if (isPlaying) {
                _player.stop();
                setState(() => isPlaying = false);
              } else {
                playSurahAudio();
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: RichText(
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.justify,
                text: TextSpan(
                  style: const TextStyle(fontSize: 24, color: Colors.black, height: 2.0),
                  children: ayahs.map((ayah) {
                    return TextSpan(
                      children: [
                        ...parseTajweed(ayah['text']),
                        TextSpan(
                          text: ' ﴿${ayah['numberInSurah']}﴾ ',
                          style: const TextStyle(color: Colors.teal, fontSize: 20),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
    );
  }
}
