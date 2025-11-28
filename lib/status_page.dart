import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'account.dart';
import 'application.dart';
import 'application_preview_widget.dart';
import 'draft.dart';
import 'event_type.dart';
import 'history.dart';
import 'page_provider.dart';
import 'scroll_container.dart';
import 'store.dart';

class StatusPage extends StatelessWidget {
  final bool isMobile;

  const StatusPage({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = isMobile ? 20.0 : 60.0;

    return ScrollContainer(
        bottomSpacer: 0.0,
        child: Padding(
        padding: EdgeInsets.only(top:20.0, bottom: 40.0,
        left: paddingHorizontal,
        right: paddingHorizontal,
      ),
      child: Consumer4<Account, Store, History, Draft>(
        builder: (context, account, store, history, draft, child) {
          return FutureBuilder(
            future: history.fetchHistory(account.getUser()),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(strokeWidth: 8.0),
                  ),
                );
              } else {
                if (snapshot.error != null) {
                  return Center(child: Text('${snapshot.error}'));
                } else {
                  return history.areBookingsAvailable(account.getUser())
                      ? _buildBookingList(context, store, history, draft, account.isAdmin(), isMobile)
                      : _buildEmptyBookingList(
                          context,
                          draft,
                          account.isAdmin(),
                          isMobile,
                        );
                }
              }
            },
          );
        },
      ),
        )
    );
  }

  Widget _buildBookingList(BuildContext context, Store store, History history, Draft draft, bool isAdmin, bool isMobile) {
    return isMobile ?
    Column(
      spacing: 10.0,
      mainAxisSize: MainAxisSize.min,
      children: [
            Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        minimumSize: Size(50, 50),
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(
                            color: Colors.black,
                          ),
                        ),
                      ),
                      onPressed: () {
                        context
                            .read<PageProvider>()
                            .setPage("Vorgang Bearbeiten");
                      },
                      child: Text(
                        "Neue Buchung".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible:
                    draft.getDraft().currentPage < 5,
                    replacement: SizedBox.shrink(),
                    child: Expanded(
                      child: Padding(padding: EdgeInsets.only(left: 10.0), child: ElevatedButton(                     style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          minimumSize: Size(50, 50),
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(
                              color: Colors.black,
                            ),
                          ),
                        ),
                        onPressed: () {
                          if (draft.getDraft().eventType ==
                              EventType.none) {
                            context
                                .read<PageProvider>()
                                .setPage(
                              "Vorgang Bearbeiten",
                            );
                          } else {
                            context
                                .read<PageProvider>()
                                .setPage(
                              "Buchung Bearbeiten",
                            );
                          }
                        },
                        child: Text(
                          "Buchung fortsetzen"
                              .toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )),
                    ),
                  ),
                ],
              ),

              Visibility(
                  visible: isAdmin,
                  child: Row(children: [
                Expanded(
                  child: Padding(padding: EdgeInsets.only(left: 10.0), child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        minimumSize: Size(50, 50),
                        foregroundColor: const Color(
                          0xFF324FA3,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(
                            color: Colors.black,
                          ),
                        ),
                      ),
                      onPressed: () {
                        openLink("https://workflow.fair-urban-space.de/admin/bookings");
                      },
                      child: Text(
                        "Zum Workflow".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )),
                  ),
              ],)
              ),
        SizedBox(height: 10.0),
        Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: history.items.map((item) {
            return ApplicationPreviewWidget(
              uuid: item.uuid,
              isMobile: isMobile,
              label: store
                  .getEventCategoryByEventTypeAndEventSize(item.eventType, item.eventSize)
                  .getDescription(),
              eventType: item.eventType,
              bookingTime: item.bookingTime,
              bookingNumber: item.bookingNumber,
              marketType: item.marketType,
              titleOrgFormType: store.getOrgFormTypeById(
                item.orgFormType,
              ),
              nonprofit: item.nonprofit,
              startTime: item.timeSlot.startTime,
              endTime: item.timeSlot.endTime,
              total: item.total,
              status: item.processingStatus,
              title: item.title,
              description: item.eventDescription,
              assembly: item.assembly,
              dismantling: item.dismantling,
              onSelected: (uuid) async {
                Application application = history
                    .getApplicationById(uuid);
                history.setHistory(application);
                context.read<PageProvider>().setPage(
                  "Buchung Anzeigen",
                );
              },
            );
          }).toList(),
        ),
      ],
    )
    :
    Column(
      children: [
        Row(
          spacing: 20.0,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Visibility(
              visible: !isAdmin,
              child: Container(
                child: Text(
                  'Meine Buchungen',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 27,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        minimumSize: Size(50, 50),
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(
                            color: Colors.black,
                          ),
                        ),
                      ),
                      onPressed: () {
                        context
                            .read<PageProvider>()
                            .setPage("Vorgang Bearbeiten");
                      },
                      child: Text(
                        "Neue Buchung".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible:
                    draft.getDraft().currentPage < 5,
                    replacement: SizedBox.shrink(),
                    child: Flexible(
                      fit: FlexFit.loose,
                      child: Padding(padding: EdgeInsets.only(left: 10.0), child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          minimumSize: Size(50, 50),
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(
                              color: Colors.black,
                            ),
                          ),
                        ),
                        onPressed: () {
                          if (draft.getDraft().eventType ==
                              EventType.none) {
                            context
                                .read<PageProvider>()
                                .setPage(
                              "Vorgang Bearbeiten",
                            );
                          } else {
                            context
                                .read<PageProvider>()
                                .setPage(
                              "Buchung Bearbeiten",
                            );
                          }
                        },
                        child: Text(
                          "Buchung fortsetzen"
                              .toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )),
                    ),
                  ),
                  Visibility(
                    visible: isAdmin,
                    child: Flexible(
                      fit: FlexFit.loose,
                      child: Padding(padding: EdgeInsets.only(left: 10.0), child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          minimumSize: Size(50, 50),
                          foregroundColor: const Color(
                            0xFF324FA3,
                          ),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(
                              color: Colors.black,
                            ),
                          ),
                        ),
                        onPressed: () {
                          openLink("https://workflow.fair-urban-space.de/admin/bookings");
                        },
                        child: Text(
                          "Zum Workflow".toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 20.0),
        Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: history.items.map((item) {
            return ApplicationPreviewWidget(
              uuid: item.uuid,
              isMobile: isMobile,
              label: store
                  .getEventCategoryByEventTypeAndEventSize(item.eventType, item.eventSize)
                  .getDescription(),
              eventType: item.eventType,
              bookingTime: item.bookingTime,
              bookingNumber: item.bookingNumber,
              marketType: item.marketType,
              titleOrgFormType: store.getOrgFormTypeById(
                item.orgFormType,
              ),
              nonprofit: item.nonprofit,
              startTime: item.timeSlot.startTime,
              endTime: item.timeSlot.endTime,
              total: item.total,
                title: item.title, description: item.eventDescription,
              status: item.processingStatus,
                assembly: item.assembly,
                dismantling: item.dismantling,
              onSelected: (id) async {
                Application application = history
                    .getApplicationById(id);
                history.setHistory(application);
                context.read<PageProvider>().setPage(
                  "Buchung Anzeigen",
                );
              }
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEmptyBookingList(
    BuildContext context,
    Draft draft,
    bool isAdmin,
    bool isMobile,
  ) {
    return isMobile
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.0),
              Text(
                'Meine Buchungen',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 27,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 20.0),
              Text(
                'Leider hast du bisher noch keine Buchungen gemacht. Du kannst deine angefangene Buchung fortsetzen oder eine neue Buchung anfangen.',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    height: 286,
                    child: Image.asset("assets/images/wimmelbild-72-zuschauerin.png"),
                  ),
                ),
              ),
              SizedBox(height: 20.0),
              Row(
                spacing: 10.0,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(color: Colors.black),
                        ),
                      ),
                      onPressed: () {
                        context.read<PageProvider>().setPage(
                          "Vorgang Bearbeiten",
                        );
                      },
                      child: Text(
                        "Neue Buchung".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(color: Colors.black),
                        ),
                      ),
                      onPressed: () {
                        if (draft.getDraft().eventType == EventType.none) {
                          context.read<PageProvider>().setPage(
                            "Vorgang Bearbeiten",
                          );
                        } else {
                          context.read<PageProvider>().setPage(
                            "Buchung Bearbeiten",
                          );
                        }
                      },
                      child: Text(
                        "Buchung fortsetzen".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.0),
              Visibility(
                visible: isAdmin,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor: const Color(0xFF324FA3),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: () {
                          openLink("https://workflow.fair-urban-space.de/admin/bookings");
                        },
                        child: Text(
                          "Zum Workflow".toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.0),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.0),
              Text(
                'Meine Buchungen',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 27,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 20.0),
              Text(
                'Leider hast du bisher noch keine Buchungen gemacht. Du kannst deine angefangene Buchung fortfsetzen oder eine neue Buchung anfangen.',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    height: 286,
                    child: Image.asset("assets/images/wimmelbild-72-zuschauerin.png"),
                  ),
                ),
              ),
              SizedBox(height: 20.0),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      fit: FlexFit.loose,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: () {
                          context.read<PageProvider>().setPage(
                            "Vorgang Bearbeiten",
                          );
                        },
                        child: Text(
                          "Neue Buchung".toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.0),
                    Flexible(
                      fit: FlexFit.loose,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: () {
                          if (draft.getDraft().eventType == EventType.none) {
                            context.read<PageProvider>().setPage(
                              "Vorgang Bearbeiten",
                            );
                          } else {
                            context.read<PageProvider>().setPage(
                              "Buchung Bearbeiten",
                            );
                          }
                        },
                        child: Text(
                          "Buchung fortsetzen".toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: isAdmin,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              fixedSize: Size.fromHeight(50.0),
                              foregroundColor: const Color(0xFF324FA3),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                                side: BorderSide(color: Colors.black),
                              ),
                            ),
                            onPressed: () {
                              openLink("https://workflow.fair-urban-space.de/admin/bookings");
                            },
                            child: Text(
                              "Zum Workflow".toUpperCase(),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 20,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.0),
            ],
          );
  }

  Future<void> openLink(String link) async {
    final Uri url = Uri.parse(link);

    if (kIsWeb) {
      // html.window.open(link, '_blank');
      await launchUrl(url, webOnlyWindowName: "_blank");
    } else {
      await launchUrl(url, webOnlyWindowName: "_blank");
    }
  }
}
