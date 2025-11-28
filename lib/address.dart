
import 'organization.dart';
import 'user.dart';

enum AddressType { private, contact, billing }

class Address {
  final String uuid;
  final AddressType assignment;
  final String title;
  final Gender gender;
  final String firstName;
  final String lastName;
  final String phone;
  final String street;
  final String streetNumber;
  final String zipcode;
  final String city;
  final String associationRegister;
  final String taxNumber;

  Organization organization = Organization(id: "", name: "", domain: "", website: "", status: "active", taxId: "", taxIdType: "USt-IdNr", legalEntityType: "eV", legalRegistrationNumber: "", legalJurisdiction: "", nonProfitStatus: "öffentlich", discountEligibilityVerified: true, verificationDate: "2025-07-15T08:11:08.054Z", verificationDocuments: "", description: "", aboutUs: "", industry: "", annualRevenue: 0, numberOfEmployees: 0, foundedYear: "2025-07-15T08:11:08.054Z", closeDate: "2025-07-15T08:11:08.054Z", daysToClose: 0, salesStage: "new", type: "Y", contactAddressId: "");

  Address({required this.uuid, required this.assignment, required this.title, required this.gender, required this.firstName, required this.lastName, required this.phone, required this.street, required this.streetNumber, required this.zipcode, required this.city, required this.taxNumber, required this.associationRegister });

  factory Address.fromJSON(Map<String, dynamic> json) {
    return Address(
      uuid: json['id'] ?? '',
      assignment: AddressType.values.byName(json['assignment']),
      title: json['title'] ?? '',
      gender: Gender.values.byName(json['gender'] ?? "diverse"),
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      phone: json['phone'] ?? '',
      street: json['street'] ?? '',
      streetNumber: json['street_number'] ?? '',
      zipcode: json['zipcode'] ?? '',
      city: json['city'] ?? '',
      associationRegister: json['association_register'] ?? '',
      taxNumber: json['tax_number'] ?? '',
    );
  }

  Address copyWith({
    String? uuid,
    AddressType? assignment,
    String? title,
    Gender? gender,
    String? firstName,
    String? lastName,
    String? phone,
    String? streetNumber,
    String? street,
    String? zipcode,
    String? city,
    String? associationRegister,
    String? taxNumber,
  }) {
    return Address(
      uuid: uuid ?? this.uuid,
      assignment: assignment ?? this.assignment,
      title: title ?? this.title,
      gender: gender ?? this.gender,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      streetNumber: streetNumber ?? this.streetNumber,
      street: street ?? this.street,
      zipcode: zipcode ?? this.zipcode,
      city: city ?? this.city,
      associationRegister: associationRegister ?? this.associationRegister,
      taxNumber: taxNumber ?? this.taxNumber
    );
  }

  bool isPartiallyFilled() {
    bool firstNameOk = firstName.isNotEmpty;
    bool lastNameOk = lastName.isNotEmpty;
    bool phoneOk = phone.isNotEmpty;
    bool streetOk = street.isNotEmpty;
    bool streetNumberOk = streetNumber.isNotEmpty;
    bool zipcodeOk = zipcode.isNotEmpty;
    bool cityOk = city.isNotEmpty;

    return firstNameOk || lastNameOk || phoneOk || streetOk || streetNumberOk || zipcodeOk || cityOk;
  }

  bool isComplete() {
    bool firstNameOk = firstName.isNotEmpty;
    bool lastNameOk = lastName.isNotEmpty;
    bool phoneOk = phone.isNotEmpty;
    bool streetOk = street.isNotEmpty;
    bool streetNumberOk = streetNumber.isNotEmpty;
    bool zipcodeOk = zipcode.isNotEmpty;
    bool cityOk = city.isNotEmpty;

    return firstNameOk && lastNameOk && phoneOk && streetOk && streetNumberOk && zipcodeOk && cityOk;
  }

  factory Address.from(Address objectA){
    Address address = Address(
        uuid: objectA.uuid,
        assignment: objectA.assignment,
        title: objectA.title,
        gender: objectA.gender,
        firstName: objectA.firstName,
        lastName: objectA.lastName,
        phone: objectA.phone,
        streetNumber: objectA.streetNumber,
        street: objectA.street,
        zipcode: objectA.zipcode,
        city: objectA.city,
        associationRegister: objectA.associationRegister,
        taxNumber: objectA.taxNumber
    );

    address.setOrganization(objectA.getOrganization());

    return address;
  }

  Map<String, dynamic> toJson() => {
    'assignment': assignment.name,
    'title': title,
    'gender': gender.name,
    'first_name': firstName,
    'last_name': lastName,
    'phone': phone,
    'street_number': streetNumber,
    'street': street,
    'zipcode': zipcode,
    'city': city,
    'association_register': associationRegister,
    'tax_number': taxNumber,
  };

  void setOrganization(Organization organization) {
    this.organization = organization;
  }

  Organization getOrganization() {
    return organization.copyWith(contactAddressId: uuid);
  }
}
