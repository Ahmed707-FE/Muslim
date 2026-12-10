import 'dart:math';
import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';
import 'azkar_data.dart';

const String azkarTaskName = "periodicAzkarTask";

// دالة تعمل في الخلفية كل نصف ساعة
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == azkarTaskName) {
      final randomZekr = shortAzkarNotifications[Random().nextInt(shortAzkarNotifications.length)];
      await NotificationService.showInstantNotification('فَذَكِّرْ', randomZekr);
    }
    return Future.value(true);
  });
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);

    // تفعيل المهام الدورية في الخلفية (كل 30 دقيقة)
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    await Workmanager().registerPeriodicTask(
      "1",
      azkarTaskName,
      frequency: const Duration(minutes: 30),
    );
  }

  static Future<void> showInstantNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'azkar_channel',
      'إشعارات الأذكار',
      importance: Importance.high,
      priority: Priority.high,
    );
    await _notifications.show(Random().nextInt(1000), title, body, const NotificationDetails(android: androidDetails));
  }

  // جلب الموقع وحساب مواقيت الصلاة وجدولة الأذان
  static Future<PrayerTimes?> setupPrayerTimesWithGPS() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    final myCoordinates = Coordinates(position.latitude, position.longitude);
    
    // يمكنك تغيير طريقة الحساب حسب الدولة (مثلاً: CalculationMethod.dubai أو muslim_world_league)
    final params = CalculationMethod.dubai.getParameters();
    params.madhab = Madhab.shafi;

    final prayerTimes = PrayerTimes.today(myCoordinates, params);

    // جدولة إشعارات الصلوات الخمس
    _scheduleAdhan(1, 'صلاة الفجر', prayerTimes.fajr);
    _scheduleAdhan(2, 'صلاة الظهر', prayerTimes.dhuhr);
    _scheduleAdhan(3, 'صلاة العصر', prayerTimes.asr);
    _scheduleAdhan(4, 'صلاة المغرب', prayerTimes.maghrib);
    _scheduleAdhan(5, 'صلاة العشاء', prayerTimes.isha);

    return prayerTimes;
  }

  static Future<void> _scheduleAdhan(int id, String prayerName, DateTime time) async {
    if (time.isBefore(DateTime.now())) return; // تجاهل الصلوات التي فات وقتها اليوم

    // ملاحظة: ضع ملف صوت الأذان باسم adhan.mp3 داخل مجلد android/app/src/main/res/raw/
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'adhan_channel',
      'تنبيهات الأذان',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('adhan'),
      playSound: true,
    );

    await _notifications.zonedSchedule(
      id,
      'حان الآن موعد $prayerName',
      'حي على الصلاة.. حي على الفلاح',
      tz.TZDateTime.from(time, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
