import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'event_summary_widget.dart';
import 'event_type.dart';
import 'market_type.dart';
import 'market_type_summary_widget.dart';
import 'process_status.dart';

class ApplicationPreviewWidget extends StatelessWidget {
  final bool isMobile;
  final String uuid;
  final String label;
  final String title;
  final String description;
  final EventType eventType;
  final MarketType marketType;
  final String titleOrgFormType;
  final bool nonprofit;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime bookingTime;
  final String bookingNumber;
  final double total;
  final double assembly;
  final double dismantling;
  final ProcessingStatus status;
  final Function(String) onSelected;

  const ApplicationPreviewWidget({super.key, required this.uuid, required this.label, required this.eventType, required this.marketType, required this.nonprofit, required this.titleOrgFormType, required this.startTime, required this.endTime, required this.total, required this.status, required this.bookingTime, required this.bookingNumber, required this.onSelected, required this.isMobile, required this.title, required this.description, required this.assembly, required this.dismantling});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: 10.0), child:
    Card(
      color: Colors.white,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      elevation: 4,
      //margin: const EdgeInsets.all(10),
      child:
      Padding(
        padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0, bottom: 20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            _buildContent(isMobile),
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
              getProcessingStatusText(status),
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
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
              spacing: 10.0,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black)
                        )
                    ),
                    onPressed: () {
                      onSelected(uuid);
                    },
                    child: Text(
                        "Buchungsanfrage ansehen".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        )
                    )
                )),
                Expanded(child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.white,
                        backgroundColor: enablePayment(status) ? const Color(0xFF67B18D) : const Color(0xFF999999),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black)
                        )
                    ),
                    onPressed: !enablePayment(status) ? null : () async {
                      openLink("https://buy.stripe.com/test_8wM9E98hLg8LdtSdQQ");
                    },
                    child: Text(
                        "Weiter zur Zahlung".toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        )
                    )
                )),
              ],),
            ),
          ]),
      ),
    ),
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

  bool enablePayment(ProcessingStatus status) {
    switch (status) {
      case ProcessingStatus.processed:
        return true;
      case ProcessingStatus.paymentError:
        return true;
      case ProcessingStatus.paymentPending:
        return true;
      default:
    }
    return false;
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

  Widget _buildContent(bool isMobile) {
    final dateFormatter = DateFormat('dd.MM.yyyy HH:mm');
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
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
                child: MarketTypeSummaryWidget(isMobile: isMobile, marketType: marketType,),
              ),
              SizedBox(height: 20.0),
              Text(
                'Gesamtpreis${nonprofit ? ' für $titleOrgFormType' : ""}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Berlin Type',
                ),
              ),
              Text(
                euroFormatter.format(total),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Berlin Type',
                ),
              )
            ],)
        :
    Row(
        spacing: 10.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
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
                child: MarketTypeSummaryWidget(isMobile: isMobile, marketType: marketType,),
              ),
              SizedBox(height: 20.0),
              Text(
                'Gesamtpreis${nonprofit ? ' für $titleOrgFormType' : ""}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Berlin Type',
                ),
              ),
              Text(
                euroFormatter.format(total),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Berlin Type',
                ),
              )
            ],),
          ),
          Expanded(child: EventSummaryWidget(range: DateTimeRange(start: startTime, end: endTime), description: description, title: title, assembly: assembly, dismantling: dismantling)),
        ]);
  }
}
