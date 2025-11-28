import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import 'account.dart';
import 'application.dart';
import 'draft.dart';
import 'event_date_widget.dart';
import 'event_type.dart';
import 'history.dart';
import 'http_client_service.dart';
import 'location.dart';
import 'market_type_summary_widget.dart';
import 'order.dart';
import 'page_provider.dart';
import 'page_view_cubit.dart';
import 'process_status.dart';
import 'requirements_review_widget.dart';
import 'store.dart';

class StepFivePage extends StatefulWidget {
  final bool isMobile;

  const StepFivePage({super.key, required this.isMobile});

  @override
  State<StepFivePage> createState() => _StepFivePageState();
}

class _StepFivePageState extends State<StepFivePage> {
  bool isDisabled = false;
  bool showCancellationPolicy = false;

  @override
  void initState() {
    super.initState();

    Account user = context.read<Account>();

    showCancellationPolicy = !user.actsOnBehalfOfOrganization;

    if (!user.isAdult() || !user.hasAddressCompleted()) {
      isDisabled = true;
    }

    Order order = context.read<Order>();
    if ((order.eventType == EventType.market && !order.hasMarketType()) ||
        !order.hasEventDescription() ||
        (!user.actsOnBehalfOfOrganization && !order.hasReadCancellationPolicy())) {
      isDisabled = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;


    Account account = context.read<Account>();
    return Consumer4<Store, Order, Draft, History>(
      builder: (context, store, order, draft, history, child) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 40.0),
          color: Colors.white,
          child: Padding(
                padding: EdgeInsets.only(left: paddingHorizontal, right: paddingHorizontal),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    widget.isMobile ? _buildHeaderMobile(store, order, draft) : _buildHeader(store, order, draft),

                    SizedBox(height: 40.0),
                    Text(
                      'Checkliste',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RequirementsReviewWidget(
                          label: "Alter des Anfragenden ist über 18 Jahre",
                          labelYes: "Vorhanden",
                          labelNo: "Bitte nachtragen",
                          accepted: account.isAdult(),
                          onClicked: () {
                            context.read<PageProvider>().setPage("Profil");
                          },
                        ),
                        SizedBox(height: 10.0),
                        RequirementsReviewWidget(
                          label: "Adresse wurde hinterlegt",
                          labelYes: "Vorhanden",
                          labelNo: "Bitte nachtragen",
                          accepted: account.hasAddressCompleted(),
                          onClicked: () {
                            context.read<PageProvider>().setPage("Profil");
                          },
                        ),
                        SizedBox(height: 10.0),
                        Visibility(
                          visible: order.eventType == EventType.market,
                          child: Column(
                            children: [
                              RequirementsReviewWidget(
                                label: "Marktart wurde gewählt",
                                labelYes: "Vorhanden",
                                labelNo: "Bitte nachtragen",
                                accepted: order.hasMarketType(),
                                onClicked: () {
                                  draft.setAnchor("#marketTypeKey");
                                  context.read<PageViewCubit>().jumpToPage(3);
                                },
                              ),
                              SizedBox(height: 10.0),
                            ],
                          ),
                        ),
                        Visibility(
                          visible: order.nonprofit,
                          child: Column(
                            children: [
                              RequirementsReviewWidget(
                                label: "Organisationsform wurde gewählt",
                                labelYes: "Vorhanden",
                                labelNo: "Bitte nachtragen",
                                accepted: order.hasOrgFormType(),
                                onClicked: () {
                                  draft.setAnchor("#marketTypeKey");
                                  context.read<PageViewCubit>().jumpToPage(3);
                                },
                              ),
                              SizedBox(height: 10.0),
                            ],
                          ),
                        ),
                        RequirementsReviewWidget(
                          label: "Veranstaltungsbeschreibung wurde eingegeben",
                          labelYes: "Vorhanden",
                          labelNo: "Bitte nachtragen",
                          accepted: order.hasEventDescription(),
                          onClicked: () {
                            draft.setAnchor("#eventDescriptionKey");
                            context.read<PageViewCubit>().jumpToPage(3);
                          },
                        ),
                        SizedBox(height: 10.0),
                        Visibility(
                          visible: showCancellationPolicy,
                          child: RequirementsReviewWidget(
                            label: "Widerrufsbelehrung wurde gelesen",
                            labelYes: "Ja",
                            labelNo: "Nein",
                            accepted: order.hasReadCancellationPolicy(),
                            onClicked: () {
                              openLink("https://stadtplatz.de/de-de/widerrufsbelehrung");
                              order.setReadCancellationPolicy(true);

                              Account user = context.read<Account>();
                              bool isAdult = user.isAdult();
                              bool hasAddressCompleted = user.hasAddressCompleted();
                              bool hasReadCancellationPolicy = true;
                              bool hasEventDescription = order.hasEventDescription();
                              bool hasOrgFormType = true;
                              bool hasMarketCompleted = true;

                              if (order.nonprofit && !order.hasOrgFormType()) {
                                hasOrgFormType = false;
                              }
                              if (order.eventType == EventType.market && !order.hasMarketType()) {
                                hasMarketCompleted = false;
                              }
                              if (!user.actsOnBehalfOfOrganization && !order.hasReadCancellationPolicy()) {
                                hasReadCancellationPolicy = false;
                              }

                              setState(() {
                                if (isAdult && hasAddressCompleted && hasEventDescription && hasMarketCompleted && hasOrgFormType) {
                                  isDisabled = !hasReadCancellationPolicy;
                                }
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 40.0),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor:
                              isDisabled ? Color(0xFF999999) : Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed:
                            isDisabled
                                ? null
                                : () async {
                                  PageViewCubit pageView =
                                      context.read<PageViewCubit>();
                                  Account user = context.read<Account>();

                                  Application application = Application(
                                    uuid: const Uuid().v1(),
                                  );
                                  application.setProcessingStatus(
                                    ProcessingStatus.draft,
                                  );
                                  application.setUserId(user.uuid);
                                  application.setEmail(user.email);
                                  application.setLocation(
                                    Location.from(order.location),
                                  );
                                  application.setEventType(order.eventType);
                                  application.setEventSize(order.getEventSizeByParticipants(order.participants));
                                  application.setEventCategory(
                                    store.getEventCategoryById(order.eventCategory),
                                  );
                                  application.setTimeSlot(order.timeSlot);
                                  application.setMarketType(order.marketType);
                                  application.setOrgFormType(order.orgFormType);
                                  application.setOrder(order.getPositionsWithCounter());
                                  application.setPackage(order.package);
                                  application.setBookingFiles(order.files.toList());
                                  application.setEventDescription(
                                    order.eventDescription,
                                  );
                                  application.setTitle(order.title);
                                  application.setService(order.service);
                                  application.setOther(order.other);
                                  application.setTotal(
                                    order.getPositionTotal(),
                                  );
                                  application.setBookingTime(DateTime.now());
                                  application.setCurrentPage(3);
                                  application.setNonprofit(order.nonprofit);

                                  application.setCalendarPeriod(order.period);
                                  application.setParticipants(order.participants);

                                  setState(() {
                                    isDisabled = true;
                                  });

                                  print("######### send booking: ${user.login} ${user.uuid}");
                                  if (user.login && user.uuid.isNotEmpty) {
                                    try {
                                      List<Application> response = await HttpClientService().storeBookings(application);
                                      if (response.isNotEmpty) {
                                        application.setBookingNumber(response.first.bookingNumber);
                                        application.setProcessingStatus(response.first.processingStatus);
                                      }
                                      if (application.files.isNotEmpty) {
                                        await HttpClientService()
                                            .uploadDocuments(
                                              application.uuid,
                                              application.files,
                                            );
                                      }
                                    } on Exception catch (e) {
                                      print("###### $e");
                                    }
                                  }

                                  history.addToHistory(application);
                                  history.setHistory(application);
                                  pageView.jumpToPage(5);
                                },
                        child: Text(
                          "Jetzt Buchung anfragen".toUpperCase(),
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 40.0),
                  ],
                ),
              ),
        );
      },
    );
  }

  Widget _buildHeader(Store store, Order order, Draft draft) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                fixedSize: Size(50.0, 50.0),
                foregroundColor: Colors.black,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                  side: BorderSide(color: Colors.black),
                ),
              ),
              onPressed: () {
                draft.getDraft().setCurrentPage(3);
                context.read<PageViewCubit>().jumpToPage(3);
              },
              child: Image.asset(
                'assets/images/arrow_left_20_20.png',
              ),
            ),),

      SizedBox(height: 20.0),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Szenario Größe',
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  order.getEventCategory().getDescription(),
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 10.0),
                Visibility(
                  visible: (order.eventType == EventType.market),
                  replacement: const SizedBox(height: 20.0),
                  child: MarketTypeSummaryWidget(
                    isMobile: widget.isMobile,
                    marketType: order.marketType,
                  ),
                ),
                SizedBox(height: 20.0),
                Text(
                  'Gesamtpreis${order.nonprofit ? ' für ${store.getOrgFormTypeById(order.orgFormType)}' : ""}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  euroFormatter.format(order.getPositionTotal()),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: EventDateWidget(
              range: DateTimeRange(
                start: order.timeSlot.startTime,
                end: order.timeSlot.endTime,
              ),
              assembly: order.getAssemblyTotal(),
              dismantling: order.getDismantlingTotal(),
            ),
          ),
        ],
      ),
      SizedBox(height: 20.0),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Hinweis: ',
              style: TextStyle(
                color: Color(0xFF13245B),
                fontSize: 18,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text:
              'Die angefragte Fläche wird durch die Bezahlung lediglich reserviert. '
                  'Der volle Betrag wird nur dann von Deinem Konto abgebucht, wenn die '
                  'Buchung erfolgreich ist. Die Bearbeitung der Anfrage kann bis zu 4 Wochen '
                  'dauern.',
              style: TextStyle(
                color: Color(0xFF13245B),
                fontSize: 18,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildHeaderMobile(Store store, Order order, Draft draft) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              fixedSize: Size(50.0, 50.0),
              foregroundColor: Colors.black,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
                side: BorderSide(color: Colors.black),
              ),
            ),
            onPressed: () {
              draft.getDraft().setCurrentPage(3);
              context.read<PageViewCubit>().jumpToPage(3);
            },
            child: Image.asset(
              'assets/images/arrow_left_20_20.png',
            ),
          ),
          ),
          SizedBox(height: 20.0),
            EventDateWidget(
              range: DateTimeRange(
                start: order.timeSlot.startTime,
                end: order.timeSlot.endTime,
              ),
              assembly: order.getAssemblyTotal(),
              dismantling: order.getDismantlingTotal(),
            ),
          SizedBox(height: 20.0),
                Row(
                  spacing: 10.0,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Szenario Größe:',
                      style: TextStyle(
                        color: Color(0xFF13245B),
                        fontSize: 20,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      order.getEventCategory().getDescription(),
                      style: TextStyle(
                        color: Color(0xFF13245B),
                        fontSize: 20,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    ]
                ),
                    SizedBox(height: 10.0),
                    Visibility(
                      visible: (order.eventType == EventType.market),
                      child: Padding(padding: EdgeInsets.only(bottom: 10.0), child: MarketTypeSummaryWidget(
                        isMobile: widget.isMobile,
                        marketType: order.marketType,
                      ),)
                    ),
                    Row(
                      spacing: 10.0,
                      children: [
                      Text(
                        'Gesamtpreis${order.nonprofit ? ' für ${store.getOrgFormTypeById(order.orgFormType)}' : ""}:',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF13245B),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        euroFormatter.format(order.getPositionTotal()),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Color(0xFF13245B),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],),

          SizedBox(height: 20.0),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Hinweis: ',
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 18,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text:
                  'Die angefragte Fläche wird durch die Bezahlung lediglich reserviert. '
                      'Der volle Betrag wird nur dann von Deinem Konto abgebucht, wenn die '
                      'Buchung erfolgreich ist. Die Bearbeitung der Anfrage kann bis zu 4 Wochen '
                      'dauern.',
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 18,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ]);
  }

  Future<void> openLink(String link) async {
    final Uri url = Uri.parse(link);

    if (kIsWeb) {
      //html.window.open(link, '_blank');
      await launchUrl(url, webOnlyWindowName: "_blank");
    } else {
      await launchUrl(url, webOnlyWindowName: "_blank");
    }
  }
}
