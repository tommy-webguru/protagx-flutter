import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'event_summary_widget.dart';
import 'market_type.dart';
import 'application.dart';
import 'booking_table_optional_widget.dart';
import 'booking_table_package_widget.dart';
import 'booking_table_position_widget.dart';
import 'booking_table_total_widget.dart';
import 'draft.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'history.dart';
import 'market_type_summary_widget.dart';
import 'package.dart';
import 'page_provider.dart';
import 'product.dart';
import 'process_status.dart';
import 'progress_step_processing.dart';
import 'scenario.dart';
import 'scroll_container.dart';
import 'store.dart';

class ApplicationPage extends StatefulWidget{
  final bool isMobile;

  const ApplicationPage({super.key, required this.isMobile});

  @override
  State<ApplicationPage> createState() => _ApplicationPageState();
}

class _ApplicationPageState extends State<ApplicationPage> {
  int actionType = 0;
  Map<int, String> actionTypes = {};

  @override
  void initState() {
    super.initState();

    actionTypes = {0: "Meine Buchungen", 1: "Neue Buchung", 2: "Buchung Duplizieren/Kopieren", 3: "Bezahlen der Buchung", 4: "Stornieren der Buchung"};
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;

    return ScrollContainer(
    bottomSpacer: 0.0,
    child: Padding(
    padding: EdgeInsets.only(top:20.0, bottom: 40.0,
    left: paddingHorizontal,
    right: paddingHorizontal,
    ),
    child: Consumer4<PageProvider, Store, History, Draft>(
        builder: (context, pageProvider, store, history, draft, child) {
          final application = history.getHistory();
          final String orgFormType = store.getOrgFormTypeById(application.orgFormType);
          final Package package = application.package;
          final ProcessingStatus processingStatus = application.processingStatus;

          return Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hier kannst du den Status deiner Buchung einsehen und bearbeiten. Falls du '
                        'deine Buchung stornieren möchtest, kontaktiere unseren Support-Service mit '
                        'der Angabe deiner Buchungsnummer.',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 20.0,),
                  Align(
                    alignment: Alignment.center,
                    child: ProgressStepProcessing(activeStep: processingStatus.index),
                  ),
                  SizedBox(height: 20.0,),
                  _buildContent(store, application, widget.isMobile),
                  SizedBox(height: 20.0),
                  Text(
                    'Status',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    getProcessingStatusText(processingStatus),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 20.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: ShapeDecoration(
                      color: Color(0xFFF2F2F2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Buchungsdetails",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          BookingTablePackageWidget(package: package, price: application.getPackageTotal()),
                          SizedBox(height: 10.0),
                          for (Product position in application.getMandatoryPositionsWithCounter())
                            BookingTablePositionWidget(
                              title: position.title,
                              price: position.price,
                              counter: position.counter,
                              assigned: position.packages.isNotEmpty,
                            ),
                          SizedBox(height: 10.0),
                          BookingTableOptionalWidget(counter: application.getOptionalPositionsWithCounter().length),
                          for (Product position in application.getOptionalPositionsWithCounter())
                            BookingTablePositionWidget(
                              title: position.title,
                              price: position.price,
                              counter: position.counter,
                              assigned: false,
                            ),
                          SizedBox(height: 10.0),
                          Container(width: double.infinity, height: 2, decoration: BoxDecoration(color: Color(0xFFD9D9D9))),
                          SizedBox(height: 10.0),

                          BookingTableTotalWidget(total: application.total, nonprofit: application.nonprofit, titleOrgFormType: orgFormType,),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20.0),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Hinweis',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: ': Die angefragte Fläche wird durch die Bezahlung lediglich reserviert. Der volle Betrag wird nur dann von Ihrem Konto abgebucht, wenn die Genehmigung erfolgreich ist. Die Bearbeitung der Anfrage kann bis zu 4 Wochen dauern. ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.0),
                  Align(alignment: Alignment.centerRight, child:
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(fit: FlexFit.loose, child: DropdownButton<int>(
                        padding: EdgeInsets.only(left: 5.0),
                        isExpanded: false,
                        focusColor: Colors.transparent,
                        value: actionType,
                        items: actionTypes.map((index, description) {
                          return MapEntry(
                              index,
                              DropdownMenuItem<int>(
                                value: index,
                                child: Text(description,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )
                                ),
                              ));
                        }).values.toList(),
                        onChanged: (int? value) {
                          setState(() {
                            if (value != null) {
                              actionType = value;
                            }
                          });
                        },
                      )),
                      SizedBox(width: 10.0,),
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              fixedSize: Size.fromHeight(50.0),
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                  side: BorderSide(color: Colors.black)
                              )
                          ),
                          onPressed: () async {
                            switch(actionType) {
                              case 0:
                                pageProvider.setPage("StatusPage");
                                break;
                              case 1:
                                pageProvider.setPage("Vorgang Bearbeiten");
                                break;
                              case 2:
                                final application = history.getHistory();
                                Scenario scenario = store.getEventCategoryByEventTypeAndEventSize(application.eventType, application.eventSize);
                                List<Product> products = await history.updatePositions(application);
                                application.setEventCategory(scenario);
                                application.setOrder(products);
                                application.setBookingFiles([]);
                                draft.setDraft(application);

                                pageProvider.setPage("Buchung Bearbeiten");
                                break;
                            // ToDo
                            }
                          },
                          child: Text(
                              "Weiter".toUpperCase(),
                              style: TextStyle(
                                fontSize: 20,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              )
                          )
                      ),
                    ],),
                  ),
                ]
          );
        }
    )
    )
    );
  }

  String getProcessingStatusText(ProcessingStatus status) {
    switch (status) {
      case ProcessingStatus.none:
        return "Unfertig";
      case ProcessingStatus.draft:
        return "Angefragt";
      case ProcessingStatus.submitted:
        return "Eingereicht";
      case ProcessingStatus.waiting:
        return "Rückmeldung";
      case ProcessingStatus.processed:
        return "Bearbeitet";
      case ProcessingStatus.paid:
        return "Bezahlt";
      case ProcessingStatus.confirmed:
        return "Bestätigt";
      case ProcessingStatus.paymentError:
        return "Zahlungsfehler";
      case ProcessingStatus.paymentPending:
        return "Kein Zahlungseingang";
      case ProcessingStatus.canceled:
        return "Storniert";
      case ProcessingStatus.onHold:
        return "Auf Wiedervorlage";
      case ProcessingStatus.postponed:
        return "Verschoben";
    }
  }

  Widget _buildContent(Store store, Application application, bool isMobile) {
    final dateFormatter = DateFormat('dd.MM.yyyy HH:mm');
    final EventType eventType = application.eventType;
    final EventSize eventSize = application.eventSize;
    final MarketType marketType = application.marketType;
    final DateTime startTime = application.timeSlot.startTime;
    final DateTime endTime = application.timeSlot.endTime;
    final DateTime bookingTime = application.bookingTime;
    final String bookingNumber = application.bookingNumber;
    final String title = application.title;
    final String description = application.eventDescription;
    final String label = store.getEventCategoryByEventTypeAndEventSize(eventType, eventSize).getDescription();
    final double assembly = application.assembly;
    final double dismantling = application.dismantling;

    return isMobile ?
    Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                Expanded(child: EventSummaryWidget(range: DateTimeRange(start: startTime, end: endTime), description: description, title: title, assembly: assembly, dismantling: dismantling)),
              ],),
              SizedBox(height: 10.0),
              Row(spacing: 10.0, children: [
                Text(
                  'Buchung vom:',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(child: Text(
                  dateFormatter.format(bookingTime),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),)
              ],),
              SizedBox(height: 10.0),
              Text(
                'Buchungsnummer',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                bookingNumber,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 10.0),
              Text(
                'Szenario Größe',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 10.0),
              Visibility(
                visible: eventType == EventType.market,
                replacement: SizedBox.shrink(),
                child: MarketTypeSummaryWidget(isMobile: widget.isMobile, marketType: marketType,),
              ),
            ],)
        :
    Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child:
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(spacing: 10.0, children: [
                Text(
                  'Buchung vom:',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(child: Text(
                  dateFormatter.format(bookingTime),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),)
              ],),
              SizedBox(height: 10.0),
              Text(
                'Buchungsnummer',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                bookingNumber,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 10.0),
              Text(
                'Szenario Größe',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 10.0),
              Visibility(
                visible: eventType == EventType.market,
                replacement: SizedBox.shrink(),
                child: MarketTypeSummaryWidget(isMobile: widget.isMobile, marketType: marketType,),
              ),
            ],),
          ),
          Expanded(child: EventSummaryWidget(range: DateTimeRange(start: startTime, end: endTime), description: description, title: title, assembly: assembly, dismantling: dismantling)),
        ]);
  }
}