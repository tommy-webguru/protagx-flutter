import 'dart:math';

import 'package:flutter/material.dart';

import 'calendar_booking_type.dart';
import 'package.dart';
import 'custom_icon_button.dart';
import 'event_type.dart';
import 'location.dart';
import 'overlay_screen.dart';
import 'time_slot.dart';
import 'application.dart';

enum OverlayPosition { top, bottom }

class FloatingButtonOverlay extends StatelessWidget {
  final Application application;
  final OverlayScreen overlayScreen;
  final OverlayPosition position;
  final bool showTitleButton;
  final String title;
  final bool hasScenario;

  final void Function(String) onButtonPressed;
  final void Function() onTitleButtonPressed;
  final void Function() onImageTap;

  const FloatingButtonOverlay({
    super.key,
    required this.position,
    required this.onButtonPressed,
    required this.onTitleButtonPressed,
    this.showTitleButton = false,
    this.title = "",
    required this.onImageTap,
    required this.overlayScreen, required this.application, required this.hasScenario,
  });

  @override
  Widget build(BuildContext context) {
    final isTop = position == OverlayPosition.top;
    final containerHeight = isTop ? 80.0 : 60.0;
    const buttonHeight = 48.0;
    const overlap = buttonHeight / 2;
    final imageHeight = 120.0;
    final totalHeight = max(containerHeight + overlap, imageHeight);

    Location location = application.location;
    TimeSlot timeSlot = application.timeSlot;
    Map<DateTime, CalendarBookingType> period = application.period;
    EventType eventType = application.eventType;
    Package package = application.package;
    int participants = application.participants;

        final leftButtons = [
          _customButton(
            formatEventType(eventType, 'Art'),
            'choice',
            eventType != EventType.none, hasScenario
          ),
          _customButton(
            formatEventSize(participants, 'Größe'),
            'size',
            participants > 0, hasScenario
          ),
          _customButton(
            formatEventPeriod(period, 'Zeiten'),
            'timeslot',
            period.isNotEmpty, hasScenario
          ),
          _customButton(
            formatEventOptions(package, 'Optionen'),
            'options',
            package != Package.none, hasScenario
          ),
        ];

        final rightButtons = [
          _customButtonWithIcon(
            formatDateRange(timeSlot, 'Kalender'),
            'calendar',
            Icons.calendar_month,
            timeSlot.startTime.year > 1900,
            hasScenario
          ),
          _customButtonWithIcon(
            formatLocation(location, 'Ort'),
            'location',
            Icons.location_on,
            location.id > 0,
            true
          ),
        ];

        final mobileButtons = [
          _customButtonMobile('choice', eventType != EventType.none, hasScenario),
          _customButtonMobile('timeslot', period.isNotEmpty, hasScenario),
          _customButtonMobile('size', participants > 0, hasScenario),
          _customButtonMobile('options', package != Package.none, hasScenario),
          _customButtonMobile('calendar', timeSlot.startTime.year > 1900, hasScenario),
          _customButtonMobile('location', location.id > 0, true),
        ];

        return Positioned(
          top: isTop ? 0 : null,
          bottom: isTop ? null : 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: totalHeight,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
              children: [
                Visibility(
                  visible: position == OverlayPosition.bottom,
                  child: Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: containerHeight,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 128),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),

                // Fully clickable image
                Visibility(
                  visible: position == OverlayPosition.bottom,
                  child: Positioned(
                    bottom: -10,
                    left: -10,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click, // 👈 sets hand cursor
                      child: GestureDetector(
                        onTap: () {
                          onImageTap();
                        },
                        child: Image.asset(
                          'assets/images/giraffe.png',
                          fit: BoxFit.cover,
                          height: imageHeight,
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: isTop ? 0 : null,
                  bottom: isTop ? null : 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: containerHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: position == OverlayPosition.bottom
                        ? null
                        : BoxDecoration(
                            color: Colors.black.withValues(alpha: 128),
                            borderRadius: BorderRadius.vertical(
                              top: isTop
                                  ? Radius.zero
                                  : const Radius.circular(12),
                              bottom: isTop
                                  ? const Radius.circular(12)
                                  : Radius.zero,
                            ),
                          ),
                    child: Visibility(
                      visible: isTop,
                      replacement: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: mobileButtons,
                      ),
                      child: Row(
                        spacing: 20.0,

                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: leftButtons,
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: rightButtons,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Overlapping title button
                if (showTitleButton && title.isNotEmpty)
                  Positioned(
                    top: isTop ? containerHeight - overlap : null,
                    bottom: isTop ? null : containerHeight - overlap,
                    child: SizedBox(
                      height: buttonHeight,
                      child: ElevatedButton(
                        onPressed: () {
                          onTitleButtonPressed();
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(0, 48),
                          backgroundColor: Color(0xFF324fa3),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: isTop
                            ? Text(
                                title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontFamily: 'Berlin Type',
                                  fontWeight: FontWeight.w400,
                                ),
                              )
                            : CircleAvatar(
                                radius: 20.0,
                                child: _minimizeIcon(overlayScreen),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );

  }

  String formatLocation(Location location, String defaultText) {
    String replacement = defaultText;
    return location.id > 0 ? location.name : replacement;
  }

  String formatDateRange(TimeSlot timeSlot, String defaultText) {
    String replacement = defaultText;
    DateTime startTime = timeSlot.startTime;
    DateTime endTime = timeSlot.endTime;
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final startDay = twoDigits(startTime.day);
    final startMonth = twoDigits(startTime.month);
    final endDay = twoDigits(endTime.day);
    final endMonth = twoDigits(endTime.month);
    final year = endTime.year;

    if (startTime.year > 0 && endTime.year > 0) {
      if (startTime.year == endTime.year &&
          startTime.month == endTime.month &&
          startTime.day == endTime.day) {
        return '$startDay.$startMonth.$year';
      } else {
        return '$startDay.$startMonth - $endDay.$endMonth.$year';
      }
    }

    return replacement;
  }

  String formatEventType(EventType eventType, String defaultText) {
    String replacement = defaultText;

    switch (eventType) {
      case EventType.culture:
        replacement = "Kulturveranstaltung";
        break;
      case EventType.info:
        replacement = "Infoveranstaltung";
        break;
      case EventType.market:
        replacement = "Marktveranstaltung";
        break;
      case EventType.none:
        break;
    }

    return replacement;
  }

  String formatEventSize(int eventSize, String defaultText) {
    String replacement = defaultText;

    switch (eventSize) {
      case 20:
        replacement = "10-20";
        break;
      case 50:
        replacement = "21-50";
        break;
      case 200:
        replacement = "50-200";
        break;
      case 500:
        replacement = "200-500";
        break;
      case 1000:
        replacement = "> 500";
        break;
    }

    return replacement;
  }

  Map<DateTime, CalendarBookingType> filterNextThreeDaysFromDate(
    Map<DateTime, CalendarBookingType> period,
    DateTime fromDate,
  ) {
    final toDate = fromDate.add(const Duration(days: 2));

    return period.entries
        .where(
          (entry) =>
              !entry.key.isBefore(fromDate) && !entry.key.isAfter(toDate),
        )
        .fold<Map<DateTime, CalendarBookingType>>({}, (map, entry) {
          map[entry.key] = entry.value;
          return map;
        });
  }

  String formatEventPeriod(
    Map<DateTime, CalendarBookingType> period,
    String defaultText,
  ) {
    String replacement = defaultText;

    switch (period.length) {
      case 1:
        CalendarBookingType bookingType = period.entries.first.value;

        switch (bookingType) {
          case CalendarBookingType.forenoon:
            replacement = "Vormittags";
            break;
          case CalendarBookingType.afternoon:
            replacement = "Nachmittags";
            break;
          case CalendarBookingType.fullTime:
            replacement = "Ganztägig";
            break;
          default:
            break;
        }

        break;
      case 2:
      case 3:
        replacement = "Mehrtägig";
        break;
    }

    return replacement;
  }

  String formatEventOptions(Package package, String defaultText) {
    String replacement = defaultText;

    switch (package) {
      case Package.S:
        replacement = "Paket 1";
        break;
      case Package.M:
        replacement = "Paket 2";
        break;
      case Package.L:
        replacement = "Paket 3";
        break;
      case Package.X:
        replacement = "Keine Pakete";
        break;
      case Package.none:
        break;
    }

    return replacement;
  }

  Image _minimizeIcon(OverlayScreen overlayScreen) {
    switch (overlayScreen) {
      case OverlayScreen.location:
        return Image.asset(
          'assets/images/icon_event_location.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
      case OverlayScreen.booking:
        return Image.asset(
          'assets/images/giraffe.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
      case OverlayScreen.finished:
        return Image.asset(
          'assets/images/giraffe.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
      case OverlayScreen.calendar:
        return Image.asset(
          'assets/images/icon_event_calendar.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
      case OverlayScreen.help:
        return Image.asset(
          'assets/images/giraffe.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
      case OverlayScreen.summary:
        return Image.asset(
          'assets/images/giraffe.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
      case OverlayScreen.none:
        return Image.asset(
          'assets/images/giraffe.png',
          fit: BoxFit.cover,
          width: 32.0,
          height: 32.0,
        );
    }
  }

  String _assetPath(String identifier) {
    switch (identifier) {
      case 'choice':
        return 'assets/images/icon_event_type.png';
      case 'size':
        return 'assets/images/icon_event_size.png';
      case 'timeslot':
        return 'assets/images/icon_event_timeslot.png';
      case 'options':
        return 'assets/images/icon_event_options.png';
      case 'calendar':
        return 'assets/images/icon_event_calendar.png';
      case 'location':
        return 'assets/images/icon_event_location.png';
    }

    return 'assets/images/giraffe.png';
  }

  Widget _customButtonWithIcon(
    String label,
    String identifier,
    IconData icon,
    bool isActive,
      bool hasScenario
  ) {
    return isActive && hasScenario ?
    Flexible(
      fit: FlexFit.loose,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: ElevatedButton(
          onPressed: () => onButtonPressed(identifier),
          style: _buttonStyle(isActive),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: Baseline(
                  baseline: 20, // same as font size
                  baselineType: TextBaseline.alphabetic,
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: _textColor(isActive),
                      fontSize: 20,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                icon,
                size:
                    24, // 🔥 Adjust Icon to be visually balanced with fontSize 20
              ),
            ],
          ),
        ),
      ),
    ) : SizedBox.shrink();
  }

  Widget _customButton(String label, String identifier, bool isActive, bool hasScenario) {
    return isActive && hasScenario
        ? Flexible(
            fit: FlexFit.loose,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5.0),
              child: ElevatedButton(
                style: _buttonStyle(isActive),
                onPressed: () => onButtonPressed(identifier),
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: _textColor(isActive),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          )
        : SizedBox.shrink();
  }

  Widget _customButtonMobile(String identifier, bool isActive, bool hasScenario) {
    bool isVisible = false;

    switch (identifier) {
      case 'calendar':
        isVisible = hasScenario;
        break;
      case 'location':
        isVisible = true;
        break;
      case 'choice':
        isVisible = isActive && hasScenario;
        break;
      case 'size':
        isVisible = isActive && hasScenario;
        break;
      case 'timeslot':
        isVisible = isActive && hasScenario;
        break;
      case 'options':
        isVisible = isActive && hasScenario;
        break;
    }

    return Padding(
      padding: EdgeInsets.all(4.0),
      child: Visibility(
        visible: isVisible,
        replacement: SizedBox(width: 48, height: 48),
        child: CustomIconButton(
          isActive: isActive,
          assetPath: _assetPath(identifier),
          onPressed: () {
            onButtonPressed(identifier);
          },
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle(bool isActive) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFEFEFEF),
      foregroundColor: Color(0xFF666666),
      side: const BorderSide(color: Color(0xFF666666), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 12.0),
      minimumSize: Size(0, 48),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleSelected = ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF191919),
      side: const BorderSide(color: Color(0xFF13245B), width: 3.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 12.0),
      minimumSize: Size(0, 48),
      alignment: Alignment.center, // Ensure text is centered
    );

    return isActive ? buttonStyleSelected : buttonStyle;
  }

  Color _textColor(bool isActive) {
    return isActive ? Color(0xFF13245B) : Color(0xFF666666);
  }
}
