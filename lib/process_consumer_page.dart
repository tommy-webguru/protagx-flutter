import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'overlay_3d_model_viewer.dart';
import 'product.dart';
import 'svg_interactive_map_placeholder.dart';
import 'calendar_submenu.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'overlay_intro.dart';
import 'package.dart';
import 'application.dart';
import 'bottom_overlay_with_image.dart';
import 'draft.dart';
import 'floating_button_overlay.dart';
import 'location.dart';
import 'order.dart';
import 'osm_map_widget.dart';
import 'overlapping_title_widget.dart';
import 'overlay_calendar.dart';
import 'overlay_screen.dart';
import 'page_view_cubit.dart';
import 'scenario.dart';
import 'step_five_page.dart';
import 'step_four_page.dart';
import 'step_six_page.dart';
import 'overlay_location.dart';
import 'store.dart';
import 'time_slot.dart';

class ProcessConsumerPage extends StatefulWidget {
  final OverlayScreen overlayScreen;

  const ProcessConsumerPage({super.key, required this.overlayScreen});

  @override
  State<ProcessConsumerPage> createState() => ProcessConsumerPageState();
}

class ProcessConsumerPageState extends State<ProcessConsumerPage>
    with SingleTickerProviderStateMixin {
  bool _showLocalModal = false;
  String pathIndex = "";
  bool isTitleWidgetVisible = true;
  bool isPushedDown = false;
  OverlayScreen overlayScreen = OverlayScreen.help;
  CalendarSubmenu calendarSubmenu = CalendarSubmenu.none;
  late Future<List<Location>> _locationFuture;
  String svg = "";
  final GlobalKey _osmMapBoundaryKey = GlobalKey();
  Uint8List? _mapScreenshotBytes;

  @override
  void initState() {
    super.initState();

    if (widget.overlayScreen != OverlayScreen.none) {
      overlayScreen = widget.overlayScreen;
    }
    print("########### ProcessConsumerPageState initState ${overlayScreen.name}");

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadSvgFromUrl();
    });

    _locationFuture = buildLocation();
  }

  Future<void> _loadSvgFromUrl() async {
    // final url = Uri.parse('https://svg.fair-urban-space.de/svg/svg.svg');
    final url = Uri.parse('https://mariankulisch.de/cors-file-server.php?file=svg.svg');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            svg = response.body;
          });
        }
      } else {
        print('Fehler beim Laden des SVGs: Statuscode ${response.statusCode}');
        if (mounted) {
          setState(() {
            svg = "";
          });
        }
      }
    } catch (e) {
      print('Fehler beim Laden des SVGs: $e');
      String asset = await rootBundle.loadString('assets/images/svg.svg');
      if (mounted) {
        setState(() {
          svg = asset;
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant ProcessConsumerPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.overlayScreen != widget.overlayScreen) {
      // trigger animation or update
      setState(() {
        overlayScreen = widget.overlayScreen;
      });
    }
  }

  Future<void> _captureMapScreenshot() async {
    try {
      RenderRepaintBoundary boundary = _osmMapBoundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: MediaQuery.of(context).devicePixelRatio); // pixelRatio für Schärfe
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        setState(() {
          _mapScreenshotBytes = byteData.buffer.asUint8List();
        });
      }
      image.dispose(); // Wichtig: ui.Image manuell disposen
    } catch (e) {
      print("Error capturing screenshot: $e");
      setState(() {
        _mapScreenshotBytes = null; // Im Fehlerfall zurücksetzen
      });
    }
  }

  Future<List<Location>> buildLocation() async {
    Store store = Provider.of<Store>(context, listen: false);

    if (store.locations.isNotEmpty) {
      print("###### buildLocation: Using existing locations from store.");
      return store.locations;
    }

    print("###### buildLocation: Fetching new locations via store.updateLocations().");
    try {
      List<Location> loadedLocations = await store.updateLocations().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print("###### buildLocation: Timeout occurred while fetching locations.");
          throw TimeoutException(
            'Timeout: Locations konnten nicht innerhalb von 10 Sekunden geladen werden.',
          );
        },
      );

      if (loadedLocations.isEmpty) {
        print("###### buildLocation: Fetched locations, but the list is empty.");
        throw Exception("Keine Locations gefunden nach dem Update.");
      }

      print("###### buildLocation: Successfully fetched locations: ${loadedLocations.length} items.");
      return loadedLocations;

    } on TimeoutException catch (e) {
      print("###### buildLocation: TimeoutException caught - $e");
      rethrow;
    } on Exception catch (e) {
      print("###### buildLocation: Generic Exception caught - $e");
      throw Exception('Fehler beim Laden der Locations: $e');
    }
  }

  void _openModal(Order order, String pathIndex) {
    Product product = order.getProduct(pathIndex);
    Package package = order.package;

    if (product.sku > 0) {
      if (product.packages.isEmpty || product.packages.contains(package)) {
        if (mounted) {
          setState(() {
            this.pathIndex = pathIndex;
            _showLocalModal = true;
          });
        }
      }
    }
  }

  void _closeModal() {
    setState(() {
      _showLocalModal = false;
      pathIndex = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.

    final isMobile = MediaQuery.of(context).size.width < 650;



    return Consumer3<Store, Order, Draft>(
      builder: (context, store, order, draft, child) {
        Application application = draft.getDraft();
        EventType eventType = application.eventType;
        EventSize eventSize = application.eventSize;

        return BlocConsumer<PageViewCubit, int>(
          builder: (context, page) {
            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Visibility(
                  visible: OverlayScreen.booking == overlayScreen,
                  replacement: RepaintBoundary(
                      key: _osmMapBoundaryKey,
                      child: FutureBuilder<List<Location>>(
                    future: _locationFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(child: Text('Fehler: ${snapshot.error}'));
                      }

                      final locations = snapshot.data!;
                      return OsmMapWidget(
                        locations: getMapEntries(locations),
                        onMarkerTap: (position) {
                          handleMarkerTap(store, position);
                        },
                      );
                    },
                  )),
                    child: SvgMapInteractiveMapPlaceholder(
                        svg: svg,
                        eventType: eventType,
                        eventSize: eventSize,
                        isMobile: isMobile,
                      initialScreenshot: _mapScreenshotBytes,
                      onTap: (pathIndex) {
                          _openModal(order, pathIndex);
                      },)
                ),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child:
                    _buildWidget(
                      store,
                      order,
                      draft,
                      overlayScreen,
                      isTitleWidgetVisible,
                      isMobile,
                    ),
                ),

                // Modal only shown when needed
                if (_showLocalModal)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _closeModal,
                      child: Overlay3DModelViewer(
                          product: order.getProduct(pathIndex),
                        onClose: () {
                            print("close... here");
                          _closeModal();
                        },
                        onChanged: (id , counter) {
                          setState(() {
                            order.updatePosition(id, counter);
                            draft.getDraft().setOrder(
                              order.positions.values.toList(),
                            );
                          });
                        },
                          isMobile: isMobile)
                    ),
                  ),

                FloatingButtonOverlay(
                  overlayScreen: overlayScreen,
                  application: application,
                  position: isMobile ? OverlayPosition.bottom : OverlayPosition.top,
                  showTitleButton: !isTitleWidgetVisible,
                  hasScenario: store.hasScenarios(),
                  title: getTitle(store, order, overlayScreen),
                  onTitleButtonPressed: () {
                    setTitleWidgetVisibility(true);
                  },
                  onButtonPressed: (label) {
                    handleButtonPressed(draft, label);
                  },
                  onImageTap: () {
                    handleImageTap();
                  },
                ),

                Visibility(
                  visible: !isMobile,
                  child: BottomOverlayWithImage(onImageTap: handleImageTap),
                ),
              ],
            );
          },
          listener: (BuildContext context, int state) {
            setState(() {
              switch (state) {
                case 3:
                  overlayScreen = OverlayScreen.booking;
                  break;
                case 4:
                  overlayScreen = OverlayScreen.summary;
                  break;
                case 5:
                  overlayScreen = OverlayScreen.finished;
                  break;
              }
            });
          },
        );
      },
    );
  }

  Widget _buildWidget(
    Store store,
    Order order,
    Draft draft,
    OverlayScreen choice,
    bool isTitleWidgetVisible,
    bool isMobile,
  ) {
    if (isTitleWidgetVisible) {
      switch (choice) {
        case OverlayScreen.help:
          return OverlayIntro(
            isMobile: isMobile,
            onDone: () {
              handleDonePressed(draft);
            },
            onClose: () {
              setTitleWidgetVisibility(false);
            }, onExit: () {
              handleExitPressed();
          },
          );
        case OverlayScreen.calendar:
          DateTime dateTime = getLeadTime(DateTime.now(), 1);
          if (calendarSubmenu != CalendarSubmenu.none) {
            Application application = draft.getDraft();
            dateTime = application.timeSlot.startTime;
          }
          return OverlayCalendar(
            key: ValueKey(calendarSubmenu),
            dateTime: dateTime,
            showSubmenu: calendarSubmenu,
            isMobile: isMobile,
            onDone: () {
              handleCalendarDone(store, order, draft);
            },
            onClose: () {
              setTitleWidgetVisibility(false);
            },
            onChange: (dateTime) {
              setState(() {
                calendarSubmenu = CalendarSubmenu.none;
              });
            },
          );
        case OverlayScreen.location:
          return OverlayLocation(
            location: store.location,
            isMobile: isMobile,
            onDone: () {
              handleDonePressed(draft);
            },
            onClose: () {
              setTitleWidgetVisibility(false);
            },
          );
        case OverlayScreen.booking:
          return Center(
                child: OverlappingTitleWidget(
                  isPushedDown: isPushedDown,
                  overlayScreen: overlayScreen,
                  isMobile: isMobile,
                  key: const ValueKey('titleWidget'),
                  onClose: () {
                    setTitleWidgetVisibility(false);
                  },
                  title: order.getEventCategory().getDescription(),
                  centerOnBuild: true,
                  extendedHeight: true,
                  child: StepFourPage(isMobile: isMobile),
                ),
              );

        case OverlayScreen.summary:
          return Center(
                child: OverlappingTitleWidget(
                  isPushedDown: false,
                  overlayScreen: OverlayScreen.summary,
                  isMobile: isMobile,
                  key: const ValueKey('titleWidget'),
                  onClose: () {
                    setTitleWidgetVisibility(false);
                  },
                  title: "Zusammenfassung",
                  centerOnBuild: true,
                  extendedHeight: true,
                  child: StepFivePage(isMobile: isMobile),
                ),
              );

        case OverlayScreen.finished:
          return Center(
                child: OverlappingTitleWidget(
                  isPushedDown: false,
                  overlayScreen: OverlayScreen.finished,
                  isMobile: isMobile,
                  key: const ValueKey('titleWidget'),
                  onClose: () {
                    setTitleWidgetVisibility(false);
                  },
                  title: "Buchungsbestätigung",
                  centerOnBuild: true,
                  extendedHeight: true,
                  child: StepSixPage(isMobile: isMobile),
                ),
              );

        case OverlayScreen.none:
          return SizedBox.shrink();
      }
    }

    return const SizedBox.shrink();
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

  List<MapEntry<LatLng, String>> getMapEntries(List<Location> locations) {
    List<MapEntry<LatLng, String>> items = List<MapEntry<LatLng, String>>.empty(
      growable: true,
    );

    for (Location location in locations) {
      items.add(
        MapEntry(LatLng(location.latitude, location.longitude), location.name),
      );
    }

    return items;
  }

  String getTitle(Store store, Order order, OverlayScreen option) {
    switch (option) {
      case OverlayScreen.help:
        return "So geht's!"; // help
      case OverlayScreen.calendar:
        return "Buchungskalender"; // schedule
      case OverlayScreen.location:
        return store.location.name; // location
      case OverlayScreen.booking:
        return order.getEventCategory().getDescription();
      case OverlayScreen.summary:
        return "Zusammenfassung"; // summary
      case OverlayScreen.finished:
        return "Buchungsbestätigung"; // finished
      case OverlayScreen.none:
        return "Demo";
    }
  }

  void handleMarkerTap(Store store, LatLng position) async {
    for (Location location in store.locations) {
      if (location.latitude == position.latitude &&
          location.longitude == position.longitude) {
        store.setLocation(location);
        await store.updateScenarios();
        break;
      }
    }

    setState(() {
      overlayScreen = OverlayScreen.location;
      isTitleWidgetVisible = true;
    });
  }

  void handleButtonPressed(Draft draft, String identifier) {
    Application application = draft.getDraft();
    Location location = application.location;

    setState(() {
      switch (identifier.toLowerCase()) {
        case "choice":
          overlayScreen = (location.id > 0) ? OverlayScreen.calendar : OverlayScreen.location;
          calendarSubmenu = CalendarSubmenu.choice;
          break;
        case "timeslot":
          overlayScreen = (location.id > 0) ? OverlayScreen.calendar : OverlayScreen.location;
          calendarSubmenu = CalendarSubmenu.timeslot;
          break;
        case "size":
          overlayScreen = (location.id > 0) ? OverlayScreen.calendar : OverlayScreen.location;
          calendarSubmenu = CalendarSubmenu.size;
          break;
        case "options":
          overlayScreen = (location.id > 0) ? OverlayScreen.calendar : OverlayScreen.location;
          calendarSubmenu = CalendarSubmenu.options;
          break;
        case "calendar":
            overlayScreen = (location.id > 0) ? OverlayScreen.calendar : OverlayScreen.location;
            calendarSubmenu = CalendarSubmenu.none;
          break;
        case "location":
          overlayScreen = OverlayScreen.location;
          calendarSubmenu = CalendarSubmenu.none;
          break;
        case "help":
          overlayScreen = OverlayScreen.help;
          calendarSubmenu = CalendarSubmenu.none;
          break;
      }
    });

    setState(() {
      isTitleWidgetVisible = true;
    });
  }

  void handleImageTap() {
    setState(() {
      overlayScreen = OverlayScreen.help;
      isTitleWidgetVisible = true;
    });
  }

  void handleDonePressed(Draft draft) {
    Application application = draft.getDraft();

    setState(() {
      overlayScreen =
      (application.location.id > 0) ? OverlayScreen.calendar : OverlayScreen.location;
      isTitleWidgetVisible = true;
    });
  }

  void handleExitPressed() {
    setState(() {
      overlayScreen = OverlayScreen.location;
      isTitleWidgetVisible = true;
    });
  }

  Future<void> handleCalendarDone(Store store, Order order, Draft draft) async {
    TimeSlot? timeSlot = TimeSlot.extractTimeSlot(draft.period);

    Application application = draft.getDraft();

    application.setEventType(draft.eventType);
    application.setEventSize(order.getEventSizeByParticipants(draft.participants));
    application.setCalendarPeriod(draft.period);
    application.setParticipants(draft.participants);

    application.setPackage(draft.package != Package.X ? draft.package : Package.none);
    if (timeSlot != null) {
      application.setTimeSlot(timeSlot);
    }

    order.initOrder(application, store.eventCategories);

    EventType eventType = draft.eventType;
    EventSize eventSize = order.getEventSizeByParticipants(draft.participants);
    Scenario eventCategory = order.getEventCategoryByEventTypeAndEventSize(eventType, eventSize);

    await order.updateEventCategory(eventCategory, true);

    if (timeSlot != null) {
      store.setTimeSlot(timeSlot);
    }
    store.updateEventType(draft.eventType);
    store.updateParticipants(draft.participants);
    store.updatePackage(draft.package != Package.X ? draft.package : Package.none);

    store.resetCalendarPeriod();
    draft.period.forEach((k, v) => store.updateCalendarPeriod(k, v));

    // Erst Screenshot, dann State-Änderung
    _captureMapScreenshot().then((_) {
      setState(() {
        overlayScreen = OverlayScreen.booking;
        isTitleWidgetVisible = true;
        isPushedDown = true;
      });
    });
  }

  void handleBookingDone() {
    setState(() {
      overlayScreen = OverlayScreen.summary;
      isTitleWidgetVisible = true;
    });
  }

  void handleSummaryDone() {
    setState(() {
      overlayScreen = OverlayScreen.finished;
      isTitleWidgetVisible = true;
    });
  }

  void setTitleWidgetVisibility(bool isTitleWidgetVisible) {
    setState(() {
      _showLocalModal = false;
      this.isTitleWidgetVisible = isTitleWidgetVisible;
      if (!isTitleWidgetVisible) {
        isPushedDown = false;
      }
    });
  }
}
