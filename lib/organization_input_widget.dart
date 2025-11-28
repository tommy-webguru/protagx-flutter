import 'package:flutter/material.dart';

import 'address.dart';
import 'simple_drop_down_widget.dart';
import 'simple_text_input_widget.dart';

class OrganizationInputWidget extends StatelessWidget {
  final bool isMobile;
  final Address address;
  final Function(Address) onChanged;

  const OrganizationInputWidget({super.key, required this.address, required this.onChanged, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Organisationsname',
                placeholder: 'Hier eingeben',
                hint: 'Vollständiger rechtlicher Name der Organisation',
                content: address.organization.name,
                mandatory: true,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(name: value));
                  onChanged(address);
                },
              ),
              ),
              Expanded(child: SimpleTextInputWidget(
                label: 'Webseite',
                placeholder: 'https://beispiel.de',
                content: address.organization.website,
                mandatory: true,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(website: value));
                  onChanged(address);
                },
              ),
              ),
            ]),
        Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Über uns',
                placeholder: 'Kurze Beschreibung',
                hint: 'Kurzer Profiltext (max. 255 Zeichen)',
                content: address.organization.aboutUs,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(aboutUs: value));
                  onChanged(address);
                },
              ),
              ),
            ]),
        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SimpleDropDownWidget(
                label: 'Rechtsform',
                placeholder: 'Bitte auswählen',
                content: address.organization.legalEntityType,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(legalEntityType: value));
                  onChanged(address);
                }, values: ['none', 'GmbH', 'AG', 'UG', 'KG', 'OHG', 'GbR', 'PartG', 'PartGmbB', 'eV', 'gGmbH', 'Stiftung', 'öffentliche_Einrichtung', 'Körperschaft_öffentlichen_Rechts', 'Einzelunternehmen', 'freiberuflich', 'sonstige'],
              ),
              ),
              Expanded(
                child: SimpleDropDownWidget(
                label: 'Organisationstyp',
                placeholder: 'Bitte auswählen',
                content: address.organization.nonProfitStatus,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(nonProfitStatus: value));
                  onChanged(address);
                }, values: ['none', 'gewerblich', 'gemeinnützig', 'kirchlich', 'öffentlich', 'wissenschaftlich'],
              ),
              ),
            ]),
        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SimpleDropDownWidget(
                label: 'Art der Steuer-ID',
                placeholder: 'Bitte auswählen',
                content: address.organization.taxIdType,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(taxIdType: value));
                  onChanged(address);
                }, values: ['none', 'USt-IdNr', 'Steuer-ID', 'Vereinsregister-Nr', 'Handelsregister-Nr'],
              ),
              ),
              Expanded(child: SimpleTextInputWidget(
                label: 'Steuer-ID',
                placeholder: 'z.B. DE123456789',
                hint: 'Steuer-ID oder Umsatzsteuer-Identifikationsnummer',
                content: address.organization.taxId,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(taxId: value));
                  onChanged(address);
                },
              ),
              ),
            ]),

        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Registernummer',
                placeholder: 'z.B. HRB 123456',
                hint: 'Handelsregister- oder Vereinsregisternummer',
                content: address.organization.legalRegistrationNumber,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(legalRegistrationNumber: value));
                  onChanged(address);
                },
              ),
              ),
              Expanded(child: SimpleTextInputWidget(
                label: 'Zuständigkeit',
                placeholder: 'z.B. Amtsgericht München',
                hint: 'Zuständiges Bundesland oder Registergericht',
                content: address.organization.legalJurisdiction,
                onChanged: (value) {
                  address.setOrganization(address.organization.copyWith(legalJurisdiction: value));
                  onChanged(address);
                },
              ),
              ),
            ]
        ),

        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Kontakt-E-Mail',
                placeholder: 'info@beispiel.de',
                hint: 'Allgemeine E-Mail-Adresse der Organisation',
                content: '', //address.organization.email,
                onChanged: (value) {
                  //address.setOrganization(address.organization.copyWith(email: value));
                  onChanged(address);
                },
              ),
              ),
              Expanded(child: SimpleTextInputWidget(
                label: 'Telefon',
                placeholder: '+49 30 12345678',
                hint: 'Allgemeine Telefonnummer der Organisation',
                content: address.phone,
                onChanged: (value) {
                  onChanged(address.copyWith(phone: value));
                },
              ),
              ),
            ]
        ),

        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Straße',
                placeholder: 'Hier eingeben',
                content: address.street,
                onChanged: (value) {
                  onChanged(address.copyWith(street: value));
                },
              ),
              ),
              Expanded(child: SimpleTextInputWidget(
                label: 'Hausnummer',
                placeholder: 'Hier eingeben',
                content: address.streetNumber,
                onChanged: (value) {
                  onChanged(address.copyWith(streetNumber: value));
                },
              ),
              ),
            ]),
        Row(
          spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(child: SimpleTextInputWidget(
                label: 'Postleitzahl',
                placeholder: '12345',
                content: address.zipcode,
                onChanged: (value) {
                  onChanged(address.copyWith(zipcode: value));
                },
              ),
              ),
              Expanded(child: SimpleTextInputWidget(
                label: 'Stadt',
                placeholder: 'Hier eingeben',
                content: address.city,
                onChanged: (value) {
                  onChanged(address.copyWith(city: value));
                },
              ),
              ),
            ]),


      ],);
  }
}