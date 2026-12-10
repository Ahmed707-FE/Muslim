import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'azkar_data.dart';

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
      const Text('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      Text('$_c', style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold, color: Color(0xFF0F5132))),
      ElevatedButton(onPressed: () => setState(() => _c++), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F5132), padding: const EdgeInsets.all(40), shape: const CircleBorder()), child: const Text('سبّح', style: TextStyle(fontSize: 26, color: Colors.white))),
      TextButton(onPressed: () => setState(() => _c = 0), child: const Text('تصفير')),
    ]));
  }
}

class PrayerPage extends StatelessWidget {
  final Coordinates coords;
  final String status;
  final VoidCallback onRefresh;
  final AudioPlayer player;
  const PrayerPage({super.key, required this.coords, required this.status, required this.onRefresh, required this.player});
  @override
  Widget build(BuildContext context) {
    final t = PrayerTimes.today(coords, CalculationMethod.muslim_world_league.getParameters());
    String f(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final p = [['الفجر', f(t.fajr)], ['الظهر', f(t.dhuhr)], ['العصر', f(t.asr)], ['المغرب', f(t.maghrib)], ['العشاء', f(t.isha)]];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(color: Colors.green.shade50, child: ListTile(leading: const Icon(Icons.gps_fixed, color: Color(0xFF0F5132)), title: Text(status, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)), trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: onRefresh))),
      const SizedBox(height: 8),
      ...p.map((e) => Card(child: ListTile(leading: const Icon(Icons.mosque, color: Color(0xFF0F5132)), title: Text(e[0], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), trailing: Text(e[1], style: const TextStyle(fontSize: 18))))),
      const SizedBox(height: 12),
      ElevatedButton.icon(onPressed: () => player.stop(), style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700), icon: const Icon(Icons.volume_off, color: Colors.white), label: const Text('إيقاف صوت الأذان', style: TextStyle(color: Colors.white))),
    ]);
  }
}
