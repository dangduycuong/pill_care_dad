import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AlarmService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    // SỬA Ở ĐÂY: Thêm tên tham số "settings:"
    await _notifications.initialize(settings: initSettings);

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  static Future<void> scheduleDailyAlarm({
    required int hour,
    required int minute,
    required String medName,
    required String dosage,
  }) async {
    await _notifications.cancelAll();

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'daily_med_channel',
      'Nhắc uống thuốc hàng ngày',
      channelDescription: 'Thông báo nhắc giờ uống thuốc điều trị',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
    );

    // SỬA Ở ĐÂY: Dùng đầy đủ Named Arguments theo chuẩn mới
    await _notifications.zonedSchedule(
      id: 0,
      title: '⏰ Đến giờ uống thuốc rồi bố ơi!',
      body: 'Thuốc: $medName - Liều lượng: $dosage',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
