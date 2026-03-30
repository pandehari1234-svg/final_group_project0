import 'package:intl/intl.dart';

class AppFormatters {
  static String dateTime(DateTime value, String languageCode) {
    return DateFormat('EEE, d MMM yyyy HH:mm', languageCode).format(value);
  }

  static String time(DateTime value, String languageCode) {
    return DateFormat('HH:mm', languageCode).format(value);
  }

  static String dayName(DateTime value, String languageCode) {
    return DateFormat('EEE', languageCode).format(value);
  }

  static String countdown(Duration duration) {
    if (duration.isNegative) {
      return '00:00:00';
    }
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
