import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// ================= 1. بيانات الأذكار =================
class ZekrModel {
  final String text;
  final int count;
  final String reward;
  ZekrModel({required this.text, required this.count, this.reward = ''});
}

final Map<String, List<ZekrModel>> allAzkar = {
  'أذكار الصباح': [
    ZekrModel(
      text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 1,
    ),
    ZekrModel(
      text: 'اللَّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ',
      count: 1,
      reward: 'سيد الاستغفار: من قالها موقناً بها فمات من يومه دخل الجنة',
    ),
    ZekrModel(text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', count: 100, reward: 'حُطَّتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ'),
  ],
  'أذكار المساء': [
    ZekrModel(
      text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 1,
    ),
    ZekrModel(
      text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      count: 3,
      reward: 'لم يضره شيء في تلك الليلة',
    ),
  ],
  'أذكار بعد الصلاة': [
    ZekrModel(text: 'أَسْتَغْفِرُ اللَّهَ (ثَلاَثاً) اللَّهُمَّ أَنْتَ السَّلاَمُ، وَمِنْكَ السَّلاَمُ، تَبَارَكْتَ يَا ذَا الْجَلاَلِ وَالإِكْرَامِ', count: 1),
    ZekrModel(text: 'سُبْحَانَ اللَّهِ', count: 33),
    ZekrModel(text: 'الْحَمْدُ لِلَّهِ', count: 33),
    ZekrModel(text: 'اللَّهُ أَكْبَرُ', count: 33),
  ],
  'أذكار قبل النوم': [
    ZekrModel(text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', count: 1),
    ZekrModel(text: 'آية الكرسي: اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ...', count: 1, reward: 'لا يزال عليك من الله حافظ'),
  ],
};

final List<String> shortAzkarNotifications = [
  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
  'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
];

// ================= 2. خدمة الإشعارات والأذان =================
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);

    // جدولة 48 إشعاراً للأذكار (بمعدل ذكر كل 30 دقيقة على مدار 24 ساعة)
    await scheduleHalfHourlyAzkar();
  }

  static Future<void> scheduleHalfHourlyAzkar() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'azkar_channel', 'إشعارات الأذكار',
      importance: Importance.high, priority: Priority.high,
    );

    final now = DateTime.now();
    for (int i = 1; i <= 48; i++) {
      final scheduledTime = now.add(Duration(minutes: 30 * i));
      final zekr = shortAzkarNotifications[i % shortAzkarNotifications.length];
      await _notifications.zonedSchedule(
        100 + i,
        'فَذَكِّرْ',
        zekr,
        tz.TZDateTime.from(scheduledTime, tz.local),
        const NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  static Future<PrayerTimes?> setupPrayerTimesWithGPS() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    final myCoordinates = Coordinates(position.latitude, position.longitude);
    final params = CalculationMethod.dubai.getParameters();
    params.madhab = Madhab.shafi;

    final prayerTimes = PrayerTimes.today(myCoordinates, params);

    _scheduleAdhan(1, 'صلاة الفجر', prayerTimes.fajr);
    _scheduleAdhan(2, 'صلاة الظهر', prayerTimes.dhuhr);
    _scheduleAdhan(3, 'صلاة العصر', prayerTimes.asr);
    _scheduleAdhan(4, 'صلاة المغرب', prayerTimes.maghrib);
    _scheduleAdhan(5, 'صلاة العشاء', prayerTimes.isha);

    return prayerTimes;
  }

  static Future<void> _scheduleAdhan(int id, String prayerName, DateTime time) async {
    if (time.isBefore(DateTime.now())) return;
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'adhan_channel', 'تنبيهات الأذان',
      importance: Importance.max, priority: Priority.high, playSound: true,
    );

    await _notifications.zonedSchedule(
      id, 'حان الآن موعد $prayerName', 'حي على الصلاة.. حي على الفلاح',
      tz.TZDateTime.from(time, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}

// ================= 3. تشغيل التطبيق والصفحة الرئيسية =================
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
      theme: ThemeData(primarySwatch: Colors.teal),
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
    int hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    String period = time.hour >= 12 ? 'م' : 'ص';
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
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
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('مواقيت الصلاة حسب موقعك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                      const Divider(),
                      isLoadingLocation
                          ? const Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator())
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
              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranScreen())),
                child: Container(
                  padding: const EdgeInsets.all(20),
