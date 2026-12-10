import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart' as intl; // أضف مكتبة intl في pubspec.yaml لتنسيق الوقت
import 'quran_screen.dart';
import 'azkar_data.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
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
        fontFamily: 'Arial', // يمكنك تغيير الخط لخط عربي مثل Cairo
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PrayerTimes? prayerTimes;
  bool isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    loadPrayerTimes();
  }

  Future<void> loadPrayerTimes() async {
    final times = await NotificationService.setupPrayerTimesWithGPS();
    setState(() {
      prayerTimes = times;
      isLoadingLocation = false;
    });
  }

  String formatTime(DateTime? time) {
    if (time == null) return '--:--';
    return intl.DateFormat('hh:mm a').format(time);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تطبيق المسلم المتكامل'),
          centerTitle: true,
          backgroundColor: Colors.teal.shade700,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // بطاقة مواقيت الصلاة بالـ GPS
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'مواقيت الصلاة حسب موقعك الحالي',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                      const Divider(),
                      isLoadingLocation
                          ? const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            )
                          : prayerTimes == null
                              ? TextButton.icon(
                                  onPressed: loadPrayerTimes,
                                  icon: const Icon(Icons.location_on),
                                  label: const Text('اضغط لتفعيل GPS وجلب المواقيت'),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _prayerColumn('الفجر', formatTime(prayerTimes!.fajr)),
                                    _prayerColumn('الظهر', formatTime(prayerTimes!.dhuhr)),
                                    _prayerColumn('العصر', formatTime(prayerTimes!.asr)),
                                    _prayerColumn('المغرب', formatTime(prayerTimes!.maghrib)),
                                    _prayerColumn('العشاء', formatTime(prayerTimes!.isha)),
                                  ],
                                ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // زر المصحف الكريم
              _menuCard(
                title: 'القرآن الكريم المجود',
                subtitle: 'قراءة بألوان التجويد واستماع لأشهر القراء',
                icon: Icons.menu_book_rounded,
                color: Colors.teal.shade700,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranScreen())),
              ),
              const SizedBox(height: 12),

              // أقسام الأذكار
              const Text('حصن المسلم والأذكار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.5,
                children: allAzkar.keys.map((category) {
                  return InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AzkarListScreen(categoryName: category, azkarList: allAzkar[category]!),
                      ),
                    ),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.spa, color: Colors.teal, size: 30),
                          const SizedBox(height: 8),
                          Text(category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _prayerColumn(String name, String time) {
    return Column(
      children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 4),
        Text(time, style: TextStyle(color: Colors.teal.shade900, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _menuCard({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// شاشة عرض الأذكار مع عداد التسبيح التفاعلي
class AzkarListScreen extends StatefulWidget {
  final String categoryName;
  final List<ZekrModel> azkarList;

  const AzkarListScreen({super.key, required this.categoryName, required this.azkarList});

  @override
  State<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends State<AzkarListScreen> {
  late List<int> remainingCounts;

  @override
  void initState() {
    super.initState();
    remainingCounts = widget.azkarList.map((z) => z.count).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.categoryName), backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: widget.azkarList.length,
          itemBuilder: (context, index) {
            final zekr = widget.azkarList[index];
            final count = remainingCounts[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: InkWell(
                onTap: () {
                  if (count > 0) {
                    setState(() => remainingCounts[index]--);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(zekr.text, style: const TextStyle(fontSize: 18, height: 1.6)),
                      if (zekr.reward.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(zekr.reward, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                      ],
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: count == 0 ? Colors.grey : Colors.teal,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
