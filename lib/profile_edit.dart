import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vhp/application.dart';

import 'account.dart';
import 'address.dart';
import 'address_selection_widget.dart';
import 'calendar_booking_type.dart';
import 'checkbox_with_label.dart';
import 'display_image.dart';
import 'draft.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'http_client_service.dart';
import 'location.dart';
import 'multiline_text_box_widget.dart';
import 'organization.dart';
import 'page_provider.dart';
import 'page_view_cubit.dart';
import 'simple_text_input_widget.dart';
import 'user.dart';

class ProfileEdit extends StatefulWidget {
  final bool isMobile;

  const ProfileEdit({super.key, required this.isMobile});

  @override
  State<ProfileEdit> createState() => _ProfileEditState();
}

class _ProfileEditState extends State<ProfileEdit> {
  Map<AddressType, Address> addresses = {};
  Uint8List src = Uint8List.fromList([]);
  String givenName = "";
  String familyName = "";
  String email = "";
  String about = "";
  bool actsOnBehalfOfOrganization = false;
  String tenantId = "";
  String organizationId = "";
  String image = "";
  DateTime birthday = DateTime.now();
  bool disabled = false;

  @override
  void initState() {
    super.initState();

    Account user = context.read<Account>();
    givenName = user.givenName;
    familyName = user.familyName;
    email = user.email;
    birthday = user.birthday;
    src = user.src;
    about = user.about;
    actsOnBehalfOfOrganization = user.actsOnBehalfOfOrganization;
    tenantId = user.tenantId;
    organizationId = user.organizationId;
    image = user.image;

    for (Address a in user.addresses) {
      addresses[a.assignment] = Address.from(a);
    }
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: EdgeInsets.only(
          left: paddingHorizontal,
          right: paddingHorizontal,
          bottom: 40.0,
        ),
        child: _buildContent(widget.isMobile),
      ),
    );
  }

  // Handles navigation and prompts refresh.
  void navigateSecondPage(BuildContext context, String editForm) {
    switch (editForm) {
      case "EditImagePage":
        context.read<PageViewCubit>().jumpToPage(1);
        break;
    }
  }

  void updateUserValue() async {
    Account user = context.read<Account>();
    user.givenName = givenName;
    user.familyName = familyName;
    user.email = email;
    user.about = about;
    user.actsOnBehalfOfOrganization = actsOnBehalfOfOrganization;
    user.birthday = birthday;
    user.addresses = addresses.values.toList();
  }

  Future<void> saveUserValue() async {
    Account user = context.read<Account>();
    user.givenName = givenName;
    user.familyName = familyName;
    user.email = email;
    user.about = about;
    user.actsOnBehalfOfOrganization = actsOnBehalfOfOrganization;
    user.birthday = birthday;
    user.addresses = addresses.values.toList();
    String uuid = user.uuid;

    if (user.login) {
      try {
        List<User> users = await HttpClientService().fetchUser(uuid);

        if (users.isNotEmpty) {
          User update = users.first;
          await HttpClientService().updateUser(
            update.copyWith(
              about: user.about,
              birthday: user.birthday,
              actsOnBehalfOfOrganization: user.actsOnBehalfOfOrganization,
            ),
          );

          for (Address address in user.addresses) {
            if (address.isPartiallyFilled()) {
              await HttpClientService().updateAddress(address);
            }
          }

          if (user.actsOnBehalfOfOrganization) {
            for (Address address in user.addresses) {
              if (address.assignment == AddressType.contact) {
                Organization organization = address.getOrganization();
                organization = organization.copyWith(id: organizationId);
                try {
                  await HttpClientService().updateOrganization(organization);
                } on Exception catch (e) {
                  print("###### $e");
                  user.error = "Error: ${e.toString()}";
                }
              }
            }
          }
        } else {
          User create = User(
            uuid: user.uuid,
            givenName: givenName,
            familyName: familyName,
            gender: Gender.diverse,
            roles: [UserRole.user],
            email: user.email,
            birthday: user.birthday,
            about: user.about,
            actsOnBehalfOfOrganization: user.actsOnBehalfOfOrganization,
            tenantId: user.tenantId,
            organizationId: user.organizationId,
            addresses: user.addresses,
          );

          List<User> users = await HttpClientService().storeUser(create);
          if (users.isNotEmpty) {
            User update = users.first;
            if (update.actsOnBehalfOfOrganization) {
              for (Address address in user.addresses) {
                if (address.assignment == AddressType.contact) {
                  Organization organization = address.getOrganization();
                  organization = organization.copyWith(id: update.organizationId);
                  try {
                    await HttpClientService().updateOrganization(organization);
                  } on Exception catch (e) {
                    print("###### $e");
                    user.error = "Error: ${e.toString()}";
                  }
                }
              }
            }
          }
        }

        if (user.src.isNotEmpty) {
          await HttpClientService().updateProfileImage(uuid, user.src);
        }
      } on Exception catch (e) {
        print("###### $e");
        user.error = "Error: ${e.toString()}";
      }
    }
  }

  Widget _buildContent(bool isMobile) {
    print("########### _buildContent profile edit");
    return isMobile
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Mein Profil',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        updateUserValue();
                        navigateSecondPage(context, "EditImagePage");
                      },
                      child: DisplayImage(
                        key: ValueKey(src),
                        imagePath: image,
                        src: src,
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20.0),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SimpleTextInputWidget(
                          enabled: false,
                          label: 'Vorname',
                          placeholder: 'Hier eingeben',
                          content: givenName,
                          onChanged: (value) {
                            setState(() {
                              givenName = value;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: SimpleTextInputWidget(
                          enabled: false,
                          label: 'Nachname',
                          placeholder: 'Hier eingeben',
                          content: familyName,
                          onChanged: (value) {
                            setState(() {
                              familyName = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  SimpleTextInputWidget(
                    enabled: false,
                    label: 'Email',
                    placeholder: 'Hier eingeben',
                    content: email,
                    onChanged: (value) {
                      setState(() {
                        email = value;
                      });
                    },
                  ),

                  SimpleTextInputWidget(
                    label: 'Geburtsdatum',
                    placeholder: 'Hier eingeben',
                    content: DateFormat("dd.MM.yyyy").format(birthday),
                    onChanged: (value) {
                      setState(() {
                        try {
                          birthday = DateFormat("dd.MM.yyyy").parse(value);
                        } on Exception catch (e) {
                          print("###### $e");
                        }
                      });
                    },
                  ),
                  MultilineTextBoxWidget(
                    label: 'Selbstbeschreibung',
                    placeholder: 'Hier eingeben',
                    content: about,
                    onChanged: (value) {
                      setState(() {
                        about = value;
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              CheckBoxWithLabel(
                label: 'Handelt im Namen einer Organisation',
                isChecked: actsOnBehalfOfOrganization,
                onChanged: (checked) {
                  setState(() {
                    actsOnBehalfOfOrganization = checked;
                  });
                },
              ),
              AddressSelectionWidget(
                isMobile: widget.isMobile,
                assignment: actsOnBehalfOfOrganization ? AddressType.contact : AddressType.private,
                addresses: addresses.values.toList(),
                onChanged: (addressType, address) {
                  setState(() {
                    addresses[addressType] = Address.from(address);
                  });
                },
              ),
              SizedBox(height: 20.0),
              Row(
                spacing: 10.0,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.black,
                        backgroundColor: Color(0xFFF8ED45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(color: Colors.black),
                        ),
                      ),
                      onPressed: () async {
                        updateUserValue();
                        if (hasApplication(context.read<Draft>())) {
                          context.read<PageProvider>().setPage(
                            "Buchung Bearbeiten",
                          );
                        } else {
                          context.read<PageProvider>().setPage(
                            "Vorgang Bearbeiten",
                          );
                        }
                      },
                      child: Text(
                        "Abbrechen".toUpperCase(),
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
                  Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: disabled
                            ? null
                            : () async {
                          PageProvider pageProvider = context.read<PageProvider>();
                          Draft draft = context.read<Draft>();

                          setState(() {
                            disabled = true;
                          });
                          await saveUserValue();
                          setState(() {
                            disabled = false;
                          });
                          if (hasApplication(draft)) {
                            pageProvider.setPage(
                              "Buchung Bearbeiten",
                            );
                          } else {
                            pageProvider.setPage(
                              "Vorgang Bearbeiten",
                            );
                          }
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              "SPEICHERN",
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                fontSize: 20,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (disabled)
                              Container(
                                color: Colors.transparent,
                                child: const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xFFE40422),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(color: Colors.black),
                        ),
                      ),
                      onPressed: () {
                        updateUserValue();
                        context.read<PageProvider>().setPage(
                          "Vorgang Bearbeiten",
                        );
                      },
                      child: Text(
                        "Konto löschen".toUpperCase(),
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
                ],
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text(
                  'Mein Profil',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        updateUserValue();
                        navigateSecondPage(context, "EditImagePage");
                      },
                      child: DisplayImage(
                        imagePath: image,
                        src: src,
                        onPressed: () {},
                      ),
                    ),
                  ),

                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SimpleTextInputWidget(
                                enabled: false,
                                label: 'Vorname',
                                placeholder: 'Hier eingeben',
                                content: givenName,
                                onChanged: (value) {
                                  setState(() {
                                    givenName = value;
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: SimpleTextInputWidget(
                                enabled: false,
                                label: 'Nachname',
                                placeholder: 'Hier eingeben',
                                content: familyName,
                                onChanged: (value) {
                                  setState(() {
                                    familyName = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        SimpleTextInputWidget(
                          enabled: false,
                          label: 'Email',
                          placeholder: 'Hier eingeben',
                          content: email,
                          onChanged: (value) {
                            setState(() {
                              email = value;
                            });
                          },
                        ),

                        SimpleTextInputWidget(
                          label: 'Geburtsdatum',
                          placeholder: 'Hier eingeben',
                          content: DateFormat("dd.MM.yyyy").format(birthday),
                          onChanged: (value) {
                            setState(() {
                              try {
                                birthday = DateFormat(
                                  "dd.MM.yyyy",
                                ).parse(value);
                              } on Exception catch (e) {
                                print("###### $e");
                              }
                            });
                          },
                        ),
                        MultilineTextBoxWidget(
                          label: 'Selbstbeschreibung',
                          placeholder: 'Hier eingeben',
                          content: about,
                          onChanged: (value) {
                            setState(() {
                              about = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              CheckBoxWithLabel(
                label: 'Handelt im Namen einer Organisation',
                isChecked: actsOnBehalfOfOrganization,
                onChanged: (checked) {
                  setState(() {
                    actsOnBehalfOfOrganization = checked;
                  });
                },
              ),
              AddressSelectionWidget(
                isMobile: widget.isMobile,
                assignment: actsOnBehalfOfOrganization ? AddressType.contact : AddressType.private,
                addresses: addresses.values.toList(),
                onChanged: (addressType, address) {
                  setState(() {
                    addresses[addressType] = Address.from(address);
                  });
                },
              ),

              SizedBox(height: 20),

              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  spacing: 10.0,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.black,
                        backgroundColor: Color(0xFFF8ED45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(color: Colors.black),
                        ),
                      ),
                      onPressed: () async {
                        updateUserValue();
                        if (hasApplication(context.read<Draft>())) {
                          context.read<PageProvider>().setPage(
                            "Buchung Bearbeiten",
                          );
                        } else {
                          context.read<PageProvider>().setPage(
                            "Vorgang Bearbeiten",
                          );
                        }
                      },
                      child: Text(
                        "Abbrechen".toUpperCase(),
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
                    Flexible(
                      fit: FlexFit.loose,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: disabled
                            ? null
                            : () async {
                                PageProvider pageProvider = context.read<PageProvider>();
                                Draft draft = context.read<Draft>();

                                setState(() {
                                  disabled = true;
                                });
                                await saveUserValue();
                                setState(() {
                                  disabled = false;
                                });
                                if (hasApplication(draft)) {
                                  pageProvider.setPage(
                                    "Buchung Bearbeiten",
                                  );
                                } else {
                                  pageProvider.setPage(
                                    "Vorgang Bearbeiten",
                                  );
                                }
                              },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              "ÄNDERUNGEN SPEICHERN",
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                fontSize: 20,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (disabled)
                              Container(
                                color: Colors.transparent,
                                child: const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size.fromHeight(50.0),
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xFFE40422),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                          side: BorderSide(color: Colors.black),
                        ),
                      ),
                      onPressed: () {
                        context.read<PageProvider>().setPage(
                          "Vorgang Bearbeiten",
                        );
                      },
                      child: Text(
                        "Konto löschen".toUpperCase(),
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
                  ],
                ),
              ),
            ],
          );
  }

  bool hasApplication(Draft draft) {
    Application application = draft.getDraft();
    Location location = application.location;
    Map<DateTime, CalendarBookingType> period = application.period;
    EventType eventType = application.eventType;
    EventSize eventSize = application.eventSize;
    int participants = application.participants;

    return (location.id > 0 &&
    eventSize != EventSize.none &&
    eventType != EventType.none &&
    participants > 0 &&
    period.isNotEmpty);
  }
}
