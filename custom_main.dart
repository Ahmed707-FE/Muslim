void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await NotificationService.setupPrayerTimesWithGPS();
  runApp(const MyApp());
}
