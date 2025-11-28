import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'overlay_screen.dart';
import 'stacked_seven_days_widget.dart';
import 'calendar_submenu.dart';
import 'event_size.dart';
import 'package.dart';
import 'calendar_filter.dart';
import 'draft.dart';
import 'event_type.dart';
import 'expandable_info_container.dart';
import 'external_support_notifier.dart';
import 'month_selector.dart';
import 'overlapping_title_widget.dart';
import 'weekday_title_widget.dart';

class OverlayCalendar extends StatefulWidget {
  final CalendarSubmenu showSubmenu;
  final DateTime dateTime;
  final bool isMobile;
  final Function() onDone;
  final Function() onClose;
  final Function(DateTime) onChange;

  const OverlayCalendar({
    super.key,
    required this.isMobile,
    required this.showSubmenu,
    required this.dateTime,
    required this.onChange,
    required this.onDone,
    required this.onClose
  });

  @override
  State<OverlayCalendar> createState() => OverlayCalendarState();
}

class OverlayCalendarState extends State<OverlayCalendar> {
  final GlobalKey _externalSupportKey = GlobalKey();
  bool _isExpanded = true;
  DateTime _dateTime = DateTime.now();
  bool _visibilityDoneButton = false;
  bool _externalSupportNeeded = false;

  @override
  void initState() {
    super.initState();
    print("#### OverlayCalendarState initState: $this, key: $_externalSupportKey");

    _dateTime = widget.dateTime;
    _isExpanded = !widget.isMobile;

    if (widget.showSubmenu != CalendarSubmenu.none) {
      _isExpanded = false;
    }
  }

  @override
  void dispose() {
    print("#### OverlayCalendarState dispose: $this, key: $_externalSupportKey");
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;

    return Consumer<Draft>(
          builder: (context, draft, child)
          {
            return Center(
      child: OverlappingTitleWidget(
        key: const ValueKey('titleWidget'),
        isPushedDown: false,
        overlayScreen: OverlayScreen.calendar,
        centerOnBuild: true,
        extendedHeight: true,
        isMobile: widget.isMobile,
        onClose: () {
          widget.onClose();
        },
        title: widget.isMobile ? draft.getDraft().location.name : "Buchungskalender",
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              color: Colors.white,
              padding: EdgeInsets.only(
                top: 20.0,
                bottom: 20.0,
                left: paddingHorizontal,
                right: paddingHorizontal,
              ),
              child: Column(
                children: [
                  Visibility(
                    key: _externalSupportKey,
                    visible: _externalSupportNeeded,
                    replacement: ExpandableInfoContainer(
                      hasPrefix: false,
                      isExpanded: _isExpanded,
                      title:
                          "Datum der Veranstaltung",
                      description:
                          "Bitte wähle im Buchungskalender das gewünschte Veranstaltungsdatum durch Klicken auf den entsprechenden Tag. Verfügbare Termine sind farblich hervorgehoben. Nach Auswahl des Datums erscheinen die verfügbaren Uhrzeiten und ggf. weitere buchbare Optionen. Nur freie Termine können ausgewählt und verbindlich gebucht werden. Achte darauf, dass deine Auswahl vollständig ist, bevor du fortfährst.",
                      onClose: () {
                        setState(() {
                          _isExpanded = false;
                        });
                      },
                    ),
                    child: ExpandableInfoContainer(
                      hasPrefix: false,
                      link: "https://stadtplatz.de/veranstaltungsidee",
                      isExpanded: _isExpanded,
                      title:
                          "Du planst eine Veranstaltung mit mehr als drei Tagen Dauer?",
                      description:
                          "Reiche dein Vorhaben über das Formular auf <b><u>stadtplatz.de</u></b> ein. So kannst du smarte Nutzungen mit besonderen Anforderungen im öffentlichen Raum umsetzen – flexibel, temporär und ohne zusätzliche Sondergenehmigung.",
                      onClose: () {
                        setState(() {
                          _isExpanded = false;
                        });
                      },
                    ),
                  ),
                  MonthSelector(
                    initialDate: _dateTime,
                    onUpdate: (dateTime) {
                      setState(() {
                        _dateTime = dateTime;
                        widget.onChange(dateTime);
                      });
                    },
                  ),
                  Visibility(
                    visible: !widget.isMobile,
                    child: CalendarFilter(
                      isMobile: widget.isMobile,
                    selection: [],
                    onSelectionChanged: (filter) {

                    },
                  ),
                  ),
                  WeekdayTitleWidget(isMobile: widget.isMobile),
                  StackedSevenDaysWidget(
                    selectedSubmenu: widget.showSubmenu,
                    isMobile: widget.isMobile,
                    dateTime: _dateTime,
                    onSelected: (selected) {
                      setState(() {
                        _visibilityDoneButton = !selected && _missionReady(draft);
                        if (selected) {
                          _externalSupportNeeded = false;
                        }
                      });
                    },
                    onExternalLink: () {
                      setState(() {
                        _externalSupportNeeded = true;
                        _isExpanded = true;
                      });
                      context.read<ExternalSupportNotifier>().requestScrollToKey(_externalSupportKey);
                    }, onReady: () {
                      widget.onDone();
                    },
                  ),
                  SizedBox(height: 20.0),

                  Visibility(
                    visible: _visibilityDoneButton,
                    replacement: SizedBox(height: 48.0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF324fa3),
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Color(0xFF13245B),
                            width: 3.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: EdgeInsets.zero,
                          minimumSize: Size(300, 48),
                          alignment:
                              Alignment.center, // Ensure text is centered
                        ),
                        onPressed: () {
                          widget.onDone();
                        },
                        child: Baseline(
                          baseline: 20, // same as font size
                          baselineType: TextBaseline.alphabetic,
                          child: Text(
                            'Angaben Übernehmen',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0),
                ],
              ),
            ),
            Visibility(
              visible: !_isExpanded,
              child: Positioned(
                top: 20.0,
                right: widget.isMobile ? 20 : 60.0,
                child: SizedBox(
                width: 32,
                height: 32,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    side: const BorderSide(color: Color(0xFF666666), width: 2),
                  ),
                  onPressed: () => setState(() {
                    _isExpanded = true;
                  }),
                  child: Text(
                    'i',
                    style: TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 20,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              ),
            ),
          ],
        ),
      ),
      );
          }
          );
  }

  bool _missionReady(Draft draft) {
    bool availableOK =  draft.period.isNotEmpty;
    bool eventTypeOK = draft.eventType != EventType.none;
    bool periodOK = draft.period.isNotEmpty;
    bool eventSizeOK = draft.eventSize != EventSize.none;
    bool eventPackageOK = draft.package != Package.none;

    return eventTypeOK && periodOK && eventSizeOK & eventPackageOK && availableOK;
  }
}
