import 'package:clock/clock.dart';
import 'package:clock_app/common/types/time.dart';
import 'package:clock_app/developer/logic/logger.dart';

// Calculates the DateTime when the provided `time` will next occur
DateTime getScheduleDateForTime(
  Time time, {
  DateTime? scheduleStartDate,
  int interval = 1,
}) {
  DateTime now = clock.now();

  // If a date has not been provided, assume it to be today
  DateTime scheduleDate = scheduleStartDate ?? now;
  DateTime alarmTime = DateTime(scheduleDate.year, scheduleDate.month,
      scheduleDate.day, time.hour, time.minute, time.second);

  while (!alarmTime.isAfter(now)) {
    // Step by calendar day, so the clock time survives daylight saving changes
    alarmTime = DateTime(alarmTime.year, alarmTime.month,
        alarmTime.day + interval, time.hour, time.minute, time.second);
  }

  return alarmTime;
}

// Calculates the DateTime when the provided `time` will next occur on the
// provided `weekday`
DateTime getWeeklyScheduleDateForTIme(Time time, int weekday,
    {bool Function(DateTime)? isExcluded}) {
  DateTime dateTime = getScheduleDateForTime(time);
  while (dateTime.weekday != weekday || (isExcluded?.call(dateTime) ?? false)) {
    dateTime = DateTime(dateTime.year, dateTime.month, dateTime.day + 1,
        time.hour, time.minute, time.second);
  }
  return dateTime;
}
