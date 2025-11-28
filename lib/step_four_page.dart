import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'event_kit.dart';
import 'explain_text_with_link.dart';
import 'external_support_notifier.dart';
import 'one_line_text_input_widget.dart';
import 'package.dart';
import 'process_status.dart';
import 'horizontal_scrollbar_wrapper.dart';
import 'market_type.dart';
import 'category.dart';
import 'event_size.dart';
import 'product.dart';
import 'account.dart';
import 'booking_file.dart';
import 'booking_table_header_widget.dart';
import 'booking_table_optional_widget.dart';
import 'booking_table_package_widget.dart';
import 'booking_table_position_widget.dart';
import 'booking_table_total_widget.dart';
import 'checkbox_with_label_and_price_widget.dart';
import 'dialog_register.dart';
import 'draft.dart';
import 'event_date_widget.dart';
import 'event_type.dart';
import 'market_checkbox_widget.dart';
import 'market_type_drop_down_widget.dart';
import 'multi_platform_file_widget.dart';
import 'multiline_text_input_widget.dart';
import 'order.dart';
import 'package_selection_widget.dart';
import 'page_provider.dart';
import 'page_view_cubit.dart';
import 'plus_minus_selection_and_price_widget.dart';
import 'scenario.dart';
import 'services/event_kit_service.dart';
import 'store.dart';

class StepFourPage extends StatefulWidget {
  final bool isMobile;

  const StepFourPage({super.key, required this.isMobile});

  @override
  State<StepFourPage> createState() => _StepFourPageState();
}

class _StepFourPageState extends State<StepFourPage> {
  bool isCheckedAcceptTerms = false;
  bool isCheckedAcceptRules = false;
  bool isMarketCheckboxChecked = false;
  bool isLoading = false;
  bool hasEventTitle = false;
  bool hasEventDescription = false;
  Map<String, GlobalKey> anchors = {};

  final GlobalKey _marketTypeKey = GlobalKey();
  final GlobalKey _eventTitleKey = GlobalKey();
  final GlobalKey _eventDescriptionKey = GlobalKey();
  final GlobalKey _checkboxTermsKey = GlobalKey();
  final GlobalKey _checkboxRulesKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    anchors = {
      "#marketTypeKey": _marketTypeKey,
      "#eventTitleKey": _eventTitleKey,
      "#eventDescriptionKey": _eventDescriptionKey,
      "#checkboxTermsKey": _checkboxTermsKey,
      "#checkboxRulesKey": _checkboxRulesKey,
    };

