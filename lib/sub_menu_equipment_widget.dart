import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html/src/style.dart' as style;
import 'package:provider/provider.dart';
import 'package:vhp/event_kit.dart';

import 'draft.dart';
import 'package.dart';

class SubMenuEquipmentWidget extends StatefulWidget {
  final Map<Package, EventKit> eventKits;
  final List<int> booking;
  final bool isMobile;

  const SubMenuEquipmentWidget({super.key, required this.isMobile, required this.booking, required this.eventKits});

  @override
  State<SubMenuEquipmentWidget> createState() => SubMenuEquipmentWidgetState();
}

class SubMenuEquipmentWidgetState extends State<SubMenuEquipmentWidget> {
  List<int> booking = List<int>.empty(growable: true);
  bool isMobile = false;

  @override
  void initState() {
    super.initState();

    booking = widget.booking;
    isMobile = widget.isMobile;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Draft>(
        builder: (context, draft, child)
    {
      return LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Vorteilspakete für deine Veranstaltung",
                style: TextStyle(color: Color(0xFF191919),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 10.0),
              Html(
                data: '''Du brauchst Tische, Stühle oder Technik für deine Veranstaltung? Dann nutze unsere <b>Pakete mit Preisvorteil</b>!
Je nach Veranstaltungsgröße bekommst du ein passendes Paket – <b>klein, mittel oder groß</b>. So sparst du Zeit und Geld.''',
                style: {
                  'body': Style(
                    padding: HtmlPaddings.zero,
                    margin: Margins.zero,
                  ),
                  '#': style.Style(
                      color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w400
                  ),
                  'b': style.Style(
                      color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w700
                  )
                },
              ),
              SizedBox(height: 10.0),
              Html(
                data:
                '''<b>Wichtig:</b> Bevor du ein Paket wählen kannst, musst du dich für eine "Größe" entscheiden (siehe Button). Du kannst <b>kein größeres Paket</b> buchen, als zur Größe deiner Veranstaltung passt. Ein kleineres Paket ist aber immer möglich.''',
                style: {
                  'body': Style(
                    padding: HtmlPaddings.zero,
                    margin: Margins.zero,
                  ),
                  '#': style.Style(
                      color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w400
                  ),
                  'b': style.Style(
                      color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w700
                  ),
                },
              ),
              SizedBox(height: 10.0),
              buildWidget(draft, isMobile),
              Center(child:
              Padding(padding: EdgeInsets.symmetric(vertical: 20.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: 120.0, maxWidth: 500.0),
                  child: ElevatedButton(
                    onPressed: () {
                      _handleClick(context, 3, draft);
                    },
                    style: _buttonStyle(booking, 3),
                    child: Text(
                        "Kein Paket. Optionen individuell zusammenstellen.",
                        style: TextStyle(color: _textColor(booking, 3),
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w400)),
                  ),),
              ),
              ),
            ],
          );
        },
      );
    });
  }

  Widget buildWidget(Draft draft, bool isMobile) {
    List<Widget> children = [
      Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 10.0),
              child: ElevatedButton(
              onPressed: isDisabled(0) ? null : () {
                _handleClick(context, 0, draft);
              },
              style: _buttonStyle(booking, 0),
              child: Text("Paket 1", style: TextStyle(
                  color: _textColor(booking, 0), fontSize: 20, fontFamily: 'Berlin Type', fontWeight: FontWeight.w400,
                decoration: isDisabled(0) ? TextDecoration.lineThrough : null,
                decorationColor: Color(0xFF13245B),
                decorationThickness: 2.0,
              )),
            ),
            ),
            Html(
              shrinkWrap: true,
              data: "Paket 1 – <b>Für kleine Veranstaltungen (bis 50 Personen)</b><br>${getHtml(Package.S)}",
              style: {
                'body': Style(
                  padding: HtmlPaddings.zero,
                  margin: Margins.zero,
                ),
                '#': style.Style(
                  color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w400
                ),
                'b': style.Style(
                  color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w700
                ),
                'ul': Style(
                  padding: HtmlPaddings.only(left: 10.0),
                  margin: Margins.zero,
                ),
                'li': Style(
                  color: Color(0xFF191919),
                  fontSize: FontSize(16),
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              },
            ),
          ],
        ),
      Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
      Padding(
        padding: EdgeInsets.only(bottom: 10.0),
      child: ElevatedButton(
              onPressed: isDisabled(1) ? null : () {
                _handleClick(context, 1, draft);
              },
              style: _buttonStyle(booking, 1),
              child: Text("Paket 2", style: TextStyle(
                  color: _textColor(booking, 1), fontSize: 20, fontFamily: 'Berlin Type', fontWeight: FontWeight.w400,
                decoration: isDisabled(1) ? TextDecoration.lineThrough : null,
                decorationColor: Color(0xFF13245B),
                decorationThickness: 2.0,
              )),
            ),
      ),
            Html(
              shrinkWrap: true,
              data: "Paket 2 – <b>Für mittlere Veranstaltungen (bis 200 Personen)</b><br>${getHtml(Package.M)}",
              style: {
                'body': Style(
                  padding: HtmlPaddings.zero,
                  margin: Margins.zero,
                ),
                '#': style.Style(
                color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w400
                ),
                'b': style.Style(
                  color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w700
                ),
                'ul': Style(
                  padding: HtmlPaddings.only(left: 10.0),
                  margin: Margins.zero,
                ),
                'li': Style(
                  color: Color(0xFF191919),
                  fontSize: FontSize(16),
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              },
            ),
          ],
        ),
      Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
    Padding(
      padding: EdgeInsets.only(bottom: 10.0),
    child: ElevatedButton(
              onPressed: isDisabled(2) ? null : () {
                _handleClick(context, 2, draft);
              },
              style: _buttonStyle(booking, 2),
              child: Text("Paket 3",
                  style: TextStyle(
                      color: _textColor(booking, 2), fontSize: 20, fontFamily: 'Berlin Type', fontWeight: FontWeight.w400,
                    decoration: isDisabled(2) ? TextDecoration.lineThrough : null,
                    decorationColor: Color(0xFF13245B),
                    decorationThickness: 2.0,
                  ),
              ),
            ),
    ),
            Html(
              shrinkWrap: true,
              data: "Paket 3 – <b>Für größere Veranstaltungen (ab 200 Personen)</b><br>${getHtml(Package.L)}",
              style: {
                'body': Style(
                  padding: HtmlPaddings.zero,
                  margin: Margins.zero,
                ),
                '#': style.Style(
                    color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w400
                  ),
                'b': style.Style(
                    color: Color(0xFF191919), fontSize: FontSize(16), fontFamily: 'Berlin Type', fontWeight: FontWeight.w700
                ),
                'ul': Style(
                  padding: HtmlPaddings.only(left: 10.0),
                  margin: Margins.zero,
                ),
                'li': Style(
                  color: Color(0xFF191919),
                  fontSize: FontSize(16),
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              },
            ),
          ],
        ),
    ];

    if (isMobile) {
      return Column(spacing: 10.0, children: children.map((col) => SizedBox(width: double.infinity, child: col)).toList());
    } else {
      return IntrinsicHeight(child: Row(spacing: 10.0, crossAxisAlignment: CrossAxisAlignment.stretch, children: children.map((col) => Expanded(flex: 1, child: col)).toList()));
    }
  }

  static ButtonStyle _buttonStyle(List<int> booking, int index) {
    int style = 2;

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFFFFFFF),
      foregroundColor: Color(0xFF666666),
      side: const BorderSide(color: Color(0xFF666666), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(double.infinity, 32.0),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleSelected = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFB5D4B7),
      foregroundColor: Color(0xFFB5D4B7),
      side: const BorderSide(color: Color(0xFF357A5D), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(double.infinity, 32.0),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleBooked = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFBDCDE7),
      disabledBackgroundColor: Color(0xFFBDCDE7),
      side: const BorderSide(color: Color(0xFF324FA3), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(double.infinity, 32.0),
      alignment: Alignment.center, // Ensure text is centered
    );

    if (index < booking.length && index >= 0) {
      style = booking[index];
    }

    switch(style) {
      case 0: return buttonStyle;
      case 1: return buttonStyleSelected;
      default: return buttonStyleBooked;
    }
  }

  static Color _textColor(List<int> booking, int index) {
    int style = 2;

    final color = Color(0xFF333333);
    final colorSelected = Color(0xFF0E4C38);
    final colorBooked = Color(0xFF13245B);

    if (index < booking.length && index >= 0) {
      style = booking[index];
    }

    switch(style) {
      case 0: return color;
      case 1: return colorSelected;
      default: return colorBooked;
    }
  }

  bool isDisabled(int index) {
    if (index < booking.length && index >= 0) {
      return (booking[index] == 2);
    }
    return true;
  }

  void resetBookings(List<int> booking) {
    for (int i = 0; i < booking.length; i++) {
      if (booking[i] == 1) {
        booking[i] = 0;
      }
    }
  }

  void _handleClick(BuildContext context, int index, Draft draft) {
    setState(() {
      if (index < booking.length && index >= 0) {
        if (booking[index] < 2) {
          if (booking[index] == 1) {
            booking[index] = 0;
          } else {
            resetBookings(booking);
            booking[index] = 1;
          }
        }
      }
    });

    int packageSize = 0;
    for (int i = 0; i < booking.length; i++) {
      if (booking[i] == 1) {
        packageSize = i + 1;
      }
    }

    Package package = Package.none;

    switch (packageSize) {
      case 1:
        package = Package.S;
        break;
      case 2:
        package = Package.M;
        break;
      case 3:
        package = Package.L;
        break;
      case 4:
        package = Package.X;
        break;
    }

    draft.updateEventPackage(package);
  }

  String getHtml(Package package) {
    if (widget.eventKits.containsKey(package)) {

      String htmlDescription = widget.eventKits[package]!.htmlDescription;
      if (htmlDescription.isNotEmpty) {
        return htmlDescription;
      }

      String description = widget.eventKits[package]!.description;
      if (description.isNotEmpty) {
        return description;
      }
    }

    return "Zurzeit sind keine weiteren Angaben verfügbar.";
  }
}
