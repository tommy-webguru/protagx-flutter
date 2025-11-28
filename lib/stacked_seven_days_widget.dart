import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'calendar_submenu.dart';
import 'external_support_notifier.dart';
import 'stacked_seven_days_sub_menu.dart';
import 'calendar_date.dart';
import 'services/calendar_service.dart';
import 'seven_days_widget.dart';

class StackedSevenDaysWidget extends StatefulWidget {
  final DateTime dateTime;
  final bool isMobile;
  final void Function() onExternalLink;
  final void Function() onReady;
  final Function(bool) onSelected;
  final CalendarSubmenu selectedSubmenu;

  const StackedSevenDaysWidget({
    super.key,
    required this.isMobile,
    required this.dateTime,
    required this.onExternalLink,
    required this.onSelected,
    required this.selectedSubmenu,
    required this.onReady,
  });

  @override
  State<StackedSevenDaysWidget> createState() => StackedSevenDaysWidgetState();
}

class StackedSevenDaysWidgetState extends State<StackedSevenDaysWidget> {
  CalendarSubmenu selectedSubmenu = CalendarSubmenu.none;
  List<CalendarDate> calendarDays = [];
  List<List<CalendarDate>> weeks = [];
  DateTime dateTime = DateTime.now();
  double bottomLayerHeight = 0.0;
  double explainerHeight = 0.0;
  double submenuLayerHeight = 0.0;
  double topLayerHeight = 0.0;

  int selectedIndex = -1;
  double upperHeight = 0;
  double lowerHeight = 0;
  double infoPanelHeight = 0;
  double underlay = 16.0;

  final List<GlobalKey<SevenDaysWidgetState>> buttonKeys = [];
  final GlobalKey lowerListKey = GlobalKey();
  final GlobalKey _infoPanelKey = GlobalKey();

