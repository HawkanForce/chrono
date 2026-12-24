import 'package:clock_app/common/types/weekday.dart';
import 'package:clock_app/common/widgets/card_container.dart';
import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:clock_app/settings/types/setting.dart';
import 'package:clock_app/settings/types/setting_enable_condition.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

/// Collapsible calendar with the chosen weekdays preselected. Tapping a date
/// adds or removes that single day.
class WeekdayCalendarCard extends StatefulWidget {
  const WeekdayCalendarCard({
    super.key,
    required this.setting,
    this.showAsCard = false,
    this.onChanged,
  });

  final DateOverridesSetting setting;
  final bool showAsCard;
  final void Function(List<String>)? onChanged;

  @override
  State<WeekdayCalendarCard> createState() => _WeekdayCalendarCardState();
}

class _WeekdayCalendarCardState extends State<WeekdayCalendarCard> {
  late final ToggleSetting<int> _weekdays;
  bool _expanded = false;
  DateTime _focused = DateTime.now();

  void _onWeekdaysChanged(dynamic _) => setState(() {});

  @override
  void initState() {
    super.initState();
    _weekdays = widget.setting.enableSettings
        .whereType<ValueConditionEvaluator>()
        .map((evaluator) => evaluator.setting)
        .whereType<ToggleSetting<int>>()
        .first;
    _weekdays.addListener(_onWeekdaysChanged);
  }

  @override
  void dispose() {
    _weekdays.removeListener(_onWeekdaysChanged);
    super.dispose();
  }

  Widget _day(BuildContext context, DateTime date, {bool enabled = true}) {
    final colors = Theme.of(context).colorScheme;
    final active =
        enabled && widget.setting.isActive(date, _weekdays.selected);
    return Container(
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? colors.primary : null,
        borderRadius: BorderRadius.circular(8),
        border: isSameDay(date, DateTime.now())
            ? Border.all(color: colors.primary, width: 2)
            : null,
      ),
      child: Text(
        '${date.day}',
        style: TextStyle(
          color: active
              ? colors.onPrimary
              : colors.onSurface.withOpacity(enabled ? 1 : 0.3),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Weekday firstWeekday = appSettings
        .getGroup("General")
        .getGroup("Display")
        .getSetting("First Day of Week")
        .value;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);

    final content = Material(
      color: Colors.transparent,
      child: Column(
        children: [
          ListTile(
            title: Text(widget.setting.displayName(context)),
            trailing: Icon(_expanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            TableCalendar(
              firstDay: today,
              lastDay: DateTime.utc(today.year + 2, 12, 31),
              focusedDay: _focused.isBefore(today) ? today : _focused,
              startingDayOfWeek:
                  StartingDayOfWeek.values[firstWeekday.id - 1],
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
              availableGestures: AvailableGestures.horizontalSwipe,
              headerStyle: const HeaderStyle(titleCentered: true),
              onPageChanged: (focused) => _focused = focused,
              onDaySelected: (date, focused) {
                setState(() {
                  _focused = focused;
                  widget.setting.setValue(context,
                      widget.setting.toggled(date, _weekdays.selected));
                });
                widget.onChanged?.call(widget.setting.value);
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, date, _) => _day(context, date),
                todayBuilder: (context, date, _) => _day(context, date),
                outsideBuilder: (context, date, _) => _day(context, date),
                disabledBuilder: (context, date, _) =>
                    _day(context, date, enabled: false),
              ),
            ),
        ],
      ),
    );

    return widget.showAsCard ? CardContainer(child: content) : content;
  }
}
