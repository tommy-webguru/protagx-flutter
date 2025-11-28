import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'custom_progress_bar.dart';
import 'draft.dart';
import 'event_type.dart';
import 'participants_and_size_selector.dart';
import 'scenario.dart';
import 'services/product_service.dart';
import 'store.dart';
import 'event_size.dart';
import 'package.dart';

class SubMenuPersonCounterRow extends StatelessWidget {
  final bool isMobile;

  const SubMenuPersonCounterRow({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Consumer2<Store, Draft>(
      builder: (context, store, draft, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wie viele Personen erwartest du durchschnittlich auf der Veranstaltungsfläche?',
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Bitte wähle mindestes eine Option.',
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Padding(padding: EdgeInsets.symmetric(vertical: 10.0), child:
                        CustomProgressBar(text: getLabelByPersonCounter(draft.participants), value: draft.participants),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.0,
                        children: [..._buildButtons(context, store, draft, isMobile)],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wie viele Personen erwartest du durchschnittlich auf der Veranstaltungsfläche?',
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Bitte wähle mindestes eine Option.',
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Padding(padding: EdgeInsets.symmetric(vertical: 10.0),
                        child: CustomProgressBar(text: getLabelByPersonCounter(draft.participants), value: draft.participants),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          spacing: 10.0,
                          mainAxisSize: MainAxisSize.min,
                          children: _buildButtons(context, store, draft, isMobile),
                        ),
                      ),
                    ],
                  );
          },
        );
      },
    );
  }

  // Builds buttons with spacing
  List<Widget> _buildButtons(BuildContext context, Store store, Draft draft, bool isMobile) {
    return isMobile
        ? [
          Row(children: [
            Expanded(child: ParticipantsAndSizeSelector(
            key: ValueKey(draft.eventSize),
            isMobile: isMobile,
            participants: draft.participants,
            buttonPerson: {'10-20': 20, '21-50': 50, '50-200': 200},
            onChanged: (value) {
              if (draft.package != getPackageByPersonCounter(value)) {
                draft.updateEventPackage(Package.none);
              }
              draft.updateEventSize(getEventSizeByPersonCounter(value));
              draft.updateParticipants(value);
              updateCachedProducts(store, draft);
            },
          )),],),
          Row(children:[
            Expanded(child: ParticipantsAndSizeSelector(
              key: ValueKey(draft.eventSize),
              isMobile: isMobile,
              participants: draft.participants,
              buttonPerson: {'200-500': 500, 'mehr als 500': 1000},
              onChanged: (value) {
                if (draft.package != getPackageByPersonCounter(value)) {
                  draft.updateEventPackage(Package.none);
                }
                draft.updateEventSize(getEventSizeByPersonCounter(value));
                draft.updateParticipants(value);
                updateCachedProducts(store, draft);
              },
            )),
          ]),
          ]
        : [
    Flexible(fit: FlexFit.loose, child: ParticipantsAndSizeSelector(
              key: ValueKey(draft.eventSize),
              isMobile: isMobile,
              participants: draft.participants,
              buttonPerson: {'10-20': 20, '21-50': 50, '50-200': 200},
              onChanged: (value) {
                if (draft.package != getPackageByPersonCounter(value)) {
                  draft.updateEventPackage(Package.none);
                }
                draft.updateEventSize(getEventSizeByPersonCounter(value));
                draft.updateParticipants(value);
                updateCachedProducts(store, draft);
              },
            )),
      Flexible(fit: FlexFit.loose, child: ParticipantsAndSizeSelector(
              key: ValueKey(draft.eventSize),
              isMobile: isMobile,
              participants: draft.participants,
              buttonPerson: {'200-500': 500, 'mehr als 500': 1000},
              onChanged: (value) {
                if (draft.package != getPackageByPersonCounter(value)) {
                  draft.updateEventPackage(Package.none);
                }
                draft.updateEventSize(getEventSizeByPersonCounter(value));
                draft.updateParticipants(value);
                updateCachedProducts(store, draft);
              },
            )),
          ];
  }

  String getLabelByPersonCounter(int personCounter) {
    switch (personCounter) {
      case 20:
        return "klein | 150 qm | 2,5 m x 60 m";
      case 50:
        return "klein | 150 qm | 2,5 m x 60 m";
      case 200:
        return "mittel | 300 qm | 5 m x 60 m";
      case 500:
        return "groß | 450 qm | 7,5 m x 60 m";
      case 1000:
        return "groß | 450 qm | 7,5 m x 60 m";
      default:
        return "Noch ohne Teilnehmer";
    }
  }

  Package getPackageByPersonCounter(int personCounter) {
    switch (personCounter) {
      case 20:
        return Package.S;
      case 50:
        return Package.S;
      case 200:
        return Package.M;
      case 500:
        return Package.L;
      case 1000:
        return Package.L;
      default:
        return Package.none;
    }
  }

  EventSize getEventSizeByPersonCounter(int personCounter) {
    switch (personCounter) {
      case 20:
        return EventSize.small;
      case 50:
        return EventSize.small;
      case 200:
        return EventSize.medium;
      case 500:
        return EventSize.large;
      case 1000:
        return EventSize.large;
      default:
        return EventSize.none;
    }
  }

  Future<void> updateCachedProducts(Store store, Draft draft) async {
    EventType eventType = draft.eventType;
    EventSize eventSize = draft.eventSize;
    Scenario scenario = store.getEventCategoryByEventTypeAndEventSize(
      eventType,
      eventSize,
    );

    print("############ update products by scenario id ${scenario.id}");
    if (scenario.id > 0) {
      await ProductService(scenario: scenario).fetchData();
    }
  }
}
