import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/app_controller.dart';
import '../utils/app_formatters.dart';

class WeeklyCalendarScreen extends StatefulWidget {
  const WeeklyCalendarScreen({super.key});

  @override
  State<WeeklyCalendarScreen> createState() => _WeeklyCalendarScreenState();
}

class _WeeklyCalendarScreenState extends State<WeeklyCalendarScreen> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month, 1);
  }

  DateTime _monthStart(DateTime month) {
    return DateTime(month.year, month.month, 1);
  }

  DateTime _gridStart(DateTime month) {
    final DateTime firstDay = _monthStart(month);
    return firstDay.subtract(Duration(days: firstDay.weekday - DateTime.monday));
  }

  Map<DateTime, int> _buildEventCounts(AppController controller) {
    final DateTime start = _gridStart(_visibleMonth);
    final Map<DateTime, int> counts = <DateTime, int>{};

    // Reuse existing weekly expansion logic to avoid changing scheduling behavior.
    for (int week = 0; week < 6; week++) {
      final DateTime weekStart = start.add(Duration(days: week * 7));
      final occurrences = controller.weeklyOccurrences(weekStart);
      for (final item in occurrences) {
        final DateTime key = DateTime(item.start.year, item.start.month, item.start.day);
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }

    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        final String languageCode = controller.settings.languageCode;
        final DateTime monthStart = _monthStart(_visibleMonth);
        final DateTime gridStart = _gridStart(_visibleMonth);
        final DateTime today = DateTime.now();
        final Map<DateTime, int> eventCounts = _buildEventCounts(controller);

        final List<DateTime> weekdayHeaders = List<DateTime>.generate(
          7,
          (int index) => DateTime(2024, 1, DateTime.monday + index),
        );

        final String monthTitle = DateFormat('MMMM yyyy', languageCode).format(monthStart);

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool compact = constraints.maxWidth < 460;
            final double outerPadding = compact ? 10 : 14;
            final double gridSpacing = compact ? 3 : 5;
            final double headerGap = compact ? 6 : 10;
            final double weekHeaderHeight = compact ? 20 : 24;
            final double monthHeaderHeight = compact ? 48 : 56;

            final double gridWidth = constraints.maxWidth - (outerPadding * 2);
            final double cellWidth = (gridWidth - (gridSpacing * 6)) / 7;

            final double availableGridHeight = constraints.maxHeight -
                (outerPadding * 2) -
                monthHeaderHeight -
                headerGap -
                weekHeaderHeight -
                headerGap;

            final double calculatedByHeight = (availableGridHeight - (gridSpacing * 5)) / 6;
            final double calculatedByWidth = cellWidth * (compact ? 0.92 : 0.95);
            final double cellHeight = calculatedByHeight.clamp(34.0, calculatedByWidth);

            final double dateFontSize = compact ? 11 : 12;
            final double weekdayFontSize = compact ? 11 : 12;
            final bool showEventCount = cellWidth >= 42 && cellHeight >= 42;
            final double markerDotSize = compact ? 5 : 6;

            return Padding(
              padding: EdgeInsets.all(outerPadding),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: monthHeaderHeight,
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setState(() {
                              _visibleMonth = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month - 1,
                                1,
                              );
                            });
                          },
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              monthTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontSize: compact ? 16 : null),
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setState(() {
                              _visibleMonth = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month + 1,
                                1,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: headerGap),
                  SizedBox(
                    height: weekHeaderHeight,
                    child: Row(
                      children: weekdayHeaders
                          .map(
                            (DateTime day) => Expanded(
                              child: Center(
                                child: Text(
                                  AppFormatters.dayName(day, languageCode),
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        fontSize: weekdayFontSize,
                                      ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  SizedBox(height: headerGap),
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 42,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        crossAxisSpacing: gridSpacing,
                        mainAxisSpacing: gridSpacing,
                        mainAxisExtent: cellHeight,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final DateTime day = gridStart.add(Duration(days: index));
                        final DateTime dayKey = DateTime(day.year, day.month, day.day);
                        final bool isCurrentMonth = day.month == monthStart.month;
                        final bool isToday =
                            day.year == today.year && day.month == today.month && day.day == today.day;
                        final int eventCount = eventCounts[dayKey] ?? 0;
                        final bool hasEvents = eventCount > 0;

                        final ColorScheme colors = Theme.of(context).colorScheme;
                        final Color background = isToday
                            ? colors.primaryContainer.withValues(alpha: 0.68)
                            : hasEvents
                                ? colors.secondaryContainer.withValues(alpha: 0.45)
                                : isCurrentMonth
                                    ? colors.surface
                                    : colors.surface.withValues(alpha: 0.4);

                        return Container(
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(compact ? 7 : 9),
                            border: Border.all(
                              color:
                                  hasEvents ? colors.primary.withValues(alpha: 0.35) : colors.outlineVariant,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(compact ? 3 : 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${day.day}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontSize: dateFontSize,
                                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                                        color: isCurrentMonth ? null : Theme.of(context).disabledColor,
                                      ),
                                ),
                                const Spacer(),
                                if (hasEvents)
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        width: markerDotSize,
                                        height: markerDotSize,
                                        decoration: BoxDecoration(
                                          color: colors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      if (showEventCount) ...<Widget>[
                                        SizedBox(width: compact ? 3 : 4),
                                        Text(
                                          '$eventCount',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                fontSize: compact ? 9 : 10,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
