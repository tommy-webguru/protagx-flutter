import 'package:flutter/material.dart';

import 'address.dart';
import 'address_input_widget.dart';
import 'organization_input_widget.dart';

class AddressSelectionWidget extends StatefulWidget{
  final bool isMobile;
  final AddressType assignment;
  final List<Address> addresses;
  final Function(AddressType, Address) onChanged;

  const AddressSelectionWidget({super.key, required this.assignment, required this.addresses, required this.onChanged, required this.isMobile});

  @override
  State<AddressSelectionWidget> createState() => _AddressSelectionWidgetState();
}

class _AddressSelectionWidgetState extends State<AddressSelectionWidget> {
  Map<AddressType, Address> addresses = {};
  Map<AddressType, bool> isExpanded = {};

  @override
  void initState() {
    super.initState();

    for(Address a in widget.addresses) {
      addresses[a.assignment] = Address.from(a);
    }

    for(Address a in widget.addresses) {
      isExpanded[a.assignment] = (a.assignment == widget.assignment);
    }
  }

  @override
  void didUpdateWidget(covariant AddressSelectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.assignment != oldWidget.assignment) {
      setState(() {
        for (Address a in widget.addresses) {
          isExpanded[a.assignment] = (a.assignment == widget.assignment);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortBy = [AddressType.contact, AddressType.private, AddressType.billing];
    final sortedList = sortAddressesByAssignment(addresses, sortBy);

    return widget.addresses.isNotEmpty ? Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (Address address in sortedList)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child:
            ListTileTheme(
              tileColor: Color(0xFFF2F2F2), // Set the header background color
              child:
              ExpansionTile(
                key: ValueKey("${address.assignment}${isExpanded[address.assignment]}"),
                initiallyExpanded: isExpanded[address.assignment] ?? false,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                title: Padding(
                  padding: EdgeInsets.only(top: 15.0, bottom: 15.0, left: 15.0, right: 5.0),
                  child:
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: getAddressLabel(address.assignment),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 22,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: address.assignment != AddressType.private && address.assignment != AddressType.contact ? getNotice(widget.isMobile) : "",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: widget.isMobile ? 16 : 22,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                children: <Widget>[
                  (address.assignment == AddressType.contact) ?
                      OrganizationInputWidget(
                        isMobile: widget.isMobile,
                        // key: ValueKey(addresses[address.assignment]),
                        address: address,
                        onChanged: (address) {
                          setState(() {
                            addresses[address.assignment] = Address.from(address);
                          });
                          widget.onChanged(address.assignment, address);
                        },
                      ) :
                  AddressInputWidget(
                    isMobile: widget.isMobile,
                    // key: ValueKey(addresses[address.assignment]),
                    address: address,
                    onChanged: (address) {
                      setState(() {
                        addresses[address.assignment] = Address.from(address);
                      });
                      widget.onChanged(address.assignment, address);
                    },
                    onOverride: (address) {
                      setState(() {
                        List<Address> list = addresses.values.toList();
                        int index = 0;
                        for(var i = 0; i < list.length; i++){
                          if (list.elementAt(i).assignment == address.assignment) {
                            index = i;
                            break;
                          }
                        }
                        if (index > 0) {
                          Address previous = list.elementAt(index - 1);

                          address = address.copyWith(
                            title: previous.title,
                            gender: previous.gender,
                            firstName: previous.firstName,
                            lastName: previous.lastName,
                            phone: previous.phone,
                            streetNumber: previous.streetNumber,
                            street: previous.street,
                            zipcode: previous.zipcode,
                            city: previous.city,
                            associationRegister: previous.associationRegister,
                            taxNumber: previous.taxNumber,
                          );

                          addresses[address.assignment] = address;
                        }
                      });
                      widget.onChanged(address.assignment, addresses[address.assignment]!);
                    },),
                ],

                //shape: Border(), // This removes the borders
              ),
            ),
          ),

      ],) : SizedBox.shrink();
  }

  String getAddressLabel(AddressType assignment) {
    switch (assignment) {
      case AddressType.private:
        return "Persönliche Adresse ";
      case AddressType.contact:
        return "Organisationsdetails ";
      case AddressType.billing:
        return "Rechnungsadresse ";
    }
  }

  String getNotice(bool isMobile) {
    return isMobile ? '\n(falls abweichend)' : '(falls abweichend)';
  }

  List<Address> sortAddressesByAssignment(
      Map<AddressType, Address> addresses,
      List<AddressType> sortBy,
      ) {
    final sortOrder = {
      for (var i = 0; i < sortBy.length; i++) sortBy[i]: i,
    };

    final sorted = addresses.values.toList()
      ..sort((a, b) {
        final aIndex = sortOrder[a.assignment] ?? sortOrder.length;
        final bIndex = sortOrder[b.assignment] ?? sortOrder.length;
        return aIndex.compareTo(bIndex);
      });

    return sorted;
  }
}