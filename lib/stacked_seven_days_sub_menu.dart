import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vhp/event_kit.dart';

import 'calendar_submenu.dart';
import 'calendar_date.dart';
import 'category.dart';
import 'draft.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'package.dart';
import 'product.dart';
import 'scenario.dart';
import 'services/event_kit_service.dart';
import 'services/product_service.dart';
import 'store.dart';
import 'sub_menu_equipment_widget.dart';
import 'sub_menu_event_widget.dart';
import 'sub_menu_person_counter_widget.dart';
import 'sub_menu_time_widget.dart';

class StackedSevenDaysSubMenu extends StatefulWidget {
  final GlobalKey? containerKey;
  final List<CalendarDate> calendarDays;
  final CalendarDate calendarDate;
  final CalendarSubmenu selectedSubmenu;
  final bool isMobile;
  final double top;
  final Function(double) onHeightChanged;
  final Function() onDone;

  const StackedSevenDaysSubMenu({
    super.key,
    required this.containerKey,
    required this.top,
    required this.isMobile,
    required this.selectedSubmenu,
    required this.calendarDays,
    required this.calendarDate,
    required this.onDone,
    required this.onHeightChanged,
  });

  @override
  State<StackedSevenDaysSubMenu> createState() =>
      StackedSevenDaysSubMenuState();
}

class StackedSevenDaysSubMenuState extends State<StackedSevenDaysSubMenu> {
  double lastKnownHeight = 0.0;
  List<Package> packages = [];
  Map<Package, EventKit> eventKits = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Store store = context.read<Store>();
      Draft draft = context.read<Draft>();
      List<Package> packages = await getAvailablePackages(store, draft);
      Map<Package, EventKit> eventKits = await getAvailableEventKits(store, draft);

