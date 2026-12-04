import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'store.dart';

/// Set once at startup so screens can schedule notifications.
FlutterLocalNotificationsPlugin? notifier;

/// Optional extras, all on by default but switchable in Settings > Look and extras.
bool extraOn(Store p, String key, {bool def = true}) => p.getBool('x_$key') ?? def;

const _extraDetails = NotificationDetails(
  android: AndroidNotificationDetails('extras', 'Gentle check-ins', channelDescription: 'Backup reminders', importance: Importance.defaultImportance, priority: Priority.defaultPriority),
  iOS: DarwinNotificationDetails(),
);

/// Monthly backup nudge (id 310).
Future<void> scheduleExtras(FlutterLocalNotificationsPlugin n, Store p) async {
  if (kIsWeb) return;
  try {
    await n.cancel(310);
    final now = tz.TZDateTime.now(tz.local);
    if (extraOn(p, 'backup') && !backupNudgeSilenced(p)) {
      final t = tz.TZDateTime(tz.local, now.year, now.month, now.day, 12, 0).add(const Duration(days: 30));
      await n.zonedSchedule(310, 'Back up your data?', 'Your data lives only on this phone. Export a copy so it is never lost.', t, _extraDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
    }
  } catch (_) {}
}

bool backupNudgeSilenced(Store p) => p.cloudOn;
