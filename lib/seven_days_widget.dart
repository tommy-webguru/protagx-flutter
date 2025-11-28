import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'calendar_submenu.dart';
import 'punch_hole_overlay_painter.dart';
import 'responsive_two_row_widget.dart';
import 'calendar_date.dart';
import 'dotted_circle_painter.dart';
import 'draft.dart';
import 'half_circle_painter.dart';
import 'order.dart';

class SevenDaysWidget extends StatefulWidget {
  final Key? containerKey;
  final DateTime dateTime;
  final bool isMobile;
  final bool isDrawingWithTransparency;
  final bool expanded;
  final List<CalendarDate> calendarDays;
  final void Function() onCollapse;
  final void Function() onDone;
  final void Function() onReady;
  final void Function(CalendarDate) onExpand;
  final void Function(CalendarSubmenu, double) onButtonPressed;
  final Function(double) onHeightChanged;

  const SevenDaysWidget({
    super.key,
    required this.containerKey,
    required this.onButtonPressed,
    required this.onCollapse,
    required this.onExpand,
    required this.expanded,
    required this.calendarDays,
    required this.isDrawingWithTransparency,
    required this.isMobile,
    required this.onDone,
    required this.onReady,
    required this.dateTime,
    required this.onHeightChanged,
  });

  @override
  State<SevenDaysWidget> createState() => SevenDaysWidgetState();
}

