import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: Home()),
    ));

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تطبيق المسلم'), backgroundColor: Colors.teal),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _btn(context, 'القرآن بالتجويد', Icons.book, const Surahs(audio: false)),
          _btn(context, 'تلاوات المقرئين', Icons.headphones, const Surahs(audio: true)),
          _btn(context, 'الأذكار الكاملة', Icons.favorite, const AdhkarCats()),
          _btn(context, 'أصوات الأذان', Icons.mosque, const Adhan()),
        ],
      ),
    );
  }

  Widget _btn(BuildContext c, String t, IconData i, Widget p) => Card(
        child: InkWell(
          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: p))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(i, size: 45, color: Colors.teal),
            const SizedBox(height: 10),
            Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}

class Surahs extends StatefulWidget {
  final bool audio;
  const Surahs({super.key, required this.audio});
  @override
  State<Surahs> createState() => _SurahsState();
}

class _SurahsState extends State<Surahs> {
  List list = [];
  @override
  void initState() {
    super.initState();
    http.get(Uri.https('https://quran.com', '/api/v4/chapters', {'language': 'ar'})).then((r) {
      if (r.statusCode == 200) setState(() => list = json.decode(utf8.decode(r.bodyBytes))['chapters']);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.audio ? 'اختر السورة' : 'المصحف المجود'), backgroundColor: Colors.teal),
      body: list.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => ListTile(
                leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('${list[i]['id']}', style: const TextStyle(color: Colors.white))),
                title: Text('سورة ${list[i]['name_arabic']}'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => Directionality(
                            textDirection: TextDirection.rtl,
                            child: widget.audio ? Reciters(id: list[i]['id'], name: list[i]['name_arabic']) : Tajweed(id: list[i]['id'], name: list[i]['name_arabic'])))),
              ),
            ),
    );
  }
}

class Tajweed extends StatefulWidget {
  final int id;
  final String name;
  const Tajweed({super.key, required this.id, required this.name});
  @override
  State<Tajweed> createState() => _TajweedState();
}

class _TajweedState extends State<Tajweed> {
  String html = '';
  @override
  void initState() {
    super.initState();
    http.get(Uri.https('https://quran.com', '/api/v4/quran/verses/uthmani_tajweed', {'chapter_number': '${widget.id}'})).then((r) {
      if (r.statusCode == 200) {
        final v = json.decode(utf8.decode(r.bodyBytes))['verses'] as List;
        String t = v.map((e) => '${e['text_uthmani_tajweed']} ﴿${e['verse_key'].split(':')[1]}﴾ ').join(' ');
        t = t
            .replaceAll('class=ghunnah', 'style="color:#169200"')
            .replaceAll('class=ikhafa', 'style="color:#169200"')
            .replaceAll('class=idgham_ghunnah', 'style="color:#169200"')
            .replaceAll('class=qalaqah', 'style="color:#0091FF"')
            .replaceAll('class=madda_normal', 'style="color:#D50000"')
            .replaceAll('class=madda_permissible', 'style="color:#FF6D00"')
            .replaceAll('class=madda_necessary', 'style="color:#B71C1C"')
            .replaceAll('class=ham_wasl', 'style="color:#9E9E9E"')
            .replaceAll('class=laam_shamsiyah', 'style="color:#9E9E9E"');
        setState(() => html = t);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${widget.name}'), backgroundColor: Colors.teal),
      body: html.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(padding: const EdgeInsets.all(16), child: HtmlWidget(html, textStyle: const TextStyle(fontSize: 23, height: 2.2))),
    );
  }
}
class Reciters extends StatefulWidget {
  final int id;
  final String name;
  const Reciters({super.key, required this.id, required this.name});
  @override
  State<Reciters> createState() => _RecitersState();
}

class _RecitersState extends State<Reciters> {
  List list = [];
  final p = AudioPlayer();
  String? cur;
  @override
  void initState() {
    super.initState();
    http.get(Uri.https('www.mp3quran.net', '/api/v3/reciters', {'language': 'ar'})).then((r) {
      if (r.statusCode == 200) setState(() => list = json.decode(utf8.decode(r.bodyBytes))['reciters']);
    });
  }

  @override
  void dispose() {
    p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تلاوات ${widget.name}'), backgroundColor: Colors.teal),
      body: Column(children: [
        if (cur != null)
          ListTile(
              tileColor: Colors.teal.shade800,
              title: Text(cur!, style: const TextStyle(color: Colors.white)),
              trailing: IconButton(icon: const Icon(Icons.stop, color: Colors.white), onPressed: () => p.stop())),
        Expanded(
          child: list.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(list[i]['name']),
                    subtitle: Text(list[i]['moshaf'][0]['name']),
                    trailing: const Icon(Icons.play_circle, color: Colors.teal),
                    onTap: () {
                      setState(() => cur = list[i]['name']);
                      p.play(UrlSource('${list[i]['moshaf'][0]['server']}${widget.id.toString().padLeft(3, '0')}.mp3'));
                    },
                  ),
                ),
        )
      ]),
    );
  }
}

