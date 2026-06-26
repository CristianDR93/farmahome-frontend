import 'package:intl/intl.dart';

class DateHelpers {
  static String formatTime(String? time24) {
    if (time24 == null || time24.isEmpty) return '-';
    try {
      final parts = time24.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, hour, minute);
      return DateFormat.Hm().format(dt);
    } catch (_) {
      return time24;
    }
  }

  static String formatDate(String? date) {
    if (date == null || date.isEmpty) return '-';
    try {
      final dt = DateTime.parse(date);
      return DateFormat('dd/MM/yyyy').format(dt);
    } catch (_) {
      return date;
    }
  }

  static String formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return '-';
    try {
      final dt = DateTime.parse(dateTime);
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return dateTime;
    }
  }

  static String timeUntil(String? time24) {
    if (time24 == null || time24.isEmpty) return '-';
    try {
      final parts = time24.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final now = DateTime.now();
      var target = DateTime(now.year, now.month, now.day, hour, minute);
      if (target.isBefore(now)) {
        target = target.add(const Duration(days: 1));
      }
      final diff = target.difference(now);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      if (h > 0 && m > 0) return 'en ${h}h ${m}m';
      if (h > 0) return 'en ${h}h';
      return 'en ${m}m';
    } catch (_) {
      return '-';
    }
  }

  static bool isExpired(String? date) {
    if (date == null || date.isEmpty) return false;
    try {
      return DateTime.parse(date).isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  static bool isExpiringSoon(String? date, {int days = 30}) {
    if (date == null || date.isEmpty) return false;
    try {
      final exp = DateTime.parse(date);
      final now = DateTime.now();
      return exp.isAfter(now) && exp.isBefore(now.add(Duration(days: days)));
    } catch (_) {
      return false;
    }
  }
}
