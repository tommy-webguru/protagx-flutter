import 'package:flutter/material.dart';

import 'address.dart';
import 'gender_option_widget.dart';
import 'optional_text_input_widget.dart';
import 'simple_text_input_widget.dart';

class AddressInputWidget extends StatelessWidget {
  final bool isMobile;
  final Address address;
  final Function(Address) onChanged;
  final Function(Address) onOverride;

  const AddressInputWidget({super.key, required this.address, required this.onChanged, required this.onOverride, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[

        _buildContent(isMobile),

        Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: OptionalTextInputWidget(
                label: 'Titel / Firma',
                placeholder: 'Hier eingeben',
                content: address.title,
                onChanged: (value) {
                  onChanged(address.copyWith(title: value));
                },
              ),
              ),
            ]),

        Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Vorname',
                placeholder: 'Hier eingeben',
                content: address.firstName,
                onChanged: (value) {
                  onChanged(address.copyWith(firstName: value));
                },
              ),
              ),
              SizedBox(width:20),
              Expanded(child: SimpleTextInputWidget(
                label: 'Name',
                placeholder: 'Hier eingeben',
                content: address.lastName,
                onChanged: (value) {
                  onChanged(address.copyWith(lastName: value));
                },
              ),
              ),
            ]),
        Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Telefonnummer',
                placeholder: 'Hier eingeben',
                content: address.phone,
                onChanged: (value) {
                  onChanged(address.copyWith(phone: value));
                },
              ),
              ),
              SizedBox(width:20),
              Expanded(child: SimpleTextInputWidget(
                label: 'Straße',
                placeholder: 'Hier eingeben',
                content: address.street,
                onChanged: (value) {
                  onChanged(address.copyWith(street: value));
                },
              ),
              ),
            ]),
        Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Hausnummer',
                placeholder: 'Hier eingeben',
                content: address.streetNumber,
                onChanged: (value) {
                  onChanged(address.copyWith(streetNumber: value));
                },
              ),
              ),
              SizedBox(width:20),
              Expanded(child: SimpleTextInputWidget(
                label: 'Postleitzahl',
                placeholder: 'Hier eingeben',
                content: address.zipcode,
                onChanged: (value) {
                  onChanged(address.copyWith(zipcode: value));
                },
              ),
              ),
            ]),

        Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Stadt',
                placeholder: 'Hier eingeben',
                content: address.city,
                onChanged: (value) {
                  onChanged(address.copyWith(city: value));
                },
              ),
              ),
              SizedBox(width:20),
              Expanded(child: SizedBox.shrink(),
              ),
            ]),

        Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: OptionalTextInputWidget(
                label: 'Steuernummer',
                placeholder: 'Hier eingeben',
                content: address.taxNumber,
                onChanged: (value) {
                  onChanged(address.copyWith(taxNumber: value));
                },
              ),
              ),
              SizedBox(width:20),
              Expanded(child: OptionalTextInputWidget(
                label: 'Vereinsnummer',
                placeholder: 'Hier eingeben',
                content: address.associationRegister,
                onChanged: (value) {
                  onChanged(address.copyWith(associationRegister: value));
                },
              ),
              ),
            ]),

      ],);
  }

  Widget _buildContent(bool isMobile) {
    return isMobile ?
    Column(
      spacing: 20.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Visibility(
              visible: address.assignment != AddressType.private && address.assignment != AddressType.contact,
              replacement: SizedBox.shrink(),
              child: Container(
                  width: double.infinity, padding: EdgeInsets.only(top: 20.0),
                  child: ElevatedButton(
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
                onOverride(address);
              },
              child: Text(
                  "Übernahme aus vorheriger Addresse".toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  )
              )
          ))),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [Expanded(child: GenderOptionWidget(
            label: 'Anrede',
            placeholder: 'Hier eingeben',
            gender: address.gender,
            onChanged: (value) {
              onChanged(address.copyWith(gender: value));
            },
          ),
          ),],),
        ]) :
    Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Expanded(child: GenderOptionWidget(
            label: 'Anrede',
            placeholder: 'Hier eingeben',
            gender: address.gender,
            onChanged: (value) {
              onChanged(address.copyWith(gender: value));
            },
          ),
          ),
          SizedBox(width:20),
          Visibility(
            visible: address.assignment != AddressType.private && address.assignment != AddressType.contact,
              replacement: SizedBox.shrink(),
            child: Expanded(
                child: ElevatedButton(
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
                onOverride(address);
              },
              child: Text(
                  "Übernahme aus vorheriger Addresse".toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  )
              )
          ))),

        ]);
  }
}