class AdhkarCats extends StatelessWidget {
  const AdhkarCats({super.key});
  @override
  Widget build(BuildContext context) {
    final k = data.keys.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار'), backgroundColor: Colors.teal),
      body: ListView.builder(
        itemCount: k.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(k[i], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: AdhkarList(title: k[i], items: data[k[i]]!)))),
        ),
      ),
    );
  }
}

class AdhkarList extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> items;
  const AdhkarList({super.key, required this.title, required this.items});
  @override
  State<AdhkarList> createState() => _AdhkarListState();
}

class _AdhkarListState extends State<AdhkarList> {
  late List<int> c;
  @override
  void initState() {
    super.initState();
    c = widget.items.map((e) => e['c'] as int).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.teal),
      body: ListView.builder(
        itemCount: widget.items.length,
        itemBuilder: (_, i) => Card(
          color: c[i] == 0 ? Colors.green.shade50 : Colors.white,
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text(widget.items[i]['t'], style: const TextStyle(fontSize: 18)),
            subtitle: Text(c[i] == 0 ? 'تم ✓' : 'المتبقي: ${c[i]}', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
            onTap: () {
              if (c[i] > 0) setState(() => c[i]--);
            },
          ),
        ),
      ),
    );
  }
}

final data = {
  'أذكار الصباح': [
    {'t': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَـهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.', 'c': 1},
    {'t': 'اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ.', 'c': 1},
    {'t': 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'c': 3},
    {'t': 'رَضِيتُ بِاللَّهِ رَبَّاً، وَبِالْإِسْلَامِ دِيناً، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيَّاً.', 'c': 3},
    {'t': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.', 'c': 100},
  ],
  'أذكار المساء': [
    {'t': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَـهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.', 'c': 1},
    {'t': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 'c': 3},
    {'t': 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'c': 3},
    {'t': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.', 'c': 100},
  ],
  'أذكار بعد الصلاة': [
    {'t': 'أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ.', 'c': 1},
    {'t': 'سُبْحَانَ اللَّهِ.', 'c': 33},
    {'t': 'الْحَمْدُ لِلَّهِ.', 'c': 33},
    {'t': 'اللَّهُ أَكْبَرُ.', 'c': 33},
    {'t': 'قراءة آية الكرسي: اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ...', 'c': 1},
  ],
  'أذكار قبل النوم': [
    {'t': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.', 'c': 1},
    {'t': 'قراءة الإخلاص والمعوذتين ثلاث مرات ومسح الجسد.', 'c': 3},
    {'t': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.', 'c': 3},
    {'t': 'سُبْحَانَ اللَّهِ (33)، الْحَمْدُ لِلَّهِ (33)، اللَّهُ أَكْبَرُ (34).', 'c': 1},
  ],
};

class Adhan extends StatefulWidget {
  const Adhan({super.key});
  @override
  State<Adhan> createState() => _AdhanState();
}

class _AdhanState extends State<Adhan> {
  final p = AudioPlayer();
  int sel = -1;
  final m = [
    {'n': 'أذان الحرم المكي - علي ملا', 'u': 'https://islamcan.com'},
    {'n': 'أذان المسجد النبوي', 'u': 'https://islamcan.com'},
    {'n': 'مشاري راشد العفاسي', 'u': 'https://islamcan.com'},
    {'n': 'عبد الباسط عبد الصمد', 'u': 'https://islamcan.com'},
    {'n': 'ناصر القطامي', 'u': 'https://islamcan.com'},
  ];

  @override
  void dispose() {
    p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أصوات الأذان'), backgroundColor: Colors.teal),
      body: ListView.builder(
        itemCount: m.length,
        itemBuilder: (_, i) => ListTile(
          leading: Icon(sel == i ? Icons.radio_button_checked : Icons.radio_button_off, color: Colors.teal),
          title: Text(m[i]['n']!),
          trailing: const Icon(Icons.volume_up, color: Colors.teal),
          onTap: () {
            setState(() => sel = i);
            p.play(UrlSource(m[i]['u']!));
          },
        ),
      ),
    );
  }
}
