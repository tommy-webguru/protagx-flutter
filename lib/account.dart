import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';

import 'address.dart';
import 'http_client_service.dart';
import 'organization.dart';
import 'user.dart';

class Account with ChangeNotifier {
  String uuid = "";
  String image = "";
  String givenName = "";
  String familyName = "";
  String email = "";
  String about = "";
  bool actsOnBehalfOfOrganization = false;
  String tenantId = "8d98e352-365f-11f0-8dea-d515ea57f3bd";
  String organizationId = "";
  DateTime birthday = DateTime.now().subtract(Duration(days: 7000));
  List<Address> addresses = [];
  List<UserRole> roles = [];
  Uint8List src = Uint8List(0);
  bool login = false;
  // bool login = true;
  String error = "";

  Map<String, dynamic> toJson() => {
    'uuid': uuid,
    'imagePath': image,
    'givenName': givenName,
    'familyName': familyName,
    'email': email,
    'about': about,
    'actsOnBehalfOfOrganization': actsOnBehalfOfOrganization,
    'tenantId': tenantId,
    'organizationId': organizationId,
    'addresses': jsonEncode(addresses),
    'src': src,
    'login': login,
  };

  // bool kDebugMode = true;
  bool kDebugMode = false;
  final discoveryDocumentUri = Uri.parse("https://iam.stadtplatz.de/realms/VHP/.well-known/openid-configuration");
  final htmlPageLinkDevelopment = Uri.parse('http://localhost:49430/redirect.html');
  final htmlPageLinkProduction = Uri.parse('https://app2.fair-urban-space.de/redirect.html');

  OidcUserManager? manager;
  OidcUser? identity;

  Account (){
    initData();
  }

  void resetUser() {
    uuid = "51c3e343-42a3-11f0-8c2e-9c6b003e961c";
    image = "assets/images/giraffe.png";
    givenName = "Max";
    familyName = "Mustermann";
    email = 'emailtester@stadtplatz.de';
    addresses = [];
    roles = [UserRole.user];
    about = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua...';
    actsOnBehalfOfOrganization = false;
    tenantId = "";
    organizationId = "";
    src = Uint8List(0);
  }

  Future<void> initData() async {
    resetUser();

    final htmlPageLink = kDebugMode ? htmlPageLinkDevelopment : htmlPageLinkProduction;

    final redirectUri = htmlPageLink;
    final postLogoutRedirectUri = htmlPageLink;
    final frontChannelLogoutUri = htmlPageLink.replace(
        queryParameters: {
          ...htmlPageLink.queryParameters,
          'requestType': 'front-channel-logout'
        }
    );

    manager = OidcUserManager.lazy(
      discoveryDocumentUri: discoveryDocumentUri,
      clientCredentials: const OidcClientAuthentication.clientSecretPost(
        clientId: 'stadtplatzapp',
        clientSecret: 'aVx35WNTlGEZQvYU3kfo7INSeZEjbwsD',
      ),
      store: OidcDefaultStore(),
      keyStore: JsonWebKeyStore(),
      settings: OidcUserManagerSettings(
        frontChannelLogoutUri: frontChannelLogoutUri,
        refreshBefore: (token) {
          return const Duration(seconds: 1);
        },
        strictJwtVerification: true,
        // set to true to enable offline auth
        supportOfflineAuth: false,
        // scopes supported by the provider and needed by the client.
        scope: ['openid', 'profile', 'email', 'offline_access'],
        postLogoutRedirectUri: kIsWeb
            ? postLogoutRedirectUri
            : Platform.isAndroid || Platform.isIOS || Platform.isMacOS
            ? Uri.parse('com.bdayadev.oidc.example:/endsessionredirect')
            : Platform.isWindows || Platform.isLinux
            ? Uri.parse('http://localhost:0')
            : null,
        redirectUri: kIsWeb
        // this url must be an actual html page.
        // see the file in /web/redirect.html for an example.
        //
        // for debugging in flutter, you must run this app with --web-port 22433
            ? redirectUri
            : Platform.isIOS || Platform.isMacOS || Platform.isAndroid
        // scheme: reverse domain name notation of your package name.
        // path: anything.
            ? Uri.parse('com.bdayadev.oidc.example:/oauth2redirect')
            : Platform.isWindows || Platform.isLinux
        // using port 0 means that we don't care which port is used,
        // and a random unused port will be assigned.
        //
        // this is safer than passing a port yourself.
        //
        // note that you can also pass a path like /redirect,
        // but it's completely optional.
            ? Uri.parse('http://localhost:0')
            : Uri(),
      ),
      // TODO: add other settings
    );

    manager!.userChanges().listen((user) async {
      print('currentUser changed to $user');
      identity = user;

      if (identity != null) {
        uuid = identity!.uid ?? '';
        givenName = identity!.userInfo["given_name"] ?? '';
        familyName = identity!.userInfo["family_name"] ?? '';
        email = identity!.userInfo["email"] ?? '';
        about = "Bitte hier Selbstbeschreibung eintragen.";

        addresses = [
          Address(uuid: "", assignment: AddressType.private, title: "", gender: Gender.diverse, firstName: givenName, lastName: familyName, phone: "", streetNumber: "", street: "", zipcode: "", city: "", taxNumber: "", associationRegister: ""),
          Address(uuid: "", assignment: AddressType.contact, title: "", gender: Gender.diverse, firstName: "", lastName: "", phone: "", streetNumber: "", street: "", zipcode: "", city: "", taxNumber: "", associationRegister: ""),
          Address(uuid: "", assignment: AddressType.billing, title: "", gender: Gender.diverse, firstName: "", lastName: "", phone: "", streetNumber: "", street: "", zipcode: "", city: "", taxNumber: "", associationRegister: "")
        ];

        try {
          List<User> users = await HttpClientService().fetchUser(uuid);

          if (users.isNotEmpty) {
            User user = users.first;

            givenName = user.givenName;
            familyName = user.familyName;
            birthday = user.birthday;
            about = user.about;
            actsOnBehalfOfOrganization = user.actsOnBehalfOfOrganization;
            tenantId = user.tenantId;
            organizationId = user.organizationId;
            roles = user.roles;
            addresses = user.addresses;
            src = await HttpClientService().fetchProfileImage(uuid);

            try {
              List<Organization> organizations = await HttpClientService().fetchOrganization(organizationId);

              if (organizations.isNotEmpty) {
                for (Address address in addresses) {
                  if (address.assignment == AddressType.contact) {
                    address.setOrganization(organizations.first);
                  }
                }
              }
            } on Exception catch (e) {
              print("###### $e");
            }
          }

        } on Exception catch (e) {
          print("###### $e");
          error = "Error: ${e.toString()}";
        }

      } else {
        roles = [UserRole.user];
        addresses = [
          Address(uuid: "", assignment: AddressType.private, title: "", gender: Gender.diverse, firstName: "Max", lastName: "Mustermann", phone: "1111-2222", streetNumber: "42", street: "Musterstrasse", zipcode: "12345", city: "Musterstadt", taxNumber: "", associationRegister: ""),
          Address(uuid: "", assignment: AddressType.contact, title: "", gender: Gender.diverse, firstName: "", lastName: "", phone: "", streetNumber: "", street: "", zipcode: "", city: "", taxNumber: "", associationRegister: ""),
          Address(uuid: "", assignment: AddressType.billing, title: "", gender: Gender.diverse, firstName: "", lastName: "", phone: "", streetNumber: "", street: "", zipcode: "", city: "", taxNumber: "", associationRegister: "")
        ];
      }

      notifyListeners();
    });
  }