      if (mounted) {
        setState(() {
          this.packages = packages;
          this.eventKits = eventKits;
        });
      }
      _notifyHeightIfChanged();
    });
  }

  void _notifyHeightIfChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = widget.containerKey?.currentContext;
      if (context != null) {
        final newHeight = context.size?.height ?? 0;
        if (newHeight != lastKnownHeight) {
          lastKnownHeight = newHeight;
          widget.onHeightChanged.call(newHeight);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Draft>(
      builder: (context, draft, child) {
        final bool hasHeight = lastKnownHeight > 0;
        return Positioned(
          key: widget.containerKey,
          top: widget.top,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.all(2),
            decoration: hasHeight
                ? BoxDecoration(
              color: Color(0xFF666666),
              borderRadius: BorderRadius.circular(12),
            )
                : BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color(0xFF666666)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF666666),
                    blurRadius: hasHeight ? 4.0 : 0.0,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.only(
                left: 12.0,
                right: 12.0,
                top: 26.0,
                bottom: 16.0,
              ),
              child: _buildSubMenuContent(
                draft,
                widget.selectedSubmenu,
                widget.calendarDays,
                widget.calendarDate,
              ),
            ),
          )
          // child: Container(
          //   width: double.infinity,
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     border: Border.all(color: lastKnownHeight > 0 ? Color(0xFF666666) : Colors.white, width: 2),
          //     borderRadius: const BorderRadius.only(
          //       topLeft: Radius.circular(6),
          //       topRight: Radius.circular(6),
          //       bottomLeft: Radius.circular(12),
          //       bottomRight: Radius.circular(12),
          //     ),
          //     boxShadow: const [
          //       BoxShadow(
          //         color: Color(0xFF191919),
          //         blurRadius: 4,
          //         offset: Offset(0, 2),
          //       )
          //     ],
          //   ),
          //   padding: const EdgeInsets.only(
          //     left: 12.0,
          //     right: 12.0,
          //     top: 26.0,
          //     bottom: 16.0,
          //   ),
          //   child: _buildSubMenuContent(
          //     draft,
          //     widget.selectedSubmenu,
          //     widget.calendarDays,
          //     widget.calendarDate,
          //   ),
          // ),
        );
      },
    );
  }

  Widget _buildSubMenuContent(
    Draft draft,
    CalendarSubmenu selectedSubmenu,
    List<CalendarDate> calenderDays,
    CalendarDate calendarDate,
  ) {
    switch (selectedSubmenu) {
      case CalendarSubmenu.choice:
        return SubMenuEventWidget(
          eventType: draft.eventType,
          isMobile: widget.isMobile,
        );
      case CalendarSubmenu.timeslot:
        return SubMenuTimeWidget(
          key: ValueKey(calendarDate),
          period: draft.period,
          isMobile: widget.isMobile,
          calendarDays: getNextThreeDates(calenderDays, calendarDate),
          onDone: () {
            draft.resetCalendarPeriod();
            widget.onDone();
          },
        );
      case CalendarSubmenu.size:
        return SubMenuPersonCounterWidget(isMobile: widget.isMobile);
      case CalendarSubmenu.options:
        List<int> booking = createBookingWithIndex(
          packages,
          draft.package,
          draft.participants,
        );
        return SubMenuEquipmentWidget(
          key: ValueKey(booking),
          eventKits: eventKits,
          isMobile: widget.isMobile,
          booking: booking,
        );
      default:
        return SizedBox.shrink();
    }
  }

  List<CalendarDate> getNextThreeDates(
    List<CalendarDate> calendarList,
    CalendarDate startDate,
  ) {
    final startIndex = calendarList.indexWhere((d) {
      return d.date.year == startDate.date.year &&
          d.date.month == startDate.date.month &&
          d.date.day == startDate.date.day;
    });
    if (startIndex == -1) return [];

    final endIndex = (startIndex + 3 <= calendarList.length)
        ? startIndex + 3
        : calendarList.length;

    return calendarList.sublist(startIndex, endIndex);
  }

  List<int> createBookingWithIndex(
    List<Package> packages,
    Package package,
    int eventSize,
  ) {
    List<int> result = [2, 2, 2, 0];

    switch (eventSize) {
      case 20:
        result = [0, 2, 2, 0];
        break;
      case 50:
        result = [0, 2, 2, 0];
        break;
      case 200:
        result = [0, 0, 2, 0];
        break;
      case 500:
        result = [0, 0, 0, 0];
        break;
      case 1000:
        result = [0, 0, 0, 0];
        break;
    }

    if (!packages.contains(Package.S)) {
      result[0] = 2;
    }
    if (!packages.contains(Package.M)) {
      result[1] = 2;
    }
    if (!packages.contains(Package.L)) {
      result[2] = 2;
    }

    int index = -1;

    switch (package) {
      case Package.S:
        index = 0;
        break;
      case Package.M:
        index = 1;
        break;
      case Package.L:
        index = 2;
        break;
      case Package.X:
        index = 3;
        break;
      default:
        break;
    }

    if (index >= 0) {
      if (result[index] < 2) {
        result[index] = 1;
      }
    }

    return result;
  }

  Future<List<Package>> getAvailablePackages(Store store, Draft draft) async {
    EventType eventType = draft.eventType;
    EventSize eventSize = draft.eventSize;
    Scenario scenario = store.getEventCategoryByEventTypeAndEventSize(
      eventType,
      eventSize,
    );

    List<Product> tmp = [];
    if (scenario.id > 0) {
      tmp = await ProductService(scenario: scenario).fetchData();
    }

    List<Product> list = tmp
        .where((i) => i.category == Category.Auswahl && i.packages.isNotEmpty)
        .toList();
    List<Package> items = [];

    for (Product product in list) {
      items.addAll(product.packages);
    }

    final packages = items.toSet().toList(); // Remove duplicates
    packages.sort((a, b) => a.index.compareTo(b.index)); // Sort by enum index

    return packages;
  }

  Future<Map<Package, EventKit>> getAvailableEventKits(Store store, Draft draft) async {
    EventType eventType = draft.eventType;
    EventSize eventSize = draft.eventSize;
    Scenario scenario = store.getEventCategoryByEventTypeAndEventSize(
      eventType,
      eventSize,
    );

    List<EventKit> tmp = [];
    if (scenario.id > 0) {
      tmp = await EventKitService(scenario: scenario).fetchData();
    }

    Map<Package, EventKit> eventKits = {};
    for (EventKit eventKit in tmp) {
      if (eventKit.packages.isNotEmpty) {
        Package firstPackage = eventKit.packages.first;
        eventKits[firstPackage] = eventKit;
      }
    }

    return eventKits;
  }

}
