import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'log_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Request notification permission
      final status = await Permission.notification.request();
      if (status != PermissionStatus.granted) {
        LogService.warning('Notification permission denied');
        return;
      }

      // Initialize Android settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // Initialize iOS settings
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _initialized = true;
      LogService.info('Notification service initialized successfully');
    } catch (e) {
      LogService.error('Failed to initialize notification service', e);
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    LogService.info('Notification tapped: ${response.payload}');
    // Handle notification tap - could navigate to specific habit or dashboard
  }

  static Future<void> scheduleHabitReminder({
    required int habitId,
    required String habitName,
    required String reminderTime,
  }) async {
    try {
      if (!_initialized) {
        await initialize();
      }

      // Parse reminder time (format: "HH:mm")
      final timeParts = reminderTime.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      // Cancel existing notifications for this habit
      await cancelHabitReminder(habitId);

      // Schedule daily notification
      await _notifications.zonedSchedule(
        habitId,
        'Habit Reminder',
        'Time to complete: $habitName',
        tz.TZDateTime.from(_nextInstanceOfTime(hour, minute), tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'habit_reminders',
            'Habit Reminders',
            channelDescription: 'Daily reminders for your habits',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'habit_$habitId',
      );

      LogService.info('Scheduled reminder for habit $habitId at $reminderTime');
    } catch (e) {
      LogService.error('Failed to schedule reminder for habit $habitId', e);
    }
  }

  static Future<void> cancelHabitReminder(int habitId) async {
    try {
      await _notifications.cancel(habitId);
      LogService.info('Cancelled reminder for habit $habitId');
    } catch (e) {
      LogService.error('Failed to cancel reminder for habit $habitId', e);
    }
  }

  static Future<void> cancelAllReminders() async {
    try {
      await _notifications.cancelAll();
      LogService.info('Cancelled all habit reminders');
    } catch (e) {
      LogService.error('Failed to cancel all reminders', e);
    }
  }

  static Future<List<PendingNotificationRequest>>
  getPendingNotifications() async {
    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      LogService.error('Failed to get pending notifications', e);
      return [];
    }
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      if (!_initialized) {
        await initialize();
      }

      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'instant_notifications',
            'Instant Notifications',
            channelDescription: 'Instant notifications for habit tracking',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );

      LogService.info('Showed instant notification: $title');
    } catch (e) {
      LogService.error('Failed to show instant notification', e);
    }
  }
}

// Helper function to calculate next instance of time
DateTime _nextInstanceOfTime(int hour, int minute) {
  final now = DateTime.now();
  var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
  }

  return scheduledDate;
}
