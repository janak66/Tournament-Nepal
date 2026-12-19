import 'package:intl/intl.dart';
import '../config/app_config.dart';

/// Utilities for formatting dates and times in Nepal Standard Time (Asia/Kathmandu, UTC+5:45).
class NptTime {
  NptTime._();

  static DateTime toNpt(DateTime dt) {
    final utc = dt.toUtc();
    return utc.add(AppConfig.nptOffset);
  }

  static DateTime nowNpt() => toNpt(DateTime.now());

  static String formatDate(DateTime dt) {
    final npt = toNpt(dt);
    return DateFormat('MMM d, yyyy').format(npt);
  }

  static String formatTime(DateTime dt) {
    final npt = toNpt(dt);
    return '${DateFormat('h:mm a').format(npt)} (NPT)';
  }

  static String formatDateTime(DateTime dt) {
    final npt = toNpt(dt);
    return '${DateFormat('MMM d, yyyy • h:mm a').format(npt)} (NPT)';
  }

  static String formatShortDateTime(DateTime dt) {
    final npt = toNpt(dt);
    return '${DateFormat('MMM d • h:mm a').format(npt)} NPT';
  }

  static String timeUntil(DateTime target) {
    final diff = target.toUtc().difference(DateTime.now().toUtc());
    if (diff.isNegative) return 'Started';
    if (diff.inDays > 0) return 'In ${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) return 'In ${diff.inHours}h ${diff.inMinutes % 60}m';
    if (diff.inMinutes > 0) return 'In ${diff.inMinutes}m';
    return 'Starting soon';
  }
}