class SevenDaysWidgetState extends State<SevenDaysWidget>
    with SingleTickerProviderStateMixin {
  bool expanded = false;
  int selectedIndex = -1;
  final GlobalKey _explainerKey = GlobalKey();
  double _explainerHeight = 0.0;

  final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<GroupingType> isGrouped = [
    GroupingType.end,
    GroupingType.none,
    GroupingType.start,
    GroupingType.none,
    GroupingType.end,
    GroupingType.start,
    GroupingType.none,
  ];
  final List<bool> hasMorningEvent = [
    true,
    true,
    false,
    true,
    false,
    false,
    true,
  ];
  final List<bool> hasAfternoonEvent = [
    false,
    false,
    false,
    false,
    true,
    false,
    true,
  ];

  late double daySize;
  late double spacing;
  late double padding;

  @override
  void initState() {
    super.initState();

    expanded = widget.expanded;

    if (expanded) {
      selectedIndex = indexOfDate(widget.calendarDays, widget.dateTime);
    }

    for (final (index, date) in widget.calendarDays.indexed) {
      /// set period if available
      switch (date.type) {
        case "start":
          isGrouped[index] = GroupingType.start;
          break;
        case "end":
          isGrouped[index] = GroupingType.end;
          break;
        default:
          isGrouped[index] = GroupingType.none;
          break;
      }

      /// fill up event title if available
      hasMorningEvent[index] = date.bookingAm.isNotEmpty;
      hasAfternoonEvent[index] = date.bookingPm.isNotEmpty;
    }
    if (widget.calendarDays[0].type == "period" &&
        widget.calendarDays[6].type == "period") {
      isGrouped[0] = GroupingType.into;
    }

    int selectedIndexNotifier =  -1; //indexOfDate(widget.calendarDays, widget.expandedNotifier.value);

    if (expanded) {
      selectedIndex = selectedIndexNotifier >= 0 ? selectedIndexNotifier : selectedIndex;
    }
  }

  int indexOfDate(List<CalendarDate> week, DateTime date) {
    for (int i = 0; i < week.length; i++) {
      if (_isSameDay(week[i].date, date)) {
        return i;
      }
    }
    print("########### indexOfDate not found");
    print("needle $date");
    print("week $week");
    return -1;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void didUpdateWidget(covariant SevenDaysWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.expanded != widget.expanded) {
      // trigger animation or update
      setState(() {
        if (!widget.expanded) {
          selectedIndex = -1;
        }
      });
    }

    setState(() {
      for (final (index, date) in widget.calendarDays.indexed) {
        /// set period if available
        switch (date.type) {
          case "start":
            isGrouped[index] = GroupingType.start;
            break;
          case "end":
            isGrouped[index] = GroupingType.end;
            break;
          default:
            isGrouped[index] = GroupingType.none;
            break;
        }

        /// fill up event title if available
        hasMorningEvent[index] = date.bookingAm.isNotEmpty;
        hasAfternoonEvent[index] = date.bookingPm.isNotEmpty;
      }
      if (widget.calendarDays[0].type == "period" &&
          widget.calendarDays[6].type == "period") {
        isGrouped[0] = GroupingType.into;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double totalWidth = constraints.maxWidth;
        padding = 8;
        spacing = 8;
        int dayCountPerRow = 7;
        daySize = (totalWidth - (spacing * (dayCountPerRow - 1))) / dayCountPerRow;
        return Consumer2<Order, Draft>(
          builder: (context, order, draft, child) {
            return Column(
              key: widget.containerKey,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: (selectedIndex >= 0)
                      ? daySize + _explainerHeight
                      : daySize,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _buildGroupedBackground(
                        padding,
                        widget.isDrawingWithTransparency,
                      ),

                      // 1. Day row (your calendar day buttons)
                      Row(
                        children: List.generate(days.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index != 6 ? spacing : 0,
                            ),
                            child: Container(
                              width: daySize,
                              height: daySize,
                              padding: EdgeInsets.all(padding / 2),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (hasMorningEvent[index] &&
                                      hasAfternoonEvent[index])
                                    CustomPaint(
                                      size: Size(
                                        daySize - padding * 2,
                                        daySize - padding * 2,
                                      ),
                                      painter: DottedCirclePainter(
                                        daySize: daySize - padding * 2,
                                        hasBackground: true,
                                        isCurrentDay: isCurrentDate(
                                          widget.calendarDays[index].date,
                                        ),
                                        isDrawingWithTransparency:
                                        widget.isDrawingWithTransparency,
                                      ),
                                    )
                                  else if (hasMorningEvent[index] ||
                                      hasAfternoonEvent[index])
                                    Transform.rotate(
                                      angle:
                                      (hasMorningEvent[index] ? 45 : 225) *
                                          (math.pi / 180),
                                      child: CustomPaint(
                                        size: Size(
                                          daySize - padding * 2,
                                          daySize - padding * 2,
                                        ),
                                        painter: HalfCirclePainter(
                                          daySize: daySize - padding * 2,
                                          isCurrentDay: isCurrentDate(
                                            widget.calendarDays[index].date,
                                          ),
                                          isDrawingWithTransparency:
                                          widget.isDrawingWithTransparency,
                                        ),
                                      ),
                                    )
                                  else
                                    CustomPaint(
                                      size: Size(
                                        daySize - padding * 2,
                                        daySize - padding * 2,
                                      ),
                                      painter: DottedCirclePainter(
                                        daySize: daySize - padding * 2,
                                        isCurrentDay: isCurrentDate(
                                          widget.calendarDays[index].date,
                                        ),
                                        isDrawingWithTransparency:
                                        widget.isDrawingWithTransparency,
                                      ),
                                    ),
                                  Text(
                                    "${widget.calendarDays[index].date.day}",
                                    style: TextStyle(
                                      color: _chooseColorPerDay(
                                        index,
                                        selectedIndex,
                                      ),
                                      fontSize: widget.isMobile
                                          ? (selectedIndex == index ? 20 : 16)
                                          : (selectedIndex == index ? 27 : 20),
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),

                      // 2. Explainer aligned below the day row
                      Visibility(
                        visible: selectedIndex >= 0,
                        child: Positioned(
                          top:
                          daySize -
                              padding, // overlapping row with calendar day buttons
                          left: 0,
                          right: 0,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: ResponsiveTwoRowWidget(
                              containerKey: _explainerKey,
                              showTopLeft: selectedIndex == 0,
                              showTopRight: selectedIndex == days.length - 1,
                              isMobile: widget.isMobile,
                                onButtonPressed: (calendarSubmenu) {
                                  widget.onButtonPressed(
                                    calendarSubmenu,
                                    _explainerHeight,
                                  );
                                },
                                onDone: () {
                                  widget.onReady();
                                },
                                date: selectedIndex >= 0
                                    ? widget.calendarDays[selectedIndex]
                                    : CalendarDate(date: DateTime.now()),
                                onHeightChanged: (height ) {
                                  setState(() {
                                    _explainerHeight = height;
                                  });
                                  widget.onHeightChanged(height);
                                },
                            ),
                          ),
                        ),
                      ),

                      // 3. PunchHoleOverlay — sits above Explainer, partially covering its border
                      Visibility(
                        visible: selectedIndex >= 0,
                        child: AnimatedPositioned(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          left: selectedIndex * (daySize + spacing),
                          top: 0, // shift up to cover top border
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () {},
                              child: CustomPaint(
                                size: Size(
                                  daySize,
                                  daySize - padding + 2,
                                ), // increased height: +0 top, +2 bottom
                                painter: PunchHoleOverlayPainter(
                                  isMobile: widget.isMobile,
                                  padding: padding,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Capture taps
                      Row(
                        children: List.generate(days.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index != 6 ? spacing : 0,
                            ),
                            child: SizedBox(
                              width: daySize,
                              height: daySize,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () async {
                                    // WidgetsBinding.instance.addPostFrameCallback((_) {
                                    //   Provider.of<SizeTrigger>(context, listen: false).trigger();
                                    // });

                                    setState(() {
                                      if (selectedIndex != index) {
                                        selectedIndex = index;
                                        widget.onExpand(
                                          widget.calendarDays[index],
                                        );
                                      } else {
                                        widget.onCollapse();
                                      }
                                    });
                                  },
                                  behavior: HitTestBehavior.translucent,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool isCurrentDate(DateTime b) {
    DateTime currentDate = DateTime.now();
    return currentDate.year == b.year &&
        currentDate.month == b.month &&
        currentDate.day == b.day;
  }

  int findMonthWithMostDays(List<CalendarDate> calendarDays) {
    final Map<int, int> monthCounts = {};

    for (final day in calendarDays) {
      final month = day.date.month;
      monthCounts[month] = (monthCounts[month] ?? 0) + 1;
    }

    // Find the month with the highest number
    return monthCounts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  bool isTodayOnOrAfterFirstMonday(DateTime now) {
    final currentMonth = 8; //findMonthWithMostDays(widget.calendarDays);
    final firstDayOfMonth = DateTime(now.year, currentMonth, 1);

    // Weekday of firstDayOfMonth: 1 = Monday, 7 = Sunday
    int daysToAdd = (DateTime.monday - firstDayOfMonth.weekday) % 7;
    final firstMonday = firstDayOfMonth.add(Duration(days: daysToAdd));

    return now.isAfter(firstMonday) || now.isAtSameMomentAs(firstMonday);
  }

  Color _chooseColorPerDay(int index, int selectedIndex) {
    if (selectedIndex >= 0 &&
        widget.calendarDays[index] == widget.calendarDays[selectedIndex]) {
      return Color(0xFF13245B);
    } else if (isTodayOnOrAfterFirstMonday(widget.calendarDays[index].date)) {
      return Color(0xFF324fa3);
    } else {
      return Color(0xFF7694ce);
    }
  }

  Widget _buildGroupedBackground(
      double padding,
      bool isDrawingWithTransparency,
      ) {
    List<Widget> groupWidgets = [];

    int i = 0;
    while (i < isGrouped.length) {
      GroupingType current = isGrouped[i];

      // Look for start
      if (current == GroupingType.start || current == GroupingType.into) {
        int startIndex = i;
        GroupingType startType = current;

        // Search for corresponding end
        int? endIndex;
        GroupingType endType = GroupingType.none;

        for (int j = i + 1; j < isGrouped.length; j++) {
          if (isGrouped[j] == GroupingType.end) {
            endIndex = j;
            endType = isGrouped[j];
            break;
          }
        }

        // No end found, treat last day as end
        if (endIndex == null) {
          endIndex = 6;
          endType = GroupingType.beyond;
        }

        // Draw the group
        double left = startIndex * (daySize + spacing);
        double width =
            (endIndex - startIndex + 1) * daySize +
                (endIndex - startIndex) * spacing;

        groupWidgets.add(
          Positioned(
            left: left + padding,
            top: padding,
            child: Container(
              width: width - padding * 2,
              height: daySize - padding * 2,
              decoration: BoxDecoration(
                color: isDrawingWithTransparency
                    ? const Color(0xFFEBF0F8)
                    : const Color(0xFFBDCDE7),
                borderRadius: mergeGroupBorderRadius(
                  startType,
                  endType,
                  daySize / 2,
                ),
                //border: Border.all(color: Colors.blue, width: 2),
              ),
            ),
          ),
        );

        i = endIndex + 1; // continue after group
      }
      // Orphan end without start → treat as starting at day 0
      else if (current == GroupingType.end) {
        int endIndex = i;
        int startIndex = 0;
        GroupingType startType = GroupingType.into;
        GroupingType endType = current;

        double left = startIndex * (daySize + spacing);
        double width =
            (endIndex - startIndex + 1) * daySize +
                (endIndex - startIndex) * spacing;

        groupWidgets.add(
          Positioned(
            left: left + padding,
            top: padding,
            child: Container(
              width: width - padding * 2,
              height: daySize - padding * 2,
              decoration: BoxDecoration(
                color: isDrawingWithTransparency
                    ? const Color(0xFFEBF0F8)
                    : const Color(0xFFBDCDE7),
                borderRadius: mergeGroupBorderRadius(
                  startType,
                  endType,
                  daySize / 2,
                ),
                //border: Border.all(color: Colors.blue, width: 2),
              ),
            ),
          ),
        );

        i = endIndex + 1;
      }
      // Not part of group, skip
      else {
        i++;
      }
    }

    return Stack(children: groupWidgets);
  }

  BorderRadius mergeGroupBorderRadius(
      GroupingType startType,
      GroupingType endType,
      double radius,
      ) {
    final startRadius = startType.getBorderRadius(radius);
    final endRadius = endType.getBorderRadius(radius);

    return BorderRadius.only(
      topLeft: startRadius.topLeft,
      bottomLeft: startRadius.bottomLeft,
      topRight: endRadius.topRight,
      bottomRight: endRadius.bottomRight,
    );
  }
}

enum GroupingType {
  none,
  into,
  start,
  end,
  beyond;

  BorderRadius getBorderRadius(double radius) {
    switch (this) {
      case GroupingType.start:
        return BorderRadius.only(
          topLeft: Radius.circular(radius),
          bottomLeft: Radius.circular(radius),
        );
      case GroupingType.end:
        return BorderRadius.only(
          topRight: Radius.circular(radius),
          bottomRight: Radius.circular(radius),
        );
      case GroupingType.into:
        return BorderRadius.only(
          topLeft: Radius.circular(radius / 4),
          bottomLeft: Radius.circular(radius / 4),
        );
      case GroupingType.beyond:
        return BorderRadius.only(
          topRight: Radius.circular(radius / 4),
          bottomRight: Radius.circular(radius / 4),
        );
      default:
        return BorderRadius.zero;
    }
  }
}
