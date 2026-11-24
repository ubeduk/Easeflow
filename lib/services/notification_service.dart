import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await initialize();
  }

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint("Notification tapped: ${details.payload}");
      },
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // --- CANCEL ALL NOTIFICATIONS WHEN TOGGLE IS OFF ---
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  // --- 1. INSTANT WELCOME NOTIFICATION (MAX 3-4 WORDS) ---
  static Future<void> showInstantWelcomeNotification() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isEnabled = prefs.getBool('isNotificationsEnabled') ?? true;
    if (!isEnabled) return; // Do not fire if toggle is OFF

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'easeflow_welcome_channel',
      'Welcome Notifications',
      channelDescription: 'Instant welcome & status alerts',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    await _notificationsPlugin.show(
      1,
      'EaseFlow 🌸',
      'Welcome to EaseFlow ✨', // 3-4 words max
      const NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails()),
    );
  }

  // --- 2. INSTANT PHASE NOTIFICATION (MAX 3-4 WORDS) ---
  static Future<void> showCurrentPhaseNotification(DateTime lastPeriodDate) async {
    final prefs = await SharedPreferences.getInstance();
    final bool isEnabled = prefs.getBool('isNotificationsEnabled') ?? true;
    if (!isEnabled) return; // Do not fire if toggle is OFF

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime periodStart = DateTime(lastPeriodDate.year, lastPeriodDate.month, lastPeriodDate.day);

    final int difference = today.difference(periodStart).inDays;
    int cycleDay = (difference % 28) + 1;
    if (cycleDay <= 0) cycleDay += 28;

    String phaseText = '';

    if (cycleDay <= 5) {
      phaseText = 'Menstruation Phase 🩸';
    } else if (cycleDay <= 12) {
      phaseText = 'Follicular Phase 🌿';
    } else if (cycleDay <= 16) {
      phaseText = 'Ovulation Phase ⚡';
    } else {
      phaseText = 'Luteal Phase 🌙';
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'easeflow_phase_channel',
      'Current Phase Alerts',
      channelDescription: 'Real-time phase updates for today',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    await _notificationsPlugin.show(
      2,
      'EaseFlow 🌸',
      phaseText, // 2-3 words max
      const NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails()),
    );
  }

  // --- 3. SCHEDULE CYCLE NOTIFICATIONS (MAX 3-4 WORDS) ---
  static Future<void> scheduleCycleNotifications(DateTime lastPeriodDate) async {
    final prefs = await SharedPreferences.getInstance();
    final bool isEnabled = prefs.getBool('isNotificationsEnabled') ?? true;
    if (!isEnabled) {
      await cancelAllNotifications();
      return;
    }

    await _scheduleDailyEveningPrompt();

    final DateTime upcomingPeriodStart = lastPeriodDate.add(const Duration(days: 28));
    final DateTime upcomingPeriodAlertDate = upcomingPeriodStart.subtract(const Duration(days: 2));
    final DateTime ovulationDate = lastPeriodDate.add(const Duration(days: 12));
    final DateTime lutealDate = lastPeriodDate.add(const Duration(days: 17));

    // A. Upcoming Period
    _scheduleSingleNotification(
      id: 101,
      title: 'EaseFlow 🌸',
      body: 'Period starts soon 💖',
      scheduledDate: _getTZDateTime(upcomingPeriodAlertDate, 9, 0),
    );

    // B. Period Start
    _scheduleSingleNotification(
      id: 102,
      title: 'EaseFlow 💖',
      body: 'Day 1 Period 🩸',
      scheduledDate: _getTZDateTime(upcomingPeriodStart, 8, 0),
    );

    // C. Ovulation
    _scheduleSingleNotification(
      id: 103,
      title: 'EaseFlow ⚡',
      body: 'Ovulation Phase today ✨',
      scheduledDate: _getTZDateTime(ovulationDate, 9, 0),
    );

    // D. Luteal
    _scheduleSingleNotification(
      id: 104,
      title: 'EaseFlow 🌿',
      body: 'Luteal Phase today 🌸',
      scheduledDate: _getTZDateTime(lutealDate, 9, 0),
    );
  }

  static Future<void> _scheduleSingleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'easeflow_cycle_channel',
      'Cycle Reminders',
      channelDescription: 'Notifications for period predictions',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // --- 4. EVENING CHECK-IN (MAX 3-4 WORDS) ---
  static Future<void> _scheduleDailyEveningPrompt() async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      20,
      0,
    );

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'easeflow_daily_channel',
      'Daily Wellness',
      channelDescription: 'Daily check-in prompts',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );

    await _notificationsPlugin.zonedSchedule(
      201,
      'EaseFlow 🌸',
      'Evening Check-in ✨', // 2 words
      scheduledTime,
      const NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static tz.TZDateTime _getTZDateTime(DateTime date, int hour, int minute) {
    return tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
  }
}