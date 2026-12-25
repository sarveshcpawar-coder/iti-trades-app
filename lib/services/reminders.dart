import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Notifications the phone shows by itself at set times, without internet.
abstract class Reminders {
  /// Asks the person to allow notifications. False when they say no.
  Future<bool> ask();

  /// Replaces every waiting reminder with one at each of [times].
  Future<void> plan(List<DateTime> times);
}

class PhoneReminders implements Reminders {
  final _phone = FlutterLocalNotificationsPlugin();
  Future<bool?>? _ready;

  /// Null where this does not work: in a browser.
  static Reminders? get orNone => kIsWeb ? null : PhoneReminders();

  Future<bool?> _start() => _ready ??= _phone.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_reminder'),
    ),
  );

  @override
  Future<bool> ask() async {
    await _start();
    final android = _phone
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> plan(List<DateTime> times) async {
    await _start();
    await _phone.cancelAllPendingNotifications();
    for (final (i, t) in times.indexed) {
      await _phone.zonedSchedule(
        id: i + 1,
        title: 'Attendance not marked yet',
        body: "Tap to mark today's attendance.",
        // The moment itself is exact, so the time zone file is not needed.
        scheduledDate: tz.TZDateTime.from(t, tz.UTC),
        // A few minutes late is fine, and needs no special permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'attendance',
            'Attendance reminder',
            channelDescription: 'On working days when it is not marked yet',
          ),
        ),
      );
    }
  }
}
