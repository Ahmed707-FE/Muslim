import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:adhan/adhan.dart';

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
    final screens = [const QuranIndexPage(), const AzkarPage(), const TasbihPage(), const PrayerPage()];
    return Scaffold(
      appBar: AppBar(title: const Text('مسلم - رفيقك اليومي', style: TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), centerTitle: true),
      body: screens[_idx],
      bottomNavigationBar: NavigationBar(selectedIndex: _idx, onDestinationSelected: (v) => setState(() => _idx = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
        NavigationDestination(icon: Icon(Icons.wb_sunny), label: 'الأذكار'),
        NavigationDestination(icon: Icon(Icons.fingerprint), label: 'السبحة'),
        NavigationDestination(icon: Icon(Icons.mosque), label: 'المواقيت'),
      ]),
    );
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
      Padding(padding: const EdgeInsets.all(8), child: TextField(decoration: const InputDecoration(hintText: 'بحث عن سورة...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()), onChanged: (v) => setState(() => _q = v))),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        final s = list[i];
        return ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFF0F5132), child: Text('$s', style: const TextStyle(color: Colors.white))),
          title: Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          subtitle: Text('آياتها: ${quran.getVerseCount(s)}'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
            appBar: AppBar(title: Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), iconTheme: const IconThemeData(color: Colors.white)),
            body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Text(List.generate(quran.getVerseCount(s), (v) => '${quran.getVerse(s, v + 1)} ﴿${v + 1}﴾').join(' '), textAlign: TextAlign.justify, style: const TextStyle(fontSize: 22, height: 2.0))),
          )))),
        );
      })),
    ]);
  }
}
class AzkarPage extends StatefulWidget {
  const AzkarPage({super.key});
  @override
  State<AzkarPage> createState() => _AzkarPageState();
}

class _AzkarPageState extends State<AzkarPage> {
  String _cat = 'الصباح';
  final _items = [
    {'c': 'الصباح', 't': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.', 'n': 1},
    {'c': 'الصباح', 't': 'اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ...', 'n': 1},
    {'c': 'الصباح', 't': 'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ.', 'n': 3},
    {'c': 'المساء', 't': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ.', 'n': 1},
    {'c': 'المساء', 't': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.', 'n': 3},
    {'c': 'النوم', 't': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.', 'n': 1},
  ];
  @override
  Widget build(BuildContext context) {
    final list = _items.where((e) => e['c'] == _cat).toList();
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: ['الصباح', 'المساء', 'النوم'].map((c) => Padding(padding: const EdgeInsets.all(6), child: ChoiceChip(label: Text(c), selected: _cat == c, onSelected: (_) => setState(() => _cat = c)))).toList()),
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: list.length, itemBuilder: (ctx, i) {
        final item = list[i];
        return Card(child: ListTile(onTap: () { if ((item['n'] as int) > 0) setState(() => item['n'] = (item['n'] as int) - 1); }, title: Text(item['t'] as String, style: const TextStyle(fontSize: 18)), trailing: CircleAvatar(backgroundColor: const Color(0xFF0F5132), child: Text('${item['n']}', style: const TextStyle(color: Colors.white)))));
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
      const Text('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      Text('$_c', style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
      ElevatedButton(onPressed: () => setState(() => _c++), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132), padding: const EdgeInsets.all(40), shape: const CircleBorder()), child: const Text('سبّح', style: TextStyle(fontSize: 26, color: Colors.white))),
      TextButton(onPressed: () => setState(() => _c = 0), child: const Text('تصفير')),
    ]));
  }
}

class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final t = PrayerTimes.today(Coordinates(25.2048, 55.2708), CalculationMethod.dubai.getParameters());
    String f(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final p = [['الفجر', f(t.fajr)], ['الظهر', f(t.dhuhr)], ['العصر', f(t.asr)], ['المغرب', f(t.maghrib)], ['العشاء', f(t.isha)]];
    return ListView(padding: const EdgeInsets.all(16), children: p.map((e) => Card(child: ListTile(leading: const Icon(Icons.mosque, color: Color(0xFF0F5132)), title: Text(e[0], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), trailing: Text(e[1], style: const TextStyle(fontSize: 18))))).toList());
  }
}
