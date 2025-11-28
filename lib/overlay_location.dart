import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'overlay_screen.dart';
import 'responsive_clickable_containers.dart';
import 'application.dart';
import 'category_widget.dart';
import 'draft.dart';
import 'event_type.dart';
import 'expandable_info_container.dart';
import 'location.dart';
import 'order.dart';
import 'overlapping_title_widget.dart';
import 'store.dart';
import 'time_slot.dart';

class OverlayLocation extends StatefulWidget {
  final Location location;
  final bool isMobile;
  final Function() onDone;
  final Function() onClose;
  const OverlayLocation({
    super.key,
    required this.onDone,
    required this.onClose,
    required this.isMobile,
    required this.location,
  });

  @override
  State<OverlayLocation> createState() => OverlayLocationState();
}

class OverlayLocationState extends State<OverlayLocation> {
  bool _isExpanded = true;
  bool isLoading = false;
  bool buttonPushed = false;

  @override
  void initState() {
    super.initState();

    _isExpanded = !widget.isMobile;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<Store, Order, Draft>(
      builder: (context, store, order, draft, child) {
        var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;
        return Center(
          child: OverlappingTitleWidget(
            isPushedDown: false,
              overlayScreen: OverlayScreen.location,
            key: const ValueKey('titleWidget'),
            onClose: () {
              widget.onClose();
            },
            isMobile: widget.isMobile,
            centerOnBuild: true,
            extendedHeight: true,
            title: widget.location.name,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  color: Colors.white,
                  // height: widget.isMobile ? null : constraints.maxHeight - footerHeight,
                  padding: EdgeInsets.only(
                    top: 20.0,
                    bottom: 20.0,
                    left: paddingHorizontal,
                    right: paddingHorizontal,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExpandableInfoContainer(
                        hasPrefix: true,
                        isExpanded: _isExpanded,
                        title: widget.location.name,
                        description: widget.location.description,
                        onClose: () {
                          setState(() {
                            _isExpanded = false;
                          });
                        },
                      ),
                      Text(
                        'Veranstaltung planen',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 27,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10.0),
                      Text(
                        'Wähle Deine Veranstaltungskategorie aus.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 10.0),

                      ResponsiveClickableContainers(
                        isMobile: widget.isMobile,
                        widgets: [
                          CategoryWidget(
                            title: "Märkte",
                            content:
                                "Lokale Produkte, Kunsthandwerk & Trödel anbieten",
                            src:
                                "assets/images/had-vhp-planning-market.jpg",
                            onTap: () {
                              onCategoryClicked(store, draft, EventType.market);
                            },
                          ),
                          CategoryWidget(
                            title: "Kulturveranstaltungen",
                            content:
                                "Konzerte, Theater & Performances aufführen",
                            src:
                                "assets/images/had-vhp-planning-culture.jpg",
                            onTap: () {
                              onCategoryClicked(store, draft, EventType.culture);
                            },
                          ),
                          CategoryWidget(
                            title: "Infoveranstaltungen",
                            content:
                                "Messen, Präsentations- & Informationsformate organisieren",
                            src: "assets/images/had-vhp-planning-info.jpg",
                            onTap: () {
                              onCategoryClicked(store, draft, EventType.info);
                            },
                          ),
                        ],
                      ),


                      SizedBox(height: 20.0),

                      Align(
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
                            onButtonDoneClicked(store, draft);
                          },
                          child: Baseline(
                            baseline: 20, // same as font size
                            baselineType: TextBaseline.alphabetic,
                            child: Text(
                              'Weiter zur Datumsauswahl',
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
                          side: const BorderSide(
                            color: Color(0xFF666666),
                            width: 2,
                          ),
                        ),
                        onPressed:
                            () => setState(() {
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
                if (isLoading || (!store.hasScenarios() && buttonPushed)) ...[
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                      child: Container(
                        color: Colors.black.withAlpha(20),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 200,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: isLoading ? SizedBox(
                        width: 60,
                        height: 60,
                        child:  CircularProgressIndicator(
                          strokeWidth: 6.0,
                          color: Colors.white,
                        ),
                      ) : Text(
                        'Dieser Ort ist noch nicht buchbar!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(
                              blurRadius:10.0,  // shadow blur
                              color: Color(0xFFE40422), // shadow color
                              offset: Offset(2.0,2.0), // how much shadow will be shown
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  static DateTime getLeadTime(DateTime date, int leadTimeInMonth) {
    var year = date.year + ((date.month + leadTimeInMonth) ~/ 12);
    var month = (date.month + leadTimeInMonth) % 12;
    if (month == 0) month = 12;
    var day = date.day;

    // Adjust day if the result is an invalid date, e.g., adding a month to January 31st
    if (day > 28) {
      day = min(day, DateTime(year, month + leadTimeInMonth, 0).day);
    }

    return DateTime(year, month, day, date.hour, date.minute, date.second, date.millisecond, date.microsecond);
  }

  void onCategoryClicked(Store store, Draft draft, EventType eventType) {
    if (!store.hasScenarios()) {
      setState(() {
        isLoading = true;
        buttonPushed = true;
      });
      Future.delayed(const Duration(seconds: 1), () async {
        await store.updateScenarios();
        if (mounted) {
          if (store.hasScenarios()) {
            updateApplication(store, draft, eventType);
            widget.onDone();
          } else {
            setState(() {
              isLoading = false;
            });
          }
        }
      });
    } else {
      updateApplication(store, draft, eventType);
      widget.onDone();
    }
  }

  void onButtonDoneClicked(Store store, Draft draft) {
    if (!store.hasScenarios()) {
      setState(() {
        isLoading = true;
        buttonPushed = true;
      });
      Future.delayed(const Duration(seconds: 1), () async {
        await store.updateScenarios();
        if (mounted) {
          if (store.hasScenarios()) {
            updateApplication(store, draft, EventType.none);
            widget.onDone();
          } else {
            setState(() {
              isLoading = false;
            });
          }
        }
      });

    } else {
      updateApplication(store, draft, EventType.none);
      widget.onDone();
    }
  }

  void updateApplication(Store store, Draft draft, EventType eventType) {
    if (EventType.none == eventType) {
      Application application = Application(
        uuid: const Uuid().v1(),
      );
      application.setLocation(store.location);
      application.setNonprofit(store.nonprofit);
      draft.setDraft(application);
    } else {
      Application application = draft.getDraft();
      application.setLocation(store.location);
      application.setEventType(eventType);
      application.setNonprofit(store.nonprofit);

      TimeSlot timeSlot = application.timeSlot;
      if (timeSlot.startTime.year == 0) {
        timeSlot.startTime = getLeadTime(store.timeSlot.startTime, 1);
        timeSlot.endTime = getLeadTime(store.timeSlot.endTime, 1);
        application.setTimeSlot(timeSlot);
      }

      draft.setDraft(application);
      draft.updateEventType(eventType);
    }
  }
}