    isCheckedAcceptTerms = context.read<Store>().acceptTerms;
    isCheckedAcceptRules = context.read<Store>().acceptRules;
    isLoading = true;

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Order order = context.read<Order>();
      Future.delayed(const Duration(seconds: 1), () async {
        EventType eventType = order.eventType;
        EventSize eventSize = order.getEventSizeByParticipants(
          order.participants,
        );
        Scenario scenario = order.getEventCategoryByEventTypeAndEventSize(
          eventType,
          eventSize,
        );

        await order.updateEventCategory(scenario, true);

        if (mounted) {
          setState(() {
            isLoading = false;
            hasEventDescription = hasFilledOut(
              order.eventDescription.length,
              500,
              3000,
            );
            hasEventTitle = hasFilledOut(order.title.length, 1, 255);
          });

          Draft draft = context.read<Draft>();
          ExternalSupportNotifier notifier = context
              .read<ExternalSupportNotifier>();
          String anchor = draft.getAnchor();
          GlobalKey? key = anchors[anchor];
          if (key != null) {
            notifier.requestScrollToKey(key);
            draft.resetAnchor();
          }
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;

    return Consumer4<Store, Order, Draft, Account>(
      builder: (context, store, order, draft, account, child) {
        return Stack(
          children: [
            Container(
              color: Colors.white,
              padding: EdgeInsets.only(
                left: paddingHorizontal,
                right: paddingHorizontal,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 40.0),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Visibility(
                        visible: widget.isMobile,
                        replacement: _bookingFormHeader(store, order, draft),
                        child: _bookingFormHeaderMobile(store, order, draft),
                      ),
                      SizedBox(height: 20.0),
                      OneLineTextInputWidget(
                        key: _eventTitleKey,
                        title: 'Veranstaltungsname*',
                        placeholder: 'Bitte fülle dieses Pflichtfeld aus.',
                        content: order.title,
                        onChanged: (value) {
                          order.updateTitle(value);
                          draft.getDraft().title = value;

                          bool success = hasFilledOut(
                            order.title.length,
                            1,
                            255,
                          );

                          if (success != hasEventTitle) {
                            setState(() {
                              hasEventTitle = success;
                            });
                          }
                        },
                      ),
                      MultilineTextInputWidget(
                        key: _eventDescriptionKey,
                        title: 'Veranstaltungsbeschreibung*',
                        subtitle: '',
                        label:
                            'Bitte gebe eine aussagekräftige Beschreibung Deiner Veranstaltung ein. Die Beschreibung muss mindestens 500 und darf höchstens 3000 Zeichen umfassen. Je ausführlicher die Beschreibung, desto besser können wir das Vorhaben einordnen und bei der Auswahl berücksichtigen.',
                        placeholder: 'Bitte fülle dieses Pflichtfeld aus.',
                        content: order.eventDescription,
                        onChanged: (value) {
                          order.updateEventDescription(value);
                          draft.getDraft().eventDescription = value;

                          bool success = hasFilledOut(
                            order.eventDescription.length,
                            500,
                            3000,
                          );

                          if (success != hasEventDescription) {
                            setState(() {
                              hasEventDescription = success;
                            });
                          }
                        },
                      ),
                      if (order.processingStatus == ProcessingStatus.onHold)
                        InkWell(
                          onTap: () async {
                            onFilePicker(order, draft);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_forward,
                                color: Color(0xFF324FA3),
                              ),
                              SizedBox(width: 10.0),
                              Text(
                                "Datei anhängen",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontFamily: 'Berlin Type',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),

                      MultiPlatformFileWidget(
                        files: order.files,
                        onSelected: (file) async {
                          order.removeFromPlatformFiles(file);
                          draft.getDraft().setBookingFiles(
                            order.files.toList(),
                          );
                        },
                      ),
                      SizedBox(height: 20.0),
                      ExplainTextWithLink(),
                      SizedBox(height: 20.0),
                      Text(
                        'In der Buchung enthalten',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 27,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 20.0),

                      Visibility(
                        visible: order
                            .getPositionsWithoutPackageByCategory(
                              Category.Pflicht,
                            )
                            .isNotEmpty,
                        child: HorizontalScrollbarWrapper(
                          children: [
                            BookingTableHeaderWidget(isMobile: widget.isMobile),

                            for (Product position
                                in order.getPositionsWithoutPackageByCategory(
                                  Category.Pflicht,
                                ))
                              PlusMinusSelectionAndPriceWidget(
                                key: ValueKey(
                                  "${position.id}${position.counter}${position.category}${position.price}",
                                ),
                                id: position.id,
                                isMobile: widget.isMobile,
                                title: position.title,
                                description: position.description,
                                price: position.price,
                                min: position.min,
                                max: position.max,
                                counter: position.counter,
                                unit: position.unit,
                                assembly: position.assembly,
                                dismantling: position.dismantling,
                                disabled: false,
                                onChanged: (id, counter) {
                                  setState(() {
                                    order.updatePosition(id, counter);
                                    draft.getDraft().setOrder(
                                      order.positions.values.toList(),
                                    );
                                  });
                                },
                              ),

                            SizedBox(height: 20.0),
                          ],
                        ),
                      ),

                      Visibility(
                        visible: order.getPositionsWithPackage().isNotEmpty,
                        child: Column(
                          children: [
                            PackageSelectionWidget(
                              key: ObjectKey(order.getPositionsWithPackage()),
                              expanded: store.packageExpanded,
                              isMobile: widget.isMobile,
                              scenario: order.getEventCategory(),
                              packages: order.getPackages(),
                              package: order.package,
                              positions: order.getPositionsWithPackage(),
                              onChanged: (id, counter) {
                                setState(() {
                                  order.updatePosition(id, counter);
                                  draft.getDraft().setOrder(
                                    order.positions.values.toList(),
                                  );
                                });
                              },
                              onExpanded: (package, expanded) {
                                setState(() {
                                  store.updatePackageExpanded(
                                    package,
                                    expanded,
                                  );
                                });
                              },
                              onChecked: (package) {
                                setState(() {
                                  order.updatePackage(package);
                                  draft.updateEventPackage(package);
                                  draft.getDraft().setPackage(package);
                                });
                              },
                            ),
                            SizedBox(height: 20.0),
                          ],
                        ),
                      ),

                      Text(
                        'Weitere Auswahl',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 27,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10.0),
                      ListTileTheme(
                        tileColor: Color(
                          0xFFF2F2F2,
                        ), // Set the header background color
                        child: ExpansionTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          title: Padding(
                            padding: EdgeInsets.all(15),
                            child: Text(
                              'Zusätzliche Ausstattung und Service',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 22,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          children: <Widget>[
                            HorizontalScrollbarWrapper(
                              children: [
                                BookingTableHeaderWidget(isMobile: widget.isMobile),
                                for (Product position
                                    in order
                                        .getPositionsWithoutPackageByCategory(
                                          Category.Zusatz,
                                        ))
                                  PlusMinusSelectionAndPriceWidget(
                                    key: ValueKey(
                                      "${position.id}${position.counter}${position.category}${position.price}",
                                    ),
                                    id: position.id,
                                    isMobile: widget.isMobile,
                                    title: position.title,
                                    description: position.description,
                                    price: position.price,
                                    min: position.min,
                                    max: position.max,
                                    counter: position.counter,
                                    unit: position.unit,
                                    assembly: position.assembly,
                                    dismantling: position.dismantling,
                                    disabled: false,
                                    onChanged: (id, counter) {
                                      setState(() {
                                        order.updatePosition(id, counter);
                                        draft.getDraft().setOrder(
                                          order.positions.values.toList(),
                                        );
                                      });
                                    },
                                  ),
                              ],
                            ),

                            //                 LayoutBuilder(
                            // builder: (context, constraints) {
                            // final parentWidth = constraints.maxWidth;
                            //
                            //                 return Scrollbar(
                            //                   controller: _horizontalScrollController,
                            //                   thumbVisibility: true,
                            //                   notificationPredicate: (_) => true,
                            //                   child:
                            //                   SingleChildScrollView(
                            //                     controller: _horizontalScrollController,
                            //                   physics: ClampingScrollPhysics(),
                            //                   scrollDirection: Axis.horizontal,
                            //                       child: Container(
                            //                           padding: _horizontalScrollController.hasClients &&
                            //                               _horizontalScrollController.position.maxScrollExtent > 0 ? EdgeInsets.only(bottom: 32.0) : EdgeInsets.zero,
                            //                           color: Colors.limeAccent, child: Row(
                            //                         mainAxisSize: MainAxisSize.min,
                            //                         crossAxisAlignment: CrossAxisAlignment.start,
                            //                         children: [
                            //                           SizedBox(
                            //                             width: max(650, parentWidth),
                            //                             child: Column(
                            //                               crossAxisAlignment: CrossAxisAlignment.start,
                            //                               children: [
                            //                                 for (Product position in order.getPositionsWithoutPackageByCategory(Category.Zusatz))
                            //                                   PlusMinusSelectionAndPriceWidget(
                            //                                     key: ValueKey("${position.id}${position.category}${position.price}"),
                            //                                     id: position.id,
                            //                                     isMobile: widget.isMobile,
                            //                                     title: position.title,
                            //                                     description: position.description,
                            //                                     price: position.price,
                            //                                     min: position.min,
                            //                                     max: position.max,
                            //                                     counter: position.counter,
                            //                                     assembly: position.assembly,
                            //                                     dismantling: position.dismantling,
                            //                                     disabled: false,
                            //                                     onChanged: (id, counter) {
                            //                                       setState(() {
                            //                                         order.updatePosition(id, counter);
                            //                                         draft.getDraft().setOrder(order.positions.values.toList());
                            //                                       });
                            //                                     },
                            //                                   ),
                            //                               ],
                            //                             ),
                            //                           ),
                            //                         ]
                            //                       )
                            //                       ),
                            //                     ),
                            //                 );
                            // },
                            //                 ),
                            SizedBox(height: 10.0),
                            MultilineTextInputWidget(
                              title: 'Service',
                              subtitle:
                                  '(z.B. Veranstaltungsleitung, Personal, etc.)',
                              label:
                                  'Bitte beschreibe, was du genau an Service benötigst.',
                              placeholder: 'Hier eingeben',
                              content: order.service,
                              onChanged: (value) {
                                order.updateService(value);
                                draft.getDraft().service = value;
                              },
                            ),
                          ],

                          //shape: Border(), // This removes the borders
                        ),
                      ),
                      ListTileTheme(
                        tileColor: Color(
                          0xFFF2F2F2,
                        ), // Set the header background color
                        child: ExpansionTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          title: Padding(
                            padding: EdgeInsets.all(15),
                            child: Text(
                              'Strom',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 22,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10.0,
                              ),
                              alignment: Alignment.topLeft,
                              child: HorizontalScrollbarWrapper(
                                children: <Widget>[
                                  for (Product position
                                      in order
                                          .getPositionsWithoutPackageByCategory(
                                            Category.Service,
                                          ))
                                    CheckboxWithLabelAndPriceWidget(
                                      key: ValueKey(
                                        "${position.id}${position.category}${position.price}",
                                      ),
                                      id: position.id,
                                      label: position.title,
                                      price: position.price,
                                      counter: position.counter,
                                      onChanged: (id, counter) {
                                        setState(() {
                                          order.updatePosition(id, counter);
                                          draft.getDraft().setOrder(
                                            order.positions.values.toList(),
                                          );
                                        });
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.0),
                      MultilineTextInputWidget(
                        title: 'Sonstiges',
                        subtitle: '',
                        label: 'Besondere Wünsche oder Anmerkungen?',
                        placeholder: 'Hier eingeben',
                        content: order.other,
                        onChanged: (value) {
                          order.updateOther(value);
                          draft.getDraft().other = value;
                        },
                      ),

                      // SizedBox(height: 20.0),
                      // MultilineTextLinkWidget(
                      //   isMobile: widget.isMobile,
                      //   title: 'Weitere Informationen',
                      //   subtitle: '',
                      //   label: 'Hausordnung und Nutzungsbedingungen',
                      //   link: 'https://gemeinsamdigital.berlin.de/de/',
                      // ),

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
                                order.getEventCategory().getDescription(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 27,
                                  fontFamily: 'Berlin Type',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 10.0),
                              for (Product position
                                  in order.getMandatoryPositionsWithCounter())
                                BookingTablePositionWidget(
                                  title: position.title,
                                  price: position.price,
                                  counter: position.counter,
                                  assigned: position.packages.isNotEmpty,
                                ),
                              BookingTablePackageWidget(
                                package: order.package,
                                price: order.getPackageTotal(),
                              ),
                              SizedBox(height: 10.0),
                              BookingTableOptionalWidget(
                                counter: order
                                    .getOptionalPositionsWithCounter()
                                    .length,
                              ),
                              for (Product position
                                  in order.getOptionalPositionsWithCounter())
                                BookingTablePositionWidget(
                                  title: position.title,
                                  price: position.price,
                                  counter: position.counter,
                                  assigned: false,
                                ),
                              SizedBox(height: 10.0),
                              Container(
                                width: double.infinity,
                                height: 2,
                                decoration: BoxDecoration(
                                  color: Color(0xFFD9D9D9),
                                ),
                              ),
                              SizedBox(height: 10.0),

                              BookingTableTotalWidget(
                                total: order.getPositionTotal(),
                                nonprofit: order.nonprofit,
                                titleOrgFormType: store.getOrgFormTypeById(
                                  order.orgFormType,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 20.0),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            key: _checkboxTermsKey,
                            value: isCheckedAcceptTerms,
                            onChanged: (value) {
                              setState(() {
                                isCheckedAcceptTerms = value ?? false;
                                onAcceptTerms(
                                  context,
                                  isCheckedAcceptTerms,
                                );
                                // if (isCheckedAcceptTerms &&
                                //     isCheckedAcceptRules &&
                                //     !account.isLogin()) {
                                //   requestUserRegistration(context);
                                // }
                              });
                            },
                            checkColor: Colors.black,
                            activeColor: Colors.white,
                            shape: CircleBorder(),
                          ),
                          SizedBox(width: 10.0),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Hiermit akzeptiere ich die ',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Plattformnutzungs-AGB SMART SPACE',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        draft.setAnchor("#checkboxTermsKey");
                                        context.read<PageProvider>().setPage(
                                          "Terms",
                                        );
                                      },
                                  ),
                                  TextSpan(
                                    text:
                                        ' Hardenbergplatz.',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            key: _checkboxRulesKey,
                            value: isCheckedAcceptRules,
                            onChanged: (value) {
                              setState(() {
                                isCheckedAcceptRules = value ?? false;
                                onAcceptRules(
                                  context,
                                  isCheckedAcceptRules,
                                );
                                // if (isCheckedAcceptRules &&
                                //     isCheckedAcceptTerms &&
                                //     !account.isLogin()) {
                                //   requestUserRegistration(context);
                                // }
                              });
                            },
                            checkColor: Colors.black,
                            activeColor: Colors.white,
                            shape: CircleBorder(),
                          ),
                          SizedBox(width: 10.0),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Hiermit akzeptiere ich die ',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Platznutzungs-AGB SMART SPACE',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        draft.setAnchor("#checkboxRulesKey");
                                        context.read<PageProvider>().setPage(
                                          "Rules",
                                        );
                                      },
                                  ),
                                  TextSpan(
                                    text:
                                        ' Hardenbergplatz.',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: false,
                            onChanged: null,
                            checkColor: Colors.white,
                            activeColor: Colors.white,
                            side: BorderSide.none,
                          ),
                          SizedBox(width: 10.0),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Die Datenschutzerklärug nach DSGVO findest du ',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'hier',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        openLink("https://stadtplatz.de/de-de/datenschutz");
                                      },
                                  ),
                                  TextSpan(
                                    text:
                                    '.',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.0),
                      Align(
                        alignment: Alignment.centerRight,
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
                          onPressed:
                              !isCheckedAcceptTerms || !isCheckedAcceptRules
                              ? null
                              : () {
                                  if (isCheckedAcceptTerms &&
                                      isCheckedAcceptRules &&
                                      !account.isLogin()) {
                                    requestUserRegistration(context);
                                  } else if (order.eventType ==
                                          EventType.market &&
                                      order.marketType == MarketType.none &&
                                      !isMarketCheckboxChecked) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Center(
                                          child: Text(
                                            'Bitte wähle vorher einen Markttyp aus.',
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 24,
                                              fontFamily: 'Berlin Type',
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                    context
                                        .read<ExternalSupportNotifier>()
                                        .requestScrollToKey(_marketTypeKey);
                                  } else if (!hasEventTitle) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Center(
                                          child: Text(
                                            'Bitte gebe deiner Veranstaltung einen passenden Namen.',
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 24,
                                              fontFamily: 'Berlin Type',
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                    context
                                        .read<ExternalSupportNotifier>()
                                        .requestScrollToKey(_eventTitleKey);
                                  } else {
                                    draft.getDraft().setCurrentPage(4);
                                    // reset same state
                                    context.read<PageViewCubit>().jumpToPage(0);
                                    // jump
                                    context.read<PageViewCubit>().jumpToPage(4);
                                  }
                                },
                          child: Text(
        ((isCheckedAcceptTerms &&
            isCheckedAcceptRules &&
            !account.isLogin()) ? "Weiter zur Anmeldung" : "Weiter zur Buchunganfrage").toUpperCase(),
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
                      SizedBox(height: 80.0),
                    ],
                  ),
                ],
              ),
            ),
            if (isLoading || !order.hasPositions()) ...[
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(color: Colors.black.withAlpha(20)),
                ),
              ),
              Positioned(
                top: 200,
                left: 0,
                right: 0,
                child: Center(
                  child: isLoading && order.hasPositions()
                      ? SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            strokeWidth: 6.0,
                            color: Colors.white,
                          ),
                        )
                      : Image.asset(
                          'assets/images/wild_boars.png',
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String getDescription(EventType eventType) {
    switch (eventType) {
      case EventType.culture:
        return "Entdecke unsere vielfältigen Gestaltungsoptionen für Deine nächste Kulturveranstaltung. Unser Angebot umfasst attraktive Flächen, die Deinen Bedürfnissen und deinem Angebot gerecht werden. Buche jetzt Deinen Platz auf dem Hardenbergplatz und begeistere Dein Publikum.";
      case EventType.info:
        return "Entdecke unsere vielfältigen Gestaltungsmöglichkeiten für Deine nächste Informationsveranstaltung. Unser Angebot umfasst attraktive Standflächen, die Deinen Bedürfnissen und deinem Angebot gerecht werden. Buche jetzt Deinen Platz und profitiere von der lebendigen Umgebung auf dem Hardenbergplatz. Präsentiere Deine Themen/Produkte und begeistere Deine Gäste sowie das mannigfaltige Laufpublikum.";
      case EventType.market:
        return "Entdecke unsere vielfältigen Standoptionen für Deinen nächsten Markt. Unser Angebot umfasst attraktive Standflächen, die Deinen Bedürfnissen und deinem Angebot gerecht werden. Buche jetzt Deinen Platz und profitiere von einer lebendigen Marktumgebung am Hardenbergplatz, um Deine Produkte zu präsentieren und Kunden zu begeistern.";
      default:
        return "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.";
    }
  }

  Future<void> onAcceptTerms(BuildContext context, bool isChecked) async {
    context.read<Store>().updateAcceptTerms(isChecked);
  }

  Future<void> onAcceptRules(BuildContext context, bool isChecked) async {
    context.read<Store>().updateAcceptRules(isChecked);
  }

  Future<void> requestUserRegistration(BuildContext context) async {
    if (context.mounted) {
      Store store = context.read<Store>();
      PageProvider provider = context.read<PageProvider>();
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return ChangeNotifierProvider<PageProvider>.value(
            value: provider, //
            child: DialogRegister(nonprofit: store.nonprofit),
          );
        },
      );
    }
  }

  void onFilePicker(Order order, Draft draft) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      withReadStream: true,
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf', 'doc', 'png'],
    );

    if (result != null) {
      List<PlatformFile> fileList = result.files.toList();
      List<BookingFile> files = List<BookingFile>.empty(growable: true);
      for (var element in fileList) {
        BookingFile file = BookingFile(name: element.name, size: element.size);
        file.setStream(element.readStream);
        files.add(file);
      }
      order.updateBookingFiles(files);
      draft.getDraft().setBookingFiles(order.files.toList());
    } else {
      // User canceled the picker
    }
  }

  Widget _bookingFormHeader(Store store, Order order, Draft draft) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                key: _marketTypeKey,
                order.getEventCategory().getDescription(),
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 32,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),

              // Text(
              //   '*) Bitte ergänze die Angaben. Diese Informationen sind Pflichteintragungen für die Bearbeitung der Anfrage.',
              //   style: TextStyle(
              //     color: Colors.black,
              //     fontSize: 16,
              //     fontFamily: 'Berlin Type',
              //     fontWeight: FontWeight.w400,
              //   ),
              // ),
              // SizedBox(height: 20.0),

              // Visibility(
              //   visible: order.nonprofit,
              //   child: OrgFormDropDownWidget(
              //     nonprofit: order.nonprofit,
              //     orgFormType: order.orgFormType,
              //     orgFormTypes: store.orgFormTypes,
              //     onChanged: (newValue) async {
              //       if (newValue > 0) {
              //         order.updateOrgFormType(newValue);
              //         draft.getDraft().setOrgFormType(newValue);
              //       } else {
              //         order.updateOrgFormType(0);
              //         draft.getDraft().setOrgFormType(0);
              //         store.updateNonprofit(false);
              //         order.updateNonprofit(false);
              //         draft.getDraft().setNonprofit(false);
              //       }
              //       order.updateEventCategory(
              //         order.getEventCategory().id,
              //         true,
              //       );
              //       draft.getDraft().setOrder(
              //         order.positions.values.toList(),
              //       );
              //       draft.getDraft().setTotal(
              //         order.getPositionTotal(),
              //       );
              //       setState(() {});
              //     },
              //   ),
              //   replacement: NonProfitCheckboxWidget(
              //     nonprofit: order.nonprofit,
              //     onChanged: (value) {
              //       store.updateNonprofit(value);
              //       order.updateNonprofit(value);
              //       draft.getDraft().setNonprofit(value);
              //     },
              //   ),
              // ),
              Visibility(
                visible: order.eventType == EventType.market,
                replacement: SizedBox.shrink(),
                child: Visibility(
                  visible:
                      order.marketType != MarketType.none ||
                      isMarketCheckboxChecked,
                  replacement: MarketCheckboxWidget(
                    isChecked: isMarketCheckboxChecked,
                    onChanged: (value) {
                      if (!value) {
                        order.updateMarketType(MarketType.none);
                        draft.getDraft().setMarketType(MarketType.none);
                      }
                      setState(() {
                        isMarketCheckboxChecked = value;
                      });
                    },
                  ),
                  child: MarketTypeDropDownWidget(
                    checked: isMarketCheckboxChecked,
                    marketType: order.marketType,
                    onChanged: (newValue) {
                      order.updateMarketType(newValue);
                      draft.getDraft().setMarketType(newValue);
                      setState(() {
                        if (newValue == 0) {
                          isMarketCheckboxChecked = false;
                        }
                      });
                    },
                  ),
                ),
              ),
              SizedBox(height: 20.0),
              Text(
                'Beschreibung',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 27,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),

              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: getDescription(order.eventType),
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.0),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Hinweis: ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text:
                          'Der Auf- und Abbau erfolgt durch das Servicepersonal der URBAN SPACE GmbH.',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 20.0),
        Expanded(
          flex: 3,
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
    );
  }

