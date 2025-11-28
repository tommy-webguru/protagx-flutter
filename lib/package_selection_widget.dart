import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprintf/sprintf.dart';
import 'package:vhp/event_size.dart';

import 'booking_table_header_widget.dart';
import 'booking_table_total_widget.dart';
import 'category.dart';
import 'event_kit.dart';
import 'horizontal_scrollbar_wrapper.dart';
import 'order.dart';
import 'package.dart';
import 'package_selection_total_widget.dart';
import 'plus_minus_selection_and_price_widget.dart';
import 'product.dart';
import 'scenario.dart';

class PackageSelectionWidget extends StatefulWidget{
  final Scenario scenario;
  final List<Package> packages;
  final Package package;
  final Map<Package, bool> expanded;
  final List<Product> positions;
  final bool isMobile;
  final Function(int, int) onChanged;
  final Function(Package, bool) onExpanded;
  final Function(Package) onChecked;

  const PackageSelectionWidget({super.key, required this.scenario, required this.packages, required this.package, required this.positions, required this.onChanged, required this.onChecked, required this.expanded, required this.onExpanded, required this.isMobile});

  @override
  State<PackageSelectionWidget> createState() => _PackageSelectionWidgetState();
}

class _PackageSelectionWidgetState extends State<PackageSelectionWidget> {
  Map<Package, EventKit> eventKits = {};
  List<int> booking = List<int>.empty(growable: true);
  Map<Package, bool> isExpanded = {};
  Map<Package, bool> isChecked = {};
  Map<int, Product> positions = {};

  @override
  void initState() {
    super.initState();

    for(Package a in widget.packages) {
      isChecked[a] = (a == widget.package);
    }

    for(Product a in widget.positions) {
      positions[a.id] = Product.from(a);
    }

    for(Package a in widget.packages) {
      isExpanded[a] = (a == widget.package);

      if (widget.expanded.containsKey(a)) {
        if (widget.expanded[a]!) {
          isExpanded[a] = true;
        }
      }
    }

    booking = createBookingWithIndex(
      widget.packages,
      widget.package,
      widget.scenario.eventSize
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = widget.scenario.getDescription();
    List<String> sizes = getSizes(widget.packages);
    return widget.packages.isNotEmpty ? Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paketauswahl',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 10.0),
        Text(
          sprintf(sizes.length > 1 ? "Auf der Fläche '%s' können die Pakete (%s) ausgewählt werden." : "Auf der Fläche '%s' bieten wir Paket %s an:", [title, sizes.join(", ")]),
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
          ),
        ),

        for (Package package in widget.packages)
          isPackageDisabled(package) ? SizedBox.shrink() :
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child:
            ListTileTheme(
              tileColor: Color(0xFFF2F2F2), // Set the header background color
              child:
              ExpansionTile(
                onExpansionChanged: (value) {
                  widget.onExpanded(package, value);
                },
                initiallyExpanded: isExpanded[package] ?? false,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                title: Padding(
                  padding: EdgeInsets.only(top: 15.0, bottom: 15.0, left: 15.0, right: 5.0),
                  child:
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: isChecked[package],
                        onChanged: (value) {
                          setState(() {
                            if (value != null) {
                              widget.onChecked(value ? package : Package.none);
                            }
                          });
                        },
                        checkColor: Colors.black,
                        activeColor: Colors.white,
                        shape: CircleBorder(),
                      ),
                      SizedBox(width: 10.0,),
                      Text(
                        getPackageLabel(package),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],),
                ),
                children: <Widget>[
                  SizedBox(height: 10.0),
              HorizontalScrollbarWrapper(
                  children: [
                BookingTableHeaderWidget(isMobile: widget.isMobile, isBlurred: true),
                /// https://stackoverflow.com/questions/75633516/what-should-i-use-on-my-flutter-widget-valuekey-or-key
                /// Statefullwidget is only updating inside ExpansionTile with ValueKey
                for (Product position in getPositionsByPackage(positions.values, package))
                  PlusMinusSelectionAndPriceWidget(
                    key: ValueKey("$package${position.id}${position.counter}${position.price}${isChecked[package]}"),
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
                    isBlurred: true,
                    disabled: false,//isDisabled(isChecked[package]),
                    onChanged: (id, counter) {
                      setState(() {
                        positions.update(id, (position) => position.copyWith(counter: counter));
                        //if (isChecked.containsKey(package) && isChecked[package]!) {
                        widget.onChanged(id, counter);
                        //}
                      });
                    },),
              ]),
                  SizedBox(height: 10.0),
                  Container(width: double.infinity, height: 2, decoration: BoxDecoration(color: Color(0xFFD9D9D9))),
                  SizedBox(height: 10.0),
                  PackageSelectionTotalWidget(total: getPositionTotal(context, package)),
                ],

                //shape: Border(), // This removes the borders
              ),
            ),
          ),

      ],) : SizedBox.shrink();
  }

  bool isDisabled(bool? checked) {
    if (checked != null) {
      return !checked;
    }

    return true;
  }

  double getPositionTotal(BuildContext context, Package package) {
    Order order = context.read<Order>();
    double total = order.getPackageTotalByPackage(package);

    return total;
  }

  List<Product> getPositionsByPackage(Iterable<Product> positions, Package package) {
    return positions.where((i) => i.category == Category.Auswahl && i.packages.contains(package)).toList();
  }

  List<String> getSizes(List<Package> packages) {
    List<String> text = [];
    for (int index = 0; index < packages.length; index++) {
      Package package = packages[index];
      if (isPackageDisabled(package)) {
        continue;
      }
      switch (package) {
        case Package.S:
          text.add("1");
          break;
        case Package.M:
          text.add("2");
          break;
        case Package.L:
          text.add("3");
          break;
        default:
          break;
      }
    }

    return text;
  }

  String getPackageLabel(Package package) {
    switch (package) {
      case Package.S:
        return "Paket 1";
      case Package.M:
        return "Paket 2";
      case Package.L:
        return "Paket 3";
      default:
        break;
    }

    return "Paket X";
  }

  List<int> createBookingWithIndex(List<Package> packages, Package package, EventSize eventSize) {
    List<int> result = [2, 2, 2, 0];

    switch (eventSize) {
      case EventSize.small:
        result = [0, 2, 2, 0];
        break;
      case EventSize.medium:
        result = [0, 0, 2, 0];
        break;
      case EventSize.large:
        result = [0, 0, 0, 0];
        break;
      case EventSize.none:
        break;
    }

    if (!packages.contains(Package.S)) {
      result[0] = 2;
    }
    if (!packages.contains(Package.M)) {
      result[1] = 2;
    }
    if (!packages.contains(Package.L)) {
      result[2] = 2;
    }

    int index = -1;

    switch (package) {
      case Package.S:
        index = 0;
        break;
      case Package.M:
        index = 1;
        break;
      case Package.L:
        index = 2;
        break;
      case Package.X:
        index = 3;
        break;
      default:
        break;
    }

    if (index >= 0) {
      if (result[index] < 2) {
        result[index] = 1;
      }
    }

    return result;
  }

  bool isPackageDisabled(Package package) {
    int index = -1;

    switch (package) {
      case Package.S:
        index = 0;
        break;
      case Package.M:
        index = 1;
        break;
      case Package.L:
        index = 2;
        break;
      case Package.X:
        index = 3;
        break;
      default:
        break;
    }

    if (index < booking.length && index >= 0) {
      return (booking[index] == 2);
    }
    return true;
  }
}