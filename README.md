import 'package:flutter/material.dart';
void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Directionality(textDirection: TextDirection.rtl, child: Home())));
class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> {
  int i = 0, c = 0;
  final z = ['أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ', 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ عَدَدَ خَلْقِهِ'];
  final q = ['بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴿١﴾ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ﴿٢﴾ الرَّحْمَٰنِ الرَّحِيمِ ﴿٣﴾ مَالِكِ يَوْمِ الدِّينِ ﴿٤﴾ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ﴿٥﴾ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ﴿٦﴾ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ ﴿٧﴾', 'قُلْ هُوَ اللَّهُ أَحَدٌ ﴿١﴾ اللَّهُ الصَّمَدُ ﴿٢﴾ لَمْ يَلِدْ وَلَمْ يُولَدْ ﴿٣﴾ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ ﴿٤﴾'];
  @override
  Widget build(BuildContext context) {
    final pages = [
      ListView(padding: const EdgeInsets.all(16), children: z.map((e) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(e, style: const TextStyle(fontSize: 20))))).toList()),
      ListView(padding: const EdgeInsets.all(16), children: q.map((e) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(e, style: const TextStyle(fontSize: 20))))).toList()),
      Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('$c', style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold)), const SizedBox(height: 20), ElevatedButton(onPressed: () => setState(() => c++), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132), padding: const EdgeInsets.all(35), shape: const CircleBorder()), child: const Text('سبّح', style: TextStyle(color: Colors.white, fontSize: 24))), TextButton(onPressed: () => setState(() => c = 0), child: const Text('تصفير'))])),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('مسلم - رفيقك اليومي', style: TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F5132), centerTitle: true),
      body: pages[i],
      bottomNavigationBar: BottomNavigationBar(currentIndex: i, onTap: (v) => setState(() => i = v), items: const [BottomNavigationBarItem(icon: Icon(Icons.wb_sunny), label: 'الأذكار'), BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'القرآن'), BottomNavigationBarItem(icon: Icon(Icons.fingerprint), label: 'السبحة')]),
    );
  }
}