  Widget _bookingFormHeaderMobile(Store store, Order order, Draft draft) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EventDateWidget(
          range: DateTimeRange(
            start: order.timeSlot.startTime,
            end: order.timeSlot.endTime,
          ),
          assembly: order.getAssemblyTotal(),
          dismantling: order.getDismantlingTotal(),
        ),
        SizedBox(height: 20.0),

        // Text(
        //   '*) Bitte ergänze die Angaben. Diese Informationen sind Pflichteintragungen für die Bearbeitung der Anfrage.',
        //   style: TextStyle(
        //     color: Colors.black,
        //     fontSize: 16,
        //     fontFamily: 'Berlin Type',
        //     fontWeight: FontWeight.w400,
        //   ),
        // ),
        // SizedBox(height: 20.0),

        // Visibility(
        //   visible: order.nonprofit,
        //   child: OrgFormDropDownWidget(
        //     nonprofit: order.nonprofit,
        //     orgFormType: order.orgFormType,
        //     orgFormTypes: store.orgFormTypes,
        //     onChanged: (newValue) async {
        //       if (newValue > 0) {
        //         order.updateOrgFormType(newValue);
        //         draft.getDraft().setOrgFormType(newValue);
        //       } else {
        //         order.updateOrgFormType(0);
        //         draft.getDraft().setOrgFormType(0);
        //         store.updateNonprofit(false);
        //         order.updateNonprofit(false);
        //         draft.getDraft().setNonprofit(false);
        //       }
        //       order.updateEventCategory(
        //         order.getEventCategory().id,
        //         true,
        //       );
        //       draft.getDraft().setOrder(
        //         order.positions.values.toList(),
        //       );
        //       draft.getDraft().setTotal(
        //         order.getPositionTotal(),
        //       );
        //       setState(() {});
        //     },
        //   ),
        //   replacement: NonProfitCheckboxWidget(
        //     nonprofit: order.nonprofit,
        //     onChanged: (value) {
        //       store.updateNonprofit(value);
        //       order.updateNonprofit(value);
        //       draft.getDraft().setNonprofit(value);
        //     },
        //   ),
        // ),
        Visibility(
          visible: order.eventType == EventType.market,
          replacement: SizedBox.shrink(),
          child: Visibility(
            visible:
                order.marketType != MarketType.none || isMarketCheckboxChecked,
            replacement: MarketCheckboxWidget(
              isChecked: isMarketCheckboxChecked,
              onChanged: (value) {
                if (!value) {
                  order.updateMarketType(MarketType.none);
                  draft.getDraft().setMarketType(MarketType.none);
                }
                setState(() {
                  isMarketCheckboxChecked = value;
                });
              },
            ),
            child: MarketTypeDropDownWidget(
              checked: isMarketCheckboxChecked,
              marketType: order.marketType,
              onChanged: (newValue) {
                order.updateMarketType(newValue);
                draft.getDraft().setMarketType(newValue);
                setState(() {
                  if (newValue == 0) {
                    isMarketCheckboxChecked = false;
                  }
                });
              },
            ),
          ),
        ),
        SizedBox(height: 20.0),
        Text(
          'Beschreibung',
          style: TextStyle(
            color: Colors.black,
            fontSize: 27,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w700,
          ),
        ),

        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: getDescription(order.eventType),
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.0),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Hinweis: ',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text:
                    'Der Auf- und Abbau erfolgt durch das Servicepersonal der URBAN SPACE GmbH.',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static bool hasFilledOut(int length, int min, int max) {
    return length >= min && length <= max;
  }

  Future<Map<Package, EventKit>> getAvailableEventKits(Scenario scenario) async {
    List<EventKit> tmp = [];
    if (scenario.id > 0) {
      tmp = await EventKitService(scenario: scenario).fetchData();
    }

    Map<Package, EventKit> eventKits = {};
    for (EventKit eventKit in tmp) {
      if (eventKit.packages.isNotEmpty) {
        Package firstPackage = eventKit.packages.first;
        eventKits[firstPackage] = eventKit;
      }
    }

    return eventKits;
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
