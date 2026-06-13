import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    var androidInit = const AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    var initSettings = InitializationSettings(android: androidInit);

    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // PERBAIKAN FINAL: Menggunakan nama parameter 'settings' sesuai dokumentasi
    await plugin.initialize(settings: initSettings);
  }

  Future<void> showRadarNotification(String placeName) async {
    var androidDetails = const AndroidNotificationDetails(
      'radar_channel',
      'Radar Dimensi',
      channelDescription: 'Notifikasi saat berada di dekat situs sejarah',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
    );
    var details = NotificationDetails(android: androidDetails);

    await plugin.show(
      id: 0,
      title: 'Anomali Terdeteksi 🧭',
      body: 'Anda memasuki zona $placeName. Buka aplikasi untuk eksplorasi!',
      notificationDetails: details,
    );
  }

  Future<void> showMissionSuccessNotification() async {
    var androidDetails = const AndroidNotificationDetails(
      'mission_channel',
      'Pencapaian Misi',
      channelDescription: 'Notifikasi saat menyelesaikan misi sejarah',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
    );
    var details = NotificationDetails(android: androidDetails);

    await plugin.show(
      id: 1,
      title: 'Pusaka Diamankan! 🛡️',
      body: 'Misi selesai. Log Ekspedisi Anda telah diperbarui.',
      notificationDetails: details,
    );
  }

  Future<void> showReminderNotification() async {
    var androidDetails = const AndroidNotificationDetails(
      'reminder_channel',
      'Pengingat Ekspedisi',
      channelDescription: 'Notifikasi pengingat untuk melanjutkan penjelajahan',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
    );
    var details = NotificationDetails(android: androidDetails);

    await plugin.show(
      id: 2,
      title: 'Markas Memanggil 📡',
      body:
          'Mesin waktu siap digunakan. Lanjutkan penjelajahan sejarah Anda hari ini!',
      notificationDetails: details,
    );
  }
}
