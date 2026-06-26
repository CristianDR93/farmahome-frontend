import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/receta.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
  }

  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  static Future<void> scheduleReceta(RecetaModel receta) async {
    if (!receta.activa) return;

    await cancelReceta(receta.id);

    final parts = receta.horaPrimeraToma.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final intervalHours = receta.frecuenciaHoras;
    final totalNotifications = (24 * 7) ~/ intervalHours;

    for (var i = 0; i < totalNotifications; i++) {
      final notificationDate = scheduledDate.add(Duration(hours: intervalHours * i));

      if (receta.fechaFin != null) {
        final fechaFin = DateTime.parse(receta.fechaFin!);
        if (notificationDate.isAfter(fechaFin)) break;
      }

      final id = receta.id * 1000 + i;
      await _plugin.zonedSchedule(
        id,
        'Hora de tomar ${receta.nombreMedicamento}',
        '${receta.dosisCantidad} ${receta.dosisUnidad}${receta.dosisNota != null ? " - ${receta.dosisNota}" : ""}',
        notificationDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'recetas_channel',
            'Recordatorios de recetas',
            channelDescription: 'Notificaciones de proximas tomas de medicacion',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: intervalHours == 24
            ? DateTimeComponents.time
            : null,
      );
    }
  }

  static Future<void> cancelReceta(int recetaId) async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final notification in pending) {
      if (notification.id ~/ 1000 == recetaId) {
        await _plugin.cancel(notification.id);
      }
    }
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  static Future<List<PendingNotificationRequest>> getPending() async {
    return await _plugin.pendingNotificationRequests();
  }
}