  bool isLogin() {
    return login;
  }

  bool hasAddressCompleted() {
    if (actsOnBehalfOfOrganization) {
      for (Address address in addresses) {
        if (address.assignment == AddressType.contact) {
          if (address.isComplete()) {
            return true;
          }
        }
      }
    } else {
      for (Address address in addresses) {
        if (address.isComplete()) {
          return true;
        }
      }
    }
    return false;
  }

  bool isAdmin() {
    for (UserRole role in roles) {
      if (role == UserRole.admin) {
        return true;
      }
    }
    return false;
  }

  bool isAdult() {
    DateTime today = DateTime.now();
    DateTime adultDate = DateTime(
      birthday.year + 18,
      birthday.month,
      birthday.day,
    );

    return adultDate.isBefore(today);
  }

  Future<void> onRegister() async {
    Uri authorizationEndpointUri = Uri.parse("https://iam.stadtplatz.de/realms/VHP/login-actions/registration");
    try {
      await manager!.init();

      await manager!.loginAuthorizationCodeFlow(
        discoveryDocumentOverride: manager!.discoveryDocument.copyWith(
           authorizationEndpoint: authorizationEndpointUri,
        )
      );
    } on Exception catch (e) {
      print("###### $e");
      error = "Error: ${e.toString()}";
    }

    notifyListeners();
  }

  Future<void> onForgotPassword() async {
    Uri authorizationEndpointUri = Uri.parse("https://iam.stadtplatz.de/realms/VHP/login-actions/reset-credentials");
    try {
      await manager!.init();

      await manager!.loginAuthorizationCodeFlow(
          discoveryDocumentOverride: manager!.discoveryDocument.copyWith(
            authorizationEndpoint: authorizationEndpointUri,
          )
      );
    } on Exception catch (e) {
      print("###### $e");
      error = "Error: ${e.toString()}";
    }

    notifyListeners();
  }

  Future<void> onLogin() async {
    try {
      await manager!.init();

      identity = await manager!.loginAuthorizationCodeFlow();
    } on Exception catch (e) {
      print("###### $e");
      error = "Error: ${e.toString()}";
    }

    login = true;

    notifyListeners();
  }

  Future<void> onLogout() async {
    try {
      await manager!.init();

      await manager!.logout(
        //after logout, go back to home
        originalUri: Uri.parse('/'),
        options: OidcPlatformSpecificOptions(
          web: OidcPlatformSpecificOptions_Web(
            navigationMode: OidcPlatformSpecificOptions_Web_NavigationMode.newPage,
          ),
        ),
      );
    } on Exception catch (e) {
      print("###### $e");
      error = "Error: ${e.toString()}";
    }

    resetUser();

    login = false;

    notifyListeners();
  }

  User getUser() {
    return User(uuid:uuid, givenName:givenName, familyName:familyName, gender:Gender.diverse, roles: [UserRole.user], email:email, birthday: birthday, about:about, actsOnBehalfOfOrganization: actsOnBehalfOfOrganization, addresses:addresses, tenantId: tenantId, organizationId: organizationId);
  }
}
