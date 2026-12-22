import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation(
          (await FlutterTimezone.getLocalTimezone()).identifier));
      await _plugin.initialize(
          settings: const InitializationSettings(
              android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      _ready = true;
    } catch (e) {
      debugPrint('Notif.init gagal: $e');
    }
  }

  static Future<void> requestPermissions() async {
    if (!_ready) return;
    try {
      await _android?.requestNotificationsPermission();
      await _android?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Notif.requestPermissions gagal: $e');
    }
  }

  static Future<void> sync(Task t) async {
    if (!_ready || t.id == null) return;
    await cancel(t.id!);
    final at = scheduleAt(t, DateTime.now());
    if (at == null) return;
    final d = t.dueAt!;
    final sameDay = d.year == at.year && d.month == at.month && d.day == at.day;
    final due = DateFormat(sameDay ? 'HH:mm' : 'EEE d MMM HH:mm', 'id_ID')
        .format(d);
    final note = t.note == null || t.note!.isEmpty ? '' : '\n${t.note}';
    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: t.id!,
          title: t.title,
          body: 'Jatuh tempo $due$note',
          scheduledDate: tz.TZDateTime.from(at, tz.local),
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                  'pengingat', 'Pengingat Tugas',
                  importance: Importance.high, priority: Priority.high)),
          androidScheduleMode: mode,
        );
    try {
      try {
        await schedule(AndroidScheduleMode.exactAllowWhileIdle);
      } on PlatformException catch (e) {
        if (e.code != 'exact_alarms_not_permitted') rethrow;
        await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      }
    } catch (e) {
      debugPrint('Notif.sync gagal: $e');
    }
  }

  static Future<void> cancel(int id) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('Notif.cancel gagal: $e');
    }
  }
}
