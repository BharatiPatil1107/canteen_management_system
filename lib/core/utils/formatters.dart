import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class Formatters {
  Formatters._();

  static String currency(double amount) {
    return '${AppConstants.currencySymbol}${amount.toStringAsFixed(2)}';
  }

  static String date(DateTime dt) {
    return DateFormat('EEE, MMM d, yyyy').format(dt);
  }

  static String shortDate(DateTime dt) {
    return DateFormat('MMM d').format(dt);
  }

  static String dateTime(DateTime dt) {
    return DateFormat('MMM d, h:mm a').format(dt);
  }

  static String timeOfDay(int hour, int minute) {
    final dt = DateTime(2026, 1, 1, hour, minute);
    return DateFormat('h:mm a').format(dt);
  }

  static String dateKey(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }
}
