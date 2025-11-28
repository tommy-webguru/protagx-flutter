import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'calendar_submenu.dart';
import 'calendar_booking_type.dart';
import 'calendar_date.dart';
import 'package.dart';
import 'draft.dart';
import 'event_size.dart';
import 'event_type.dart';

class ResponsiveTwoRowWidget extends StatefulWidget {
  final GlobalKey? containerKey;
  final bool isMobile;
  final bool showTopLeft;
  final bool showTopRight;
  final CalendarDate date;
  final void Function(CalendarSubmenu) onButtonPressed;
  final void Function() onDone;
  final Function(double) onHeightChanged;

  const ResponsiveTwoRowWidget({
    super.key,
    required this.onButtonPressed,
    required this.onDone,
    required this.date,
    required this.isMobile,
    required this.containerKey,
    required this.showTopLeft,
    required this.showTopRight,
    required this.onHeightChanged,

  });

  @override
  State<ResponsiveTwoRowWidget> createState() =>
      ResponsiveTwoRowWidgetState();
}

class ResponsiveTwoRowWidgetState extends State<ResponsiveTwoRowWidget> {
  double lastKnownHeight = 0.0;
  bool disabled = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _notifyHeightIfChanged();
    });
  }

  @override
  void didUpdateWidget(ResponsiveTwoRowWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.date != oldWidget.date || widget.isMobile != oldWidget.isMobile) {
      _scheduleHeightNotification();
    }
  }

  void _scheduleHeightNotification() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyHeightIfChanged();
    });
  }

  void _notifyHeightIfChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final context = widget.containerKey?.currentContext;
        if (context != null) {
          final newHeight = context.size?.height ?? 0;
          if (newHeight != lastKnownHeight) {
            lastKnownHeight = newHeight;
            widget.onHeightChanged.call(newHeight);
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Draft>(
      builder: (context, draft, child) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            _scheduleHeightNotification();

            return Container(
                key: widget.containerKey,
                width: double.infinity,
                margin: const EdgeInsets.only(top: 0),
                padding: const EdgeInsets.only(
                    top: 16.0, left: 10.0, right: 10.0, bottom: 16.0),
                decoration: BoxDecoration(
                  color: Color(0xFFBDCDE7),
                  border: Border.all(
                    color: Color(0xFF666666),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: widget.showTopLeft ? Radius.zero : const Radius
                        .circular(10),
                    topRight: widget.showTopRight ? Radius.zero : const Radius
                        .circular(10),
                    bottomLeft: const Radius.circular(12),
                    bottomRight: const Radius.circular(12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // First Row: Buttons
                    Visibility(
                      visible: widget.date.bookingAm
                          .trim()
                          .isEmpty ||
                          widget.date.bookingPm
                              .trim()
                              .isEmpty,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 10.0),
                        child: Visibility(
                          visible: widget.isMobile,
                          replacement: Row(
                            spacing: 10.0,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: _buildButtons(draft, widget.isMobile),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _buildButtons(draft, widget.isMobile),
                          ),
                        ),
                      ),
                    ),
                    _buildContent(draft, widget.isMobile),
                  ],
                )
            );
          },
        );
      });
  }

  Widget _buildContent(Draft draft, bool isMobile) {
    final buttonStyleDone = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFF324fa3),
      foregroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFF13245B), width: 3.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      minimumSize: Size(160, 48),
      alignment: Alignment.center, // Ensure text is centered
    );

    return isMobile ?
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      Visibility(
        visible: isTimeSlotOccupied(),
        replacement: Padding(
          padding: const EdgeInsets.only(
            right: 4.0,
            top: 15.0,
            bottom: 15.0,
          ),
          child: Text(
            "Frei buchbar. Bitte wähle Art, Größe, Zeiten und Pakete.",
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [
              Visibility(
                visible: widget.date.bookingAm.trim().isNotEmpty,
                child: _buildRow("Vormittags:", widget.date.bookingAm),
              ),
              Visibility(
                visible: widget.date.bookingPm.trim().isNotEmpty,
                child: _buildRow("Nachmittags:", widget.date.bookingPm),
              ),
            ],
          ),
        ),
      ),
      SizedBox(height: 20.0),
      Visibility(
        visible: _missionReady(draft, widget.date),
        replacement: SizedBox.shrink(),
        child: Align(alignment: Alignment.centerRight, child: Padding(padding: EdgeInsets.only(bottom: 20.0), child: ElevatedButton(
          style: buttonStyleDone,
          onPressed: disabled
              ? null
              : () async {
            setState(() {
              disabled = true;
            });
            Future.delayed(Duration(milliseconds: 500), () {
              widget.onDone();
            });
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Baseline(
                baseline: 20, // same as font size
                baselineType: TextBaseline.alphabetic,
                child: Text(
                  'Übernehmen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (disabled)
                Container(
                  color: Colors.transparent,
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
        ),
      ),
      )
    ],) :
    Stack(
      children: [
        Visibility(
          visible: "${widget.date.bookingAm}${widget.date.bookingPm}"
              .trim()
              .isNotEmpty,
          replacement: Padding(
            padding: const EdgeInsets.only(
              right: 4.0,
              top: 15.0,
              bottom: 15.0,
            ),
            child: Text(
              "Frei buchbar. Bitte wähle Art, Größe, Zeiten und Pakete.",
              style: TextStyle(
                color: Color(0xFF13245B),
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                Visibility(
                  visible: widget.date.bookingAm.trim().isNotEmpty,
                  child: _buildRow("Vormittags:", widget.date.bookingAm),
                ),
                Visibility(
                  visible: widget.date.bookingPm.trim().isNotEmpty,
                  child: _buildRow("Nachmittags:", widget.date.bookingPm),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 0.0,
          bottom: 0.0,
          child: Visibility(
            visible: _missionReady(draft, widget.date),
            replacement: SizedBox.shrink(),
            child: ElevatedButton(
              style: buttonStyleDone,
              onPressed: disabled
                  ? null
                  : () async {
                setState(() {
                  disabled = true;
                });
                Future.delayed(Duration(milliseconds: 500), () {
                  widget.onDone();
                });
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Baseline(
                    baseline: 20, // same as font size
                    baselineType: TextBaseline.alphabetic,
                    child: Text(
                      'Übernehmen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (disabled)
                    Container(
                      color: Colors.transparent,
                      child: const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool _missionReady(Draft draft, CalendarDate calendarDate) {
    Map<DateTime, CalendarBookingType> period = filterNextThreeDaysFromDate(
      draft.period,
      calendarDate.date,
    );

    bool isActive = period.isNotEmpty;
    bool availableOK = widget.date.bookingAm.trim().isEmpty || widget.date.bookingPm.trim().isEmpty;
    bool eventTypeOK = draft.eventType != EventType.none;
    bool periodOK = draft.period.isNotEmpty;
    bool eventSizeOK = draft.eventSize != EventSize.none;
    bool eventPackageOK = draft.package != Package.none;

    return eventTypeOK &&
        periodOK &&
        eventSizeOK & eventPackageOK &&
        availableOK &&
        isActive;
  }

  ButtonStyle _buttonStyle(int index, Draft draft, CalendarDate calendarDate) {
    bool isActive = false;

    switch (index) {
      case 0:
        isActive = draft.eventType != EventType.none;
        break;
      case 1:
        Map<DateTime, CalendarBookingType> period = filterNextThreeDaysFromDate(
          draft.period,
          calendarDate.date,
        );
        isActive = period.isNotEmpty;
        break;
      case 2:
        isActive = draft.eventSize != EventSize.none;
        break;
      case 3:
        isActive = draft.package != Package.none;
        break;
    }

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
      //minimumSize: Size(120, 48),
      minimumSize: Size(0, 48),
      alignment: Alignment.center, // Ensure text is centered
    );

    return isActive ? buttonStyleSelected : buttonStyle;
  }

  Color _textColor(int index, Draft draft, CalendarDate calendarDate) {
    bool isActive = false;

    switch (index) {
      case 0:
        isActive = draft.eventType != EventType.none;
        break;
      case 1:
        Map<DateTime, CalendarBookingType> period = filterNextThreeDaysFromDate(
          draft.period,
          calendarDate.date,
        );
        isActive = period.isNotEmpty;
        break;
      case 2:
        isActive = draft.eventSize != EventSize.none;
        break;
      case 3:
        isActive = draft.package != Package.none;
        break;
    }

    return isActive ? Color(0xFF13245B) : Color(0xFF666666);
  }

  List<Widget> _buildButtons(Draft draft, bool isMobile) {
    final List<String> buttonLabel = ["Art", "Zeiten", "Größe", "Pakete"];

    return isMobile
        ? [
            Row(
              spacing: 10.0,
              children: [
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ElevatedButton(
                      style: _buttonStyle(0, draft, widget.date),
                      onPressed: () {
                        widget.onButtonPressed(CalendarSubmenu.choice);
                      },
                      child: Text(
                        _buildLabelText(0, buttonLabel, draft, widget.date, isMobile),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: _textColor(0, draft, widget.date),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ElevatedButton(
                      style: _buttonStyle(1, draft, widget.date),
                      onPressed: () {
                        widget.onButtonPressed(CalendarSubmenu.timeslot);
                      },
                      child: Text(
                        _buildLabelText(1, buttonLabel, draft, widget.date, isMobile),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: _textColor(1, draft, widget.date),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              spacing: 10.0,
              children: [
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ElevatedButton(
                      style: _buttonStyle(2, draft, widget.date),
                      onPressed: () {
                        widget.onButtonPressed(CalendarSubmenu.size);
                      },
                      child: Text(
                        _buildLabelText(2, buttonLabel, draft, widget.date, isMobile),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: _textColor(2, draft, widget.date),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ElevatedButton(
                      style: _buttonStyle(3, draft, widget.date),
                      onPressed: () {
                        widget.onButtonPressed(CalendarSubmenu.options);
                      },
                      child: Text(
                        _buildLabelText(3, buttonLabel, draft, widget.date, isMobile),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: _textColor(3, draft, widget.date),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ]
        :
          List.generate(4, (index) {
            return Expanded(
              child: ElevatedButton(
                  style: _buttonStyle(index, draft, widget.date),
                  onPressed: () {
                    switch(index + 1) {
                      case 1:
                        widget.onButtonPressed(CalendarSubmenu.choice);
                        break;
                      case 2:
                        widget.onButtonPressed(CalendarSubmenu.timeslot);
                        break;
                      case 3:
                        widget.onButtonPressed(CalendarSubmenu.size);
                        break;
                      case 4:
                        widget.onButtonPressed(CalendarSubmenu.options);
                        break;
                    }
                  },
                  child: Text(
                    _buildLabelText(index, buttonLabel, draft, widget.date, isMobile),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: _textColor(index, draft, widget.date),
                      fontSize: 20,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            );
          });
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

  String _buildLabelText(
    int index,
    List<String> buttonLabel,
    Draft draft,
    CalendarDate calendarDate,
    bool isMobile,
  ) {
    String buttonText = buttonLabel[index];
    String replacement = buttonText;

    switch (index) {
      case 0:
        switch (draft.eventType) {
          case EventType.culture:
            replacement = isMobile ? "Kultur" : "Kulturveranstaltung";
            break;
          case EventType.info:
            replacement = isMobile ? "Info" : "Infoveranstaltung";
            break;
          case EventType.market:
            replacement = isMobile ? "Markt" : "Marktveranstaltung";
            break;
          default:
            break;
        }

        buttonText = draft.eventType == EventType.none
            ? buttonText
            : replacement;
        break;
      case 1:
        Map<DateTime, CalendarBookingType> period = filterNextThreeDaysFromDate(
          draft.period,
          calendarDate.date,
        );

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

        buttonText = period.isEmpty ? buttonText : replacement;
        break;
      case 2:
        switch (draft.participants) {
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

        buttonText = draft.eventSize == EventSize.none
            ? buttonText
            : replacement;
        break;
      case 3:
        switch (draft.package) {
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

        buttonText = draft.package == Package.none ? buttonText : replacement;
        break;
    }

    return buttonText;
  }

  Widget _buildRow(String label, String content) {
    return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
            label,
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
        Expanded(child: Text(
            content,
            softWrap: true,
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),
          )
      ],
    );
  }

  bool isTimeSlotOccupied() {
    return widget.date.bookingAm.trim().isNotEmpty || widget.date.bookingPm.trim().isNotEmpty;
  }
}