  Widget _buildButton(int index) {
    return SevenDaysWidget(
    key: ValueKey("button_$index"),
    containerKey: buttonKeys[index],
      dateTime: dateTime,
      isMobile: widget.isMobile,
      calendarDays: weeks[index],
      isDrawingWithTransparency: false,
      expanded:  index == selectedIndex,
      onButtonPressed: (selectedSubmenu, explainerHeight) async {
        setState(() {
          if (this.selectedSubmenu == selectedSubmenu) {
            this.selectedSubmenu = CalendarSubmenu.none;
          } else {
            this.selectedSubmenu = selectedSubmenu;
          }
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _measureLowerHeight();
          _calculateUpperHeight();
          _measureInfoPanelHeight();
          setState(() {});
        });
      },
      onCollapse: () async {
        print("collapse state $selectedIndex");
        setState(() {
          selectedSubmenu = CalendarSubmenu.none;
          selectedIndex = -1;
        });

        // widget.onSelected(false);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _measureLowerHeight();
          _calculateUpperHeight();
          _measureInfoPanelHeight();
          setState(() {});
        });
      },
      onExpand: (calendarDate) async {
        dateTime = calendarDate.date;

        if (selectedIndex != index) {
          selectedIndex = index;
          selectedSubmenu = CalendarSubmenu.none;
        }

        // widget.onSelected(true);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _measureLowerHeight();
          _calculateUpperHeight();
          _measureInfoPanelHeight();
          setState(() {});

          scrollToSpecificSevenDaysWidget(selectedIndex);
        });
      },
      onDone: () {
        setState(() {
          selectedSubmenu = CalendarSubmenu.none;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _measureInfoPanelHeight();
          setState(() {});
        });
      },
      onReady: () {
        setState(() {
          selectedSubmenu = CalendarSubmenu.none;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _measureInfoPanelHeight();
          setState(() {});
        });
        widget.onReady();
      },
      onHeightChanged: (height ) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _measureLowerHeight();
          _calculateUpperHeight();
          _measureInfoPanelHeight();
          setState(() {});
        });
      },
    );
  }

  @override
  void initState() {
    super.initState();

    dateTime = widget.dateTime;
    selectedSubmenu = widget.selectedSubmenu;
    calendarDays = generate35DayCalendar(dateTime);
    weeks = splitIntoWeeks(calendarDays);

    // Initialize buttonKeys if weeks exists
    // This ensures that buttonKeys has the correct length
    // before _buildButton is called.
    if (buttonKeys.isEmpty && weeks.isNotEmpty) {
      buttonKeys.addAll(List.generate(weeks.length, (_) => GlobalKey()));
    }

    if (selectedSubmenu != CalendarSubmenu.none) {
      int position = -1;
      for (int index = 0; index < weeks.length; index++) {
        var week = weeks.elementAt(index);
        if (indexOfDate(week, dateTime) > 0) {
          position = index;
          break;
        }
      }
      if (position >= 0) {
        selectedIndex = position; // selectedIndex wird hier gesetzt
      }
    }

    // Dies wird NACHDEM der erste Frame gezeichnet wurde, ausgeführt.
    // Zu diesem Zeitpunkt haben die SevenDaysWidgets (und ihre GlobalKeys)
    // einen gültigen context und eine Position im Layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Überprüfen, ob das Widget noch im Baum ist (gute Praxis)
      if (!mounted) return;

      if (selectedSubmenu != CalendarSubmenu.none && selectedIndex >= 0) {
        // Jetzt, wo selectedIndex bekannt ist und der Frame gezeichnet wurde,
        // können wir sicher zum entsprechenden Widget scrollen.
        scrollToSpecificSevenDaysWidget(selectedIndex);
      }

      // Ihre bestehende Logik zum Messen der Höhen kann hier auch bleiben
      // oder in einer separaten addPostFrameCallback-Kette, falls die Reihenfolge wichtig ist.
      _measureLowerHeight();
      _calculateUpperHeight();
      _measureInfoPanelHeight();

      // Den _loadData Aufruf auch nach dem ersten Frame, falls er UI-Updates triggert,
      // die von den initialen Messungen abhängen könnten, oder um den ersten Frame
      // nicht zu blockieren.
      // Es ist oft besser, Datenasynchron zu laden und dann setState aufzurufen.
      // Wenn _loadData die Heights beeinflusst, muss die Messlogik evtl. danach erneut laufen.
      _loadData().then((_) {
        // Ggf. Heights neu berechnen und setState, falls _loadData die Struktur ändert
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _measureLowerHeight();
            _calculateUpperHeight();
            _measureInfoPanelHeight();
            setState(() {}); // Um die UI mit den neuen Höhen neu zu zeichnen
          });
        }
      });
    });

    // buttonKeys.addAll(List.generate(weeks.length, (_) => GlobalKey())); // Besser weiter oben initialisieren

    // Diese Callbacks hier sind okay, da sie auch nach dem ersten Frame ausgeführt werden.
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _measureLowerHeight();
    //   _calculateUpperHeight();
    //   _measureInfoPanelHeight();

    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     _loadData();
    //   });
    // });
  }

  void scrollToSpecificSevenDaysWidget(int targetIndex) {
    if (!mounted) return;

    if (targetIndex >= 0 && targetIndex < buttonKeys.length) {
      GlobalKey targetGlobalKey = buttonKeys[targetIndex];

      final notifier = context.read<ExternalSupportNotifier>();
      notifier.requestScrollToKey(targetGlobalKey);

      print("Scroll requested to buttonKeys index: $targetIndex");
    } else {
      print("Error: Index $targetIndex is out of bounds for buttonKeys. Length: ${buttonKeys.length}");
    }
  }

  @override
  void didUpdateWidget(covariant StackedSevenDaysWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    _handleWidgetUpdate(oldWidget);
  }

  Future<void> _handleWidgetUpdate(
    covariant StackedSevenDaysWidget oldWidget,
  ) async {
    if (mounted) {
      if (oldWidget.dateTime != widget.dateTime) {
        List<CalendarDate> entries = generate35DayCalendar(widget.dateTime);

        try {
          CalendarService service = CalendarService(dateTime: widget.dateTime);
          List<CalendarDate> dates = await service.fetchData();
          updateCalendarDates(entries, dates);
        } catch (e) {
          debugPrint(e.toString());
        }

        weeks = splitIntoWeeks(entries);
        calendarDays = entries;

        int expandedIndex = -1;

        if (selectedSubmenu != CalendarSubmenu.none) {
          weeks.map((week){
            int index = weeks.indexOf(week);

            if (indexOfDate(week, widget.dateTime) > 0) {
              expandedIndex = index;
            }
          });
        }

        setState(() {
          selectedIndex = expandedIndex;
          dateTime = widget.dateTime;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          final newHeight = _measureUpperHeight();
          if (newHeight != upperHeight) {
            upperHeight = newHeight;
            setState(() {});
          }
        });
      }
    }
  }

  List<CalendarDate> generate35DayCalendar(DateTime currentDate) {
    // Get the first day of the current month
    DateTime firstOfMonth = DateTime(currentDate.year, currentDate.month, 1);

    // Weekday of first day (1 = Monday, 7 = Sunday)
    int weekday = firstOfMonth.weekday;

    // How many days from the previous month to include
    int daysBefore = weekday - 1;

    // Start date (Monday before or on the first of the month)
    DateTime startDate = firstOfMonth.subtract(Duration(days: daysBefore));

    // Generate 35 days from the start date
    return List.generate(
      42,
      (i) => CalendarDate(date: startDate.add(Duration(days: i))),
    );
  }

  List<List<CalendarDate>> splitIntoWeeks(List<CalendarDate> calendarDays) {
    const int daysPerWeek = 7;
    const int weekCount = 6;

    return List.generate(
      weekCount,
      (i) => calendarDays.sublist(i * daysPerWeek, (i + 1) * daysPerWeek),
    );
  }

  void fillCalendarPeriods(List<CalendarDate> list) {
    List<CalendarDate> result = List.from(list);

    // Pass 1: Fill "period" up to the first unfinished "end"

    int startIndex = -1;

    for (int i = 0; i < result.length; i++) {
      final date = result[i];
      if (date.type == "start") {
        startIndex = i;
        break;
      }
    }

    int endIndex = -1;

    if (startIndex < 0) {
      for (int i = 0; i < result.length; i++) {
        final date = result[i];
        if (date.type == "end") {
          endIndex = i;
          break;
        }
      }
    }

    if (endIndex >= 0) {
      for (int i = 0; i <= endIndex; i++) {
        final date = result[i];
        if (date.type == "end" || date.type == "start") {
          break;
        }
        if (date.type.isEmpty) {
          result[i] = CalendarDate(
            date: date.date,
            bookingAm: date.bookingAm,
            bookingPm: date.bookingPm,
            available: date.available,
            type: "period",
          );
        }
      }
    }

    // Pass 2: Fill "period" between "start" and "end"
    startIndex = -1;
    for (int i = 0; i < result.length; i++) {
      final date = result[i];
      if (date.type == "start") {
        startIndex = i;
      } else if (date.type == "end" && startIndex >= 0) {
        for (int j = startIndex + 1; j < i; j++) {
          final innerDate = result[j];
          result[j] = CalendarDate(
            date: innerDate.date,
            bookingAm: innerDate.bookingAm,
            bookingPm: innerDate.bookingPm,
            available: innerDate.available,
            type: "period",
          );
        }
        startIndex = -1;
      }
    }

    list.setAll(0, result);
  }

  void updateCalendarDates(List<CalendarDate> list1, List<CalendarDate> list2) {
    // Step 1: Build a map for quick lookup
    final Map<DateTime, CalendarDate> newValuesByDate = {
      for (var date in list2) date.date: date,
    };

    // Step 2: Update each matching entry in list1
    for (var i = 0; i < list1.length; i++) {
      final oldDate = list1[i];
      final newDate = newValuesByDate[oldDate.date];

      if (newDate != null) {
        list1[i] = CalendarDate(
          date: oldDate.date,
          bookingAm: newDate.bookingAm,
          bookingPm: newDate.bookingPm,
          available: newDate.available,
          type: newDate.type,
        );
      }
    }

    fillCalendarPeriods(list1);
  }

  Future<void> _loadData() async {
    List<CalendarDate> entries = List<CalendarDate>.from(calendarDays);
    try {
      CalendarService service = CalendarService(dateTime: widget.dateTime);
      List<CalendarDate> dates = await service.fetchData();
      updateCalendarDates(entries, dates);
    } catch (e) {
      debugPrint(e.toString());
    }

    if (mounted) {
      setState(() {
        calendarDays = entries;
        weeks = splitIntoWeeks(calendarDays);
      });
    }
  }

  double _measureUpperHeight() {
    double height = 0;
    for (int i = 0; i <= selectedIndex && i < buttonKeys.length; i++) {
      final context = buttonKeys[i].currentContext;
      if (context != null) {
        final box = context.findRenderObject() as RenderBox?;
        height += box?.size.height ?? 0;
      }
    }
    return height;
  }

  void _calculateUpperHeight() {
    upperHeight = _measureUpperHeight();
  }

  void _measureInfoPanelHeight() {
    final context = _infoPanelKey.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox?;
      infoPanelHeight = box?.size.height ?? 0;
    } else {
      infoPanelHeight = 0;
    }
  }

  void _measureLowerHeight() {
    final context = lowerListKey.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox?;
      lowerHeight = box?.size.height ?? 0;
    } else {
      lowerHeight = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final upper = selectedIndex >= 0
        ? List.generate(selectedIndex + 1, _buildButton)
        : <Widget>[];

    final lower = selectedIndex >= 0
        ? List.generate(weeks.length - selectedIndex - 1,
            (i) => _buildButton(i + selectedIndex + 1))
        : List.generate(weeks.length, _buildButton);

    //print("height: $upperHeight, info: $infoPanelHeight, upper: ${upper.length}, lower: ${lower.length}, submenu: $selectedSubmenu");
    final showLower = upperHeight == 0 || lower.isNotEmpty ? true : false;
    final totalHeight = upperHeight +
        (selectedSubmenu != CalendarSubmenu.none ? infoPanelHeight + underlay : 0) + lowerHeight;
    return SizedBox(
        height: max(totalHeight, 700),
           child: Stack(
        children: [
          if (showLower)
            Positioned(
              top: upperHeight,
              left: 0,
              right: 0,
              child: Column(key: lowerListKey, children: lower),
            ),

          if (selectedSubmenu != CalendarSubmenu.none && selectedIndex >=0)
                     StackedSevenDaysSubMenu(
                      key: ValueKey("info$selectedSubmenu$dateTime"),
                      containerKey: _infoPanelKey,
                      top: upperHeight - underlay,
                      isMobile: widget.isMobile,
                      selectedSubmenu: selectedSubmenu,
                      calendarDays: calendarDays,
                      calendarDate: CalendarDate(date: dateTime),
                      onHeightChanged: (height) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _measureLowerHeight();
                          _calculateUpperHeight();
                          _measureInfoPanelHeight();
                          setState(() {});
                        });
                      },
                      onDone: () {
                        setState(() {
                          selectedSubmenu = CalendarSubmenu.none;
                        });
                        widget.onExternalLink();
                      },
                    ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(children: upper),
          ),
        ],
        )
    );
  }

  void onUpdate(CalendarSubmenu selectedSubmenu, double explainerHeight) {
    setState(() {
      this.explainerHeight = explainerHeight;

      if (this.selectedSubmenu == selectedSubmenu) {
        this.selectedSubmenu = CalendarSubmenu.none;
      } else {
        this.selectedSubmenu = selectedSubmenu;
      }
    });
  }

  void onCollapse() {
    setState(() {
      selectedIndex = 0;
      // expandedNotifier.value = DateTime(0);
      selectedSubmenu = CalendarSubmenu.none;
      explainerHeight = 0.0;
      topLayerHeight = 0.0;
    });
  }

  void onExpand(int expandedIndex, DateTime dateTime) {
    setState(() {
      selectedIndex = expandedIndex;
      this.dateTime = dateTime;
    });
    // expandedNotifier.value = this.dateTime;
    widget.onSelected(expandedIndex > 0);
    print("onExpand $expandedIndex, $dateTime");
    scrollToSpecificSevenDaysWidget(selectedIndex);
  }

  void onDone() {
    setState(() {
      selectedIndex = 0;
      selectedSubmenu = CalendarSubmenu.none;
      explainerHeight = 0.0;
      topLayerHeight = 0.0;
    });

    widget.onExternalLink();
  }

  void onReady() {
    setState(() {
      selectedIndex = 0;
      selectedSubmenu = CalendarSubmenu.none;
      explainerHeight = 0.0;
      topLayerHeight = 0.0;
    });

    widget.onReady();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int indexOfDate(List<CalendarDate> week, DateTime date) {
    for (int i = 0; i < week.length; i++) {
      if (_isSameDay(week[i].date, date)) {
        return i;
      }
    }
    return -1;
  }
}
