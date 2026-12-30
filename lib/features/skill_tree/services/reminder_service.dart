import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const int _dailyReminderId = 1001;
  static const String _channelId = 'streak_reminders';
  static const String _channelName = 'Streak Reminders';
  static const String _channelDesc =
      'Daily evening nudge when your skill tree streak is at risk.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (e) {
      debugPrint('ReminderService init skipped: $e');
    }
  }

  Future<bool> requestPermission() async {
    await init();
    if (!_initialized) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('ReminderService permission error: $e');
      return false;
    }
  }

  Future<void> cancelReminder() async {
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _dailyReminderId);
    } catch (e) {
      debugPrint('ReminderService cancel error: $e');
    }
  }

  Future<void> syncDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
    SkillTreeModel? activeTree,
  }) async {
    if (!enabled || activeTree == null) {
      await cancelReminder();
      return;
    }
    await init();
    if (!_initialized) return;

    try {
      final now = tz.TZDateTime.now(tz.local);
      final todayIso = formatIsoDate(now);
      final checkedInToday = activeTree.lastPracticeDate == todayIso;

      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      // Skip today if the reminder time already passed OR streak is already safe today.
      if (checkedInToday || !scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final streak = activeTree.currentStreak;
      final title = streak > 0
          ? 'Keep your ${streak}d streak alive!'
          : 'Time to level up "${activeTree.name}"';
      final body = streak > 0
          ? 'Check in on "${activeTree.name}" today before midnight to protect your streak.'
          : 'Log a quick check-in or focus session on one skill today.';

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.cancel(id: _dailyReminderId);
      await _plugin.zonedSchedule(
        id: _dailyReminderId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('ReminderService schedule error: $e');
    }
  }
}
