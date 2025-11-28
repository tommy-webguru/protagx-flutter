import 'package:intl/intl.dart';

import 'address.dart';

enum UserRole { user, admin }

enum Gender { male, female, diverse }

class User {
  final String uuid;
  final String givenName;
  final String familyName;
  final Gender gender;
  final List<UserRole> roles;
  final String email;
  final DateTime birthday;
  final String about;
  final bool actsOnBehalfOfOrganization;
  final String tenantId;
  final String organizationId;
  final List<Address> addresses;

  User({required this.uuid, required this.tenantId, required this.organizationId, required this.actsOnBehalfOfOrganization,required this.givenName, required this.familyName, required this.gender, required this.roles, required this.email, required this.birthday, required this.about, required this.addresses });

  factory User.fromJSON(Map<String, dynamic> json) {
    var rolesList = json['roles'] as List;
    final roles = rolesList
        .whereType<String>()
        .map((item) => UserRole.values.byName(item))
        .toList();

    var addressList = json['addresses'] as List;
    List<Address> addresses = addressList.map((i) => Address.fromJSON(i)).toList();

    return User(
        uuid: json['uuid'] ?? json['user_id'] ?? '',
        givenName: json['first_name'] ?? '',
        familyName: json['last_name'] ?? '',
        gender: Gender.values.byName(json['gender'] ?? 'diverse'),
        roles: roles,
        email: json['email'] ?? '',
        birthday: DateTime.parse(json['birthday'] ?? '2025-05-22'),
        about: json['about'] ?? '',
        actsOnBehalfOfOrganization: json['acts_on_behalf_of_organization'] ?? false,
        tenantId: json['tenant_id'] ?? '',
        organizationId: json['organization_id'] ?? '',
        addresses: addresses);
  }

  factory User.from(User objectA){
    return User(
      uuid: objectA.uuid,
      givenName: objectA.givenName,
      familyName: objectA.familyName,
      gender: objectA.gender,
      roles: objectA.roles,
      email: objectA.email,
      birthday: objectA.birthday,
      about: objectA.about,
      actsOnBehalfOfOrganization: objectA.actsOnBehalfOfOrganization,
      tenantId: objectA.tenantId,
      organizationId: objectA.organizationId,
      addresses: List<Address>.from(objectA.addresses),
    );
  }

  User copyWith({
    String? uuid,
    String? givenName,
    String? familyName,
    Gender? gender,
    List<UserRole>? roles,
    String? email,
    DateTime? birthday,
    String? about,
    bool? actsOnBehalfOfOrganization,
    String? tenantId,
    String? organizationId,
    List<Address>? addresses
  }) {
    return User(
      uuid: uuid ?? this.uuid,
      givenName: givenName ?? this.givenName,
      familyName: familyName ?? this.familyName,
      gender: gender ?? this.gender,
      roles: roles ?? this.roles,
      email: email ?? this.email,
      birthday: birthday ?? this.birthday,
      about: about ?? this.about,
      actsOnBehalfOfOrganization: actsOnBehalfOfOrganization ?? this.actsOnBehalfOfOrganization,
      tenantId: tenantId ?? this.tenantId,
      organizationId: organizationId ?? this.organizationId,
      addresses: addresses ?? List<Address>.from(this.addresses),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'first_name': givenName,
      'last_name': familyName,
      'gender': gender.name,
      'external_id': "string",
      'password_hash': "string",
      'status': "active",
      'roles': roles.map((role) => role.name).toList(),
      'email': email,
      'birthday': DateFormat("yyyy-MM-dd").format(birthday),
      'about': about,
      'acts_on_behalf_of_organization': actsOnBehalfOfOrganization,
      'tenant_id': tenantId,
      'organization_id': organizationId,
      'addresses': addresses,
    };
  }
}
