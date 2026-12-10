import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:adhan/adhan.dart';

void main() => runApp(const MuslimProApp());

class MuslimProApp extends StatelessWidget {
  const MuslimProApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مسلم - رفيقك اليومي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F5132)),
        useMaterial3: true,
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainScreen()),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  final _screens = const [QuranIndexPage(), AzkarPage(), TasbihPage(), PrayerPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مسلم - رفيقك اليومي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F5132),
        centerTitle: true,
      ),
      body: _screens[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (v) => setState(() => _idx = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
          NavigationDestination(icon: Icon(Icons.wb_sunny), label: 'الأذكار'),
          NavigationDestination(icon: Icon(Icons.fingerprint), label: 'السبحة'),
          NavigationDestination(icon: Icon(Icons.mosque), label: 'المواقيت'),
        ],
      ),
    );
  }
}

class QuranIndexPage extends StatefulWidget {
  const QuranIndexPage({super.key});
  @override
  State<QuranIndexPage> createState() => _QuranIndexPageState();
}

class _QuranIndexPageState extends State<QuranIndexPage> {
  String _search = '';
  @override
  Widget build(BuildContext context) {
    final surahs = List.generate(114, (i) => i + 1).where((n) => quran.getSurahNameArabic(n).contains(_search)).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: TextField(
            decoration: const InputDecoration(hintText: 'ابحث عن اسم السورة...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: surahs.length,
            itemBuilder: (ctx, i) {
              final s = surahs[i];
              return ListTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFF0F5132), child: Text('$s', style: const TextStyle(color: Colors.white))),
                title: Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: Text('عدد الآيات: ${quran.getVerseCount(s)} • ${quran.getPlaceOfRevelation(s) == 'Makkah' ? 'مكية' : 'مدنية'}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: SurahReadPage(surahNumber: s)))),
              );
            },
          ),
        ),
      ],
    );
  }
}

class SurahReadPage extends StatelessWidget {
  final int surahNumber;
  const SurahReadPage({super.key, required this.surahNumber});
  @override
  Widget build(BuildContext context) {
    final count = quran.getVerseCount(surahNumber);
    final verses = List.generate(count, (i) => '${quran.getVerse(surahNumber, i + 1)} ﴿${i + 1}﴾').join(' ');
    return Scaffold(
      appBar: AppBar(title: Text('سورة ${quran.getSurahNameArabic(surahNumber)}', style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), iconTheme: const IconThemeData(color: Colors.white)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            if (surahNumber != 1 && surahNumber != 9)
              const Padding(padding: EdgeInsets.only(bottom: 16), child: Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F5132)))),
            Text(verses, textAlign: TextAlign.justify, style: const TextStyle(fontSize: 22, height: 2.0)),
          ],
        ),
      ),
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
  final List<Map<String, dynamic>> _items = [
    {'c': 'الصباح', 't': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', 'n': 1},
    {'c': 'الصباح', 't': 'اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لا يَغْفِرُ الذُّنُوبَ إِلا أَنْتَ.', 'n': 1},
    {'c': 'الصباح', 't': 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.', 'n': 3},
    {'c': 'الصباح', 't': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالإِسْلامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.', 'n': 3},
    {'c': 'المساء', 't': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', 'n': 1},
    {'c': 'المساء', 't': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 'n': 3},
    {'c': 'النوم', 't': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.', 'n': 1},
    {'c': 'النوم', 't': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.', 'n': 3},
    {'c': 'بعد الصلاة', 't': 'أَسْتَغْفِرُ اللَّهَ (ثَلاثًا) اللَّهُمَّ أَنْتَ السَّلامُ وَمِنْكَ السَّلامُ، تَبَارَكْتَ يَا ذَا الْجَلالِ وَالإِكْرَامِ.', 'n': 1},
    {'c': 'بعد الصلاة', 't': 'سُبْحَانَ اللَّهِ (33) وَالْحَمْدُ لِلَّهِ (33) وَاللَّهُ أَكْبَرُ (33).', 'n': 1},
  ];

  @override
  Widget build(BuildContext context) {
    final list = _items.where((e) => e['c'] == _cat).toList();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: ['الصباح', 'المساء', 'النوم', 'بعد الصلاة'].map((c) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(label: Text('أذكار $c'), selected: _cat == c, onSelected: (_) => setState(() => _cat = c)),
            )).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final item = list[i];
              return Card(
                color: item['n'] == 0 ? Colors.green.shade50 : null,
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () { if (item['n'] > 0) setState(() => item['n']--); },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(item['t'], style: const TextStyle(fontSize: 18, height: 1.6)),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Chip(
                            backgroundColor: item['n'] == 0 ? Colors.green : const Color(0xFF0F5132),
                            label: Text(item['n'] == 0 ? 'مكتمل ✔' : 'اضغط للتكرار: ${item['n']}', style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});
  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int _count = 0;
  String _phrase = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ';
  final _phrases = ['سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ', 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 'لا إِلَهَ إِلا اللَّهُ'];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DropdownButton<String>(
          value: _phrase,
          items: _phrases.map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))).toList(),
          onChanged: (v) => setState(() { _phrase = v!; _count = 0; }),
        ),
        const SizedBox(height: 24),
        Text('$_count', style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => setState(() => _count++),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132), padding: const EdgeInsets.all(45), shape: const CircleBorder()),
          child: const Text('سبّح', style: TextStyle(fontSize: 28, color: Colors.white)),
        ),
        const SizedBox(height: 20),
