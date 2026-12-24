import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Tells you when a rest is over, also while the phone is locked.
abstract interface class RestAlert {
  /// Whether an alert would arrive, and on time.
  Future<bool> isAllowed();

  /// Asks for what is missing. This can open the phone's settings.
  Future<bool> askPermission();

  /// Replaces any alert set before.
  Future<void> schedule(DateTime at, {required String next});

  Future<void> cancel();
}

class NotificationRestAlert implements RestAlert {
  static const _id = 1;

  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_rest'),
      // Asked for at the first rest instead, when it is clear what it is for.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> isAllowed() async {
    await _ready;
    if (Platform.isAndroid) {
      return (await _android!.areNotificationsEnabled() ?? false) &&
          (await _android!.canScheduleExactNotifications() ?? false);
    }
    return (await _ios!.checkPermissions())?.isEnabled ?? false;
  }

  @override
  Future<bool> askPermission() async {
    await _ready;
    if (Platform.isAndroid) {
      if (!await _askOrOpenSettings(
        () => _android!.requestNotificationsPermission(),
      )) {
        return false;
      }
      if (!(await _android!.canScheduleExactNotifications() ?? false)) {
        await _android!.requestExactAlarmsPermission();
      }
    } else {
      await _askOrOpenSettings(
        () => _ios!.requestPermissions(alert: true, sound: true),
      );
    }
    return isAllowed();
  }

  /// After a few refusals the phone answers no without asking. A no that comes
  /// back faster than anyone could tap means that, and then only settings help.
  Future<bool> _askOrOpenSettings(Future<bool?> Function() ask) async {
    final watch = Stopwatch()..start();
    final allowed = await ask() ?? false;
    if (!allowed && watch.elapsedMilliseconds < 400) {
      await _plugin.openAppNotificationSettings();
    }
    return allowed;
  }

  @override
  Future<void> schedule(DateTime at, {required String next}) async {
    await cancel();
    if (!at.isAfter(DateTime.now())) return;
    if (!await isAllowed()) return;
    await _plugin.zonedSchedule(
      id: _id,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      title: 'Rest is over',
      body: next,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'rest',
          'Rest timer',
          channelDescription: 'Tells you when your rest is over',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel() async {
    await _ready;
    await _plugin.cancel(id: _id);
  }
}
