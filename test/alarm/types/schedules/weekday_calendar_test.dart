import 'package:clock/clock.dart';
import 'package:clock_app/alarm/data/alarm_settings_schema.dart';
import 'package:clock_app/alarm/types/schedules/weekly_alarm_schedule.dart';
import 'package:clock_app/common/types/time.dart';
import 'package:clock_app/settings/types/setting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Thursday 24 December 2026
  final now = DateTime(2026, 12, 24, 12);
  const time = Time(hour: 6, minute: 30);
  const weekdays = [1, 2, 3];

  late ToggleSetting<int> weekdaySetting;
  late DateOverridesSetting overrides;
  late WeeklyAlarmSchedule schedule;

  setUp(() {
    weekdaySetting = alarmSettingsSchema.getSetting("Week Days").copy()
        as ToggleSetting<int>;
    // Monday to Wednesday
    weekdaySetting.setValueWithoutNotify(
        [true, true, true, false, false, false, false]);
    overrides = alarmSettingsSchema.getSetting("Weekday Calendar").copy()
        as DateOverridesSetting;
    schedule =
        WeeklyAlarmSchedule(weekdaySetting, overridesSetting: overrides);
  });

  Future<DateTime?> next() => withClock(Clock.fixed(now), () async {
        await schedule.schedule(time, 'test');
        return schedule.currentScheduleDateTime;
      });

  void tap(DateTime date) => overrides
      .setValueWithoutNotify(overrides.toggled(date, weekdays));

  test('rings on the next chosen weekday', () async {
    expect(await next(), DateTime(2026, 12, 28, 6, 30));
  });

  test('skips a removed Monday', () async {
    tap(DateTime(2026, 12, 28));
    expect(await next(), DateTime(2026, 12, 29, 6, 30));
  });

  test('rings on an added Thursday', () async {
    tap(DateTime(2026, 12, 31));
    tap(DateTime(2026, 12, 28));
    tap(DateTime(2026, 12, 29));
    tap(DateTime(2026, 12, 30));
    expect(await next(), DateTime(2026, 12, 31, 6, 30));
  });

  test('tapping twice restores the date', () {
    tap(DateTime(2026, 12, 28));
    tap(DateTime(2026, 12, 28));
    tap(DateTime(2026, 12, 31));
    tap(DateTime(2026, 12, 31));
    expect(overrides.value, isEmpty);
  });
}
