import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'account.dart';
import 'application.dart';
import 'draft.dart';
import 'history.dart';
import 'page_provider.dart';
import 'process_status.dart';
import 'store.dart';
import 'update_booking.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late Future<List<Application>> items;
  List<String> selected = [];
  Map<String, UpdateBooking> processing = {};
  ProcessingStatus filter = ProcessingStatus.none;
  int limit = 10;

  @override
  void initState() {
    super.initState();

    selected = List<String>.generate(limit, (int index) => "");

    Account account = context.read<Account>();
    History history = context.read<History>();

    items = history.fetchAllBookings(account.getUser(), filter, 0, limit);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10.0),
      child: Consumer4<Account, Store, History, Draft>(
        builder: (context, account, store, history, draft, child) {
          final dateFormatter = DateFormat('dd.MM.yyyy HH:mm');
          final euroFormatter = NumberFormat.simpleCurrency(
            name: 'EUR', // Currency symbol (optional)
            locale: 'de_DE', // German locale
          );
          return FutureBuilder(
            future: items,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: SizedBox( width: 60, height: 60, child: CircularProgressIndicator(strokeWidth: 8.0,)),
                );
              } else {
                if (snapshot.error != null) {
                  return Center(
                    child: Text('${snapshot.error}'),
                  );
                } else {
                  return Column(
                    children: [
                      SizedBox(height: 20.0,),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children:[
                            Expanded(child:Text(
                              'Alle Buchungen',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 27,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            ),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<ProcessingStatus>(
                                padding: EdgeInsets.only(left: 5.0),
                                focusColor: Colors.transparent,
                                isDense: true,
                                value: filter,
                                items: ProcessingStatus.values.map((ProcessingStatus map) {
                                  return DropdownMenuItem<ProcessingStatus>(
                                      value: map,
                                      child: Text(
                                        getProcessingStatusFilterText(map),
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 20,
                                          fontFamily: 'Berlin Type',
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ));
                                }).toList(),
                                onChanged: (newValue) async {
                                  if (newValue != null) {
                                    setState(() {
                                      filter = newValue;

                                      selected = List<String>.generate(limit, (int index) => "");
                                      processing = {};

                                      Account account = context.read<Account>();
                                      History history = context.read<History>();

                                      items = history.fetchAllBookings(account.getUser(), filter, 0, limit);
                                    });
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 5.0,),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                padding: EdgeInsets.only(left: 5.0),
                                focusColor: Colors.transparent,
                                isDense: true,
                                value: limit,
                                items: [10,20,30].map((int lines) {
                                  return DropdownMenuItem<int>(
                                      value: lines,
                                      child: Text(
                                        lines.toString(),
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 20,
                                          fontFamily: 'Berlin Type',
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ));
                                }).toList(),
                                onChanged: (newValue) async {
                                  if (newValue != null) {
                                    setState(() {
                                      limit = newValue;

                                      selected = List<String>.generate(limit, (int index) => "");
                                      processing = {};

                                      Account account = context.read<Account>();
                                      History history = context.read<History>();

                                      items = history.fetchAllBookings(account.getUser(), filter, 0, limit);
                                    });
                                  }
                                },
                              ),
                            ),
                          ]),
                      SizedBox(height: 20.0,),
                      SizedBox(
                        width: double.infinity,
                        child: DataTable(
                          // dataRowMaxHeight: double.infinity,
                          columns: buildDataColumn(["Veranstaltung", "Start", "Ende", "Beschreibung", "nonprofit", "Angefragt", "Total", "Status"]),
                          rows: List<DataRow>.generate(
                            limit,
                                (int index) => DataRow(
                              color: WidgetStateProperty.resolveWith<Color?>(
                                      (Set<WidgetState> states) {
                                    // All rows will have the same selected color.
                                    if (states.contains(WidgetState.selected)) {
                                      return Theme.of(context).colorScheme.primary.withValues(alpha: 0.08);
                                    }
                                    // Even rows will have a grey color.
                                    if (index.isEven) {
                                      return Colors.grey.withValues(alpha: 0.3);
                                    }
                                    return null; // Use default value for other states and odd rows.
                                  }),
                              cells: <DataCell>[
                                DataCell(snapshot.data!.length > index ?
                                TextButton(
                                    onPressed: () {
                                      Application application = snapshot.data!.elementAt(index);
                                      history.setHistory(application);
                                      context.read<PageProvider>().setPage("Buchung Anzeigen");
                                    },
                                    child:Text(store.getEventCategoryById(snapshot.data!.elementAt(index).eventCategory).getDescription())
                                ) : Text(""),
                                ),
                                DataCell(snapshot.data!.length > index ? Text(dateFormatter.format(snapshot.data!.elementAt(index).timeSlot.startTime)) : Text("")),
                                DataCell(snapshot.data!.length > index ? Text(dateFormatter.format(snapshot.data!.elementAt(index).timeSlot.endTime)) : Text("")),
                                DataCell(
                                  Tooltip(
                                    richMessage: WidgetSpan(
                                        alignment: PlaceholderAlignment.baseline,
                                        baseline: TextBaseline.alphabetic,
                                        child: Container(
                                          padding: EdgeInsets.all(10),
                                          constraints:
                                          const BoxConstraints(maxWidth: 500),
                                          child: Text(snapshot.data!.length > index ? snapshot.data!.elementAt(index).eventDescription : "",),
                                        )),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF2F2F2),
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(4)),
                                    ),
                                    preferBelow: false,
                                    verticalOffset: 10,
                                    child: Text(
                                      // maxLines: 2,
                                      softWrap: true,
                                      snapshot.data!.length > index ? snapshot.data!.elementAt(index).eventDescription : "",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontFamily: 'Berlin Type',
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(snapshot.data!.length > index ? Text(getOrgFormTitle(store, snapshot.data!.elementAt(index))) : Text("")),
                                DataCell(snapshot.data!.length > index ? Text(dateFormatter.format(snapshot.data!.elementAt(index).bookingTime)) : Text("")),
                                DataCell(snapshot.data!.length > index ? Text(euroFormatter.format(snapshot.data!.elementAt(index).total)) : Text("")),
                                DataCell(snapshot.data!.length > index ? buildDropdownList(index, snapshot.data!.elementAt(index), account.uuid) : Text(""))
                              ],
                              selected: selected[index].isNotEmpty,
                              onSelectChanged: (bool? value) {
                                String uuid = "";
                                if (snapshot.data!.length > index) {
                                  uuid = snapshot.data!.elementAt(index).uuid;
                                }
                                setState(() {
                                  if (value!) {
                                    selected[index] = uuid;
                                  } else {
                                    selected[index] = "";
                                    if (processing.containsKey(uuid)) {
                                      processing.remove(uuid);
                                    }
                                  }
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.0,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Visibility(
                              visible: processing.keys.isNotEmpty,
                              replacement: SizedBox.shrink(),
                              child: Text(
                                  "Bisher ${processing.keys.length} ${processing.keys.length > 1 ? "Änderungen" : "Änderung"}",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Berlin Type',
                                    fontWeight: FontWeight.w400,
                                  )
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(alignment: Alignment.centerRight, child:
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
                                  selected.asMap().forEach((index, uuid) async {
                                    if (processing.containsKey(uuid)) {
                                      UpdateBooking updateBooking = processing[uuid]!;
                                      if (updateBooking.editor.isNotEmpty) {
                                        await history.updateBookings(uuid, updateBooking);
                                        await history.sendEmail(uuid, updateBooking.processingStatus);
                                      }
                                      setState(() {
                                        selected[index] = "";
                                        processing.remove(uuid);
                                      });
                                    }
                                  });
                                },
                                child: Text(
                                    "Änderungen übernehmen".toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w700,
                                    )
                                )
                            ),
                            ),
                          ),
                        ],),
                    ],);
                }
              }
            },
          );

        },
      ),
    );
  }

  String getProcessingStatusFilterText(ProcessingStatus status) {
    switch (status) {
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
      default:
    }
    return "Ohne Filter";
  }

  String getProcessingStatusText(ProcessingStatus status) {
    switch (status) {
      case ProcessingStatus.none:
        return "Unbearbeitet";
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

  String getOrgFormTitle(Store store, Application application) {
    if (application.nonprofit) {
      return store.getOrgFormTypeById(application.orgFormType);
    }

    return "nein";
  }

  List<DataColumn> buildDataColumn(List<String> columns) {
    List<DataColumn> widgets = [];

    for (String column in columns) {
      widgets.add(
        DataColumn(
          label: Expanded(
            child: Text(
              column,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  Widget buildDropdownList(int index, Application application, String editor) {
    ProcessingStatus? processingStatus = application.processingStatus;
    if (processing.containsKey(application.uuid)) {
      processingStatus = processing[application.uuid]?.processingStatus;
    }
    return DropdownButtonHideUnderline(
      child: DropdownButton<ProcessingStatus>(
        padding: EdgeInsets.only(left: 5.0),
        focusColor: Colors.transparent,
        isDense: true,
        isExpanded: true,
        value: processingStatus,
        items: ProcessingStatus.values.map((ProcessingStatus map) {
          return DropdownMenuItem<ProcessingStatus>(
              value: map,
              child: Text(
                getProcessingStatusText(map),
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ));
        }).toList(),
        onChanged: (newValue) async {
          if (newValue != null) {
            setState(() {
              processing[application.uuid] = UpdateBooking(bookingNumber: application.bookingNumber, editor: editor, processingStatus: newValue);
              selected[index] = application.uuid;
              application.processingStatus = newValue;
            });
          }
        },
      ),
    );
  }
}