import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'task.dart';

DateTime? scheduleAt(Task t, DateTime now) {
  final r = reminderTime(t);
  return t.id == null || t.done || r == null || !r.isAfter(now) ? null : r;
}

class Notif {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(
        (await FlutterTimezone.getLocalTimezone()).identifier));
    await _plugin.initialize(
        settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    _ready = true;
  }

  static Future<void> requestPermissions() async {
    if (!_ready) return;
    await _android?.requestNotificationsPermission();
    await _android?.requestExactAlarmsPermission();
  }

  static Future<void> sync(Task t) async {
    if (!_ready || t.id == null) return;
    await cancel(t.id!);
    final at = scheduleAt(t, DateTime.now());
    if (at == null) return;
    final due = DateFormat('HH:mm').format(t.dueAt!);
    final note = t.note == null || t.note!.isEmpty ? '' : '\n${t.note}';
    await _plugin.zonedSchedule(
      id: t.id!,
      title: t.title,
      body: 'Jatuh tempo $due$note',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('pengingat', 'Pengingat Tugas',
              importance: Importance.high, priority: Priority.high)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> cancel(int id) async {
    if (_ready) await _plugin.cancel(id: id);
  }
}
