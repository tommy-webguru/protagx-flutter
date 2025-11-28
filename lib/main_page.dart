import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'account.dart';
import 'admin_page.dart';
import 'application_page.dart';
import 'content_page.dart';
import 'feedback_page.dart';
import 'message_page.dart';
import 'page_provider.dart';
import 'process_page.dart';
import 'process_resume_page.dart';
import 'profile_page.dart';
import 'setting_page.dart';
import 'status_page.dart';

class MainPage extends StatelessWidget {
  final String? fragment;

  const MainPage({
    super.key,
    // these values are now configurable with sensible default values
    this.breakpoint = 1000.0, required this.fragment,
  });

  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 650;
    final screenWidth = MediaQuery.of(context).size.width;
    return Consumer2<PageProvider, Account>(
        builder: (context, pageProvider, account, child) {
          final picture = account.src.isNotEmpty ? Image.memory(Uint8List.fromList(account.src)).image : account.image.contains('https://')
              ? NetworkImage(account.image)
              : AssetImage(account.image);

          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              leadingWidth: 220,
              leading: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  icon: Image.asset(height: 50.0, "assets/images/stadtplatz-logo2.png"),
                  onPressed: () {
                    openLink("https://stadtplatz.de");
                  },
                ),
              ),

              backgroundColor: const Color.fromARGB(255, 255, 255, 255),
              actions: [
                (screenWidth >= breakpoint) ?
                TextButton(
                  onPressed: () {
                    pageProvider.setPage("Vorgang Bearbeiten");
                  },
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.hovered)) {
                        return const Color(0xFFE40422);
                      }
                      return const Color(0xFF13245B);
                    }),
                  ),
                  child: const Text('Startseite',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ) : SizedBox.shrink(),

                (screenWidth >= breakpoint) ?
                Padding(
                  padding: const EdgeInsets.only(right: 10.0, left:10.0),
                  child: TextButton(
                    onPressed: () {
                      openLink("https://stadtplatz.de/de-de/vorteile");
                    },
                    style: ButtonStyle(
                      foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                        if (states.contains(WidgetState.hovered)) {
                          return const Color(0xFFE40422);
                        }
                        return const Color(0xFF13245B);
                      }),
                    ),
                    child: const Text('Über uns',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),) : SizedBox.shrink(),

                (screenWidth >= breakpoint) ?
                Padding(
                  padding: const EdgeInsets.only(right: 10.0, left:10.0),
                  child: TextButton(
                    onPressed: () async {
                      showBookings(context, pageProvider, account.login);
                    },
                    style: ButtonStyle(
                      foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                        if (states.contains(WidgetState.hovered)) {
                          return const Color(0xFFE40422);
                        }
                        return const Color(0xFF13245B);
                      }),
                    ),
                    child: const Text('Meine Buchungen',
                      style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),),
                  ),) : SizedBox.shrink(),

                // (screenWidth >= breakpoint) ?
                // Row(
                //   mainAxisSize: MainAxisSize.min,
                //   mainAxisAlignment: MainAxisAlignment.start,
                //   crossAxisAlignment: CrossAxisAlignment.center,
                //   children: [
                //     Text('Deutsch', style: TextStyle(color: Colors.black, fontSize: 12)),
                //     PopupMenuButton(
                //       onSelected: (newValue) { // add this property
                //         switch(newValue) {
                //           case 0:
                //           // ToDo
                //           case 1:
                //           // ToDo
                //         }
                //       },
                //       icon: const Icon(CupertinoIcons.globe),
                //       itemBuilder: (BuildContext context) => <PopupMenuEntry>[
                //         const PopupMenuItem(
                //           value: 0,
                //           child: ListTile(
                //             leading: Icon(CupertinoIcons.globe,),
                //             title: Text('Deutsch'),
                //           ),
                //         ),
                //         const PopupMenuItem(
                //           value: 1,
                //           child: ListTile(
                //             leading: Icon(CupertinoIcons.globe,),
                //             title: Text('English'),
                //           ),
                //         ),
                //       ],
                //     ),
                //   ],) : SizedBox.shrink(),

                Visibility(
                  visible: screenWidth >= breakpoint,
                  child: account.login ?
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: IconButton(
                    icon: CircleAvatar(
                      backgroundImage: picture as ImageProvider,),
                    tooltip: 'Nutzer Profil',
                    onPressed: () {
                      showUserProfile(context, pageProvider, account.login);
                    },
                  ),
                )
                    :
                Row(
                  children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10.0, left:10.0),
                    child:
                    ElevatedButton(
                      style: ButtonStyle(
                          foregroundColor: WidgetStateProperty.all<Color>(Colors.black),
                          backgroundColor: WidgetStateProperty.all<Color>(Colors.white),
                          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                  side: BorderSide(color: Colors.black)
                              )
                          )
                      ),
                      onPressed: () async {
                        onLogin(context);
                      },
                      child: Text(
                          "Anmelden",
                          style: TextStyle(
                            color: Color(0xFF13245B),
                            fontSize: 16,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          )
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 10.0, left:10.0),
                    child: Tooltip(
                      message: "Neuer Benutzer? Klicke im Anmeldeformular unten auf 'Registrieren'!",
                      textStyle: TextStyle(
                        color: Color(0xFF13245B),
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFFF2F2F2),
                        borderRadius: const BorderRadius.all(
                            Radius.circular(4)),
                      ),
                      child: ElevatedButton(
                        style: ButtonStyle(
                            foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
                            backgroundColor: WidgetStateProperty.all<Color>(Colors.black),
                            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                    borderRadius: BorderRadius.zero,
                                    side: BorderSide(color: Colors.black)
                                )
                            )
                        ),
                        onPressed: () {
                          onRegister(context);
                        },
                        child: Text(
                            "Registrieren",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            )
                        ),
                      ),
                    ),
                  ),
                ],),
                ),

                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(4.0),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.grey, Colors.white],
                    ),
                  ),
                  height: 4.0,
                ),
              ),
            ),
            endDrawer: Drawer(
              // Add a ListView to the drawer. This ensures the user can scroll
              // through the options in the drawer if there isn't enough vertical
              // space to fit everything.
              child: ListView(
                // Important: Remove any padding from the ListView.
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    padding: EdgeInsets.all(0.0),
                    decoration: BoxDecoration(
                      color: Color(0xFF324FA3),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Padding(padding: const EdgeInsets.only(left: 10.0), child: Text(
                          'Menu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded),
                          color: Colors.white,
                          onPressed: () => Navigator.of(context).pop(),
                        ),

                      ],
                    ),
                  ),

                  ListTile(
                    leading: Icon(Icons.home, color: Color(0xFF13245B)),
                    title: Text('Startseite',
                      style: TextStyle(
                      color: Color(0xFF13245B),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      pageProvider.setPage("Vorgang Bearbeiten");
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.help, color: Color(0xFF13245B)),
                    title: Text('Über uns', style: TextStyle(
                      color: Color(0xFF13245B),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),),
                    onTap: () async {
                      Navigator.pop(context);
                      openLink("https://stadtplatz.de");
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.person, color: account.login ? Color(0xFF13245B) : Color(0xFF666666)),
                    title: Text('Mein Profil', style: TextStyle(
                      color: account.login ? Color(0xFF13245B) : Color(0xFF666666),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),),
                    onTap: !account.login ? null : () {
                      Navigator.pop(context);
                      showUserProfile(context, pageProvider, account.login);
                    },
                  ),
                  ListTile(
                    leading: Icon(CupertinoIcons.sparkles, color: account.login ? Color(0xFF13245B) : Color(0xFF666666)),
                    title: Text('Meine Buchungen', style: TextStyle(
                      color: account.login ? Color(0xFF13245B) : Color(0xFF666666),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),),
                    onTap: !account.login ? null : () {
                      Navigator.pop(context);
                      showBookings(context, pageProvider, account.login);
                    },
                  ),
                  Visibility(
                    visible: account.login && account.isAdmin(),
                    child: ListTile(
                      leading: Icon(CupertinoIcons.ant, color: Color(0xFF13245B)),
                      title: Text('Zum Workflow', style: TextStyle(
                        color: Color(0xFF13245B),
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),),
                      onTap: () {
                        Navigator.pop(context);
                        openLink("https://workflow.fair-urban-space.de/admin/bookings");
                      },
                    ),
                  ),
                  // ListTile(
                  //   leading: Icon(Icons.settings),
                  //   title: Text('Einstellungen', style: TextStyle(
                  //     color: Color(0xFF13245B),
                  //     fontSize: 16,
                  //     fontFamily: 'Berlin Type',
                  //     fontWeight: FontWeight.w400,
                  //   ),),
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     pageProvider.setPage("Einstellungen");
                  //   },
                  // ),
                  ListTile(
                    leading: Icon(CupertinoIcons.bolt_fill, color: !account.login ? Color(0xFF13245B) : Color(0xFF666666)),
                    title: Text('Anmelden', style: TextStyle(
                      color: !account.login ? Color(0xFF13245B) : Color(0xFF666666),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),),
                    onTap: account.login ? null : () {
                      Navigator.pop(context);
                      onLogin(context);
                    },
                  ),
                  Tooltip(
                    message: "Neuer Benutzer? Klicke im Anmeldeformular unten auf 'Registrieren'!",
                    textStyle: TextStyle(
                      color: Color(0xFF13245B),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      borderRadius: const BorderRadius.all(
                          Radius.circular(4)),
                    ),
                    child: ListTile(
                      leading: Icon(CupertinoIcons.add_circled, color: !account.login ? Color(0xFF13245B) : Color(0xFF666666)),
                      title: Text('Registrieren', style: TextStyle(
                        color: !account.login ? Color(0xFF13245B) : Color(0xFF666666),
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),),
                      onTap: !account.login ? null : () {
                        Navigator.pop(context);
                        onRegister(context);
                      },
                    ),
                  ),
                  // Container(width: double.infinity,
                  //   color: Color(0xFF9085BD).withOpacity(0.5),
                  //   child: Padding(
                  //     padding: EdgeInsets.all(10.0),
                  //     child:Text("Sprache der App ändern"),
                  //   ),
                  // ),
                  // ListTile(
                  //   leading: Icon(CupertinoIcons.globe),
                  //   title: Text('English'),
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //   },
                  // ),
                  // ListTile(
                  //   leading: Icon(CupertinoIcons.globe),
                  //   title: Text('Deutsch'),
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //   },
                  // ),
                  ListTile(
                    leading: Icon(Icons.exit_to_app, color: account.login ? Color(0xFF13245B) : Color(0xFF666666)),
                    title: Text('Abmelden', style: TextStyle(
                      color: account.login ? Color(0xFF13245B) : Color(0xFF666666),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),),
                    onTap: !account.login ? null : () {
                      Navigator.pop(context);
                      onLogout(context);
                    },
                  ),
                ],
              ),
            ),
            body: getBody(context, pageProvider, account, isMobile),
          );
        }
    );
  }

  Widget getBody(BuildContext context, PageProvider pageProvider, Account account, bool isMobile) {
    // a map of ("page name", WidgetBuilder) pairs
    final availablePages = <String, WidgetBuilder>{
      //"Home Screen": (_) => const HomePage(),
      // "Kalender": (_) => const CalenderPage(),
      "Vorgang Bearbeiten": (_) => ProcessPage(),
      "Buchung Bearbeiten": (_) => ProcessResumePage(),
      "Buchung Anzeigen": (_) => ApplicationPage(isMobile: isMobile),
      "Profil": (_) => ProfilePage(isMobile: isMobile),
      "Feedback": (_) => const FeedbackPage(),
      // "Help": (_) => const HelpPage(),
      "Einstellungen": (_) => const SettingPage(),
      "Mitteilungen": (_) => const MessagesPage(),
      "StatusPage": (_) => StatusPage(isMobile: isMobile),
      "AdminPage": (_) => const AdminPage(),
      "Imprint": (_) => ContentPage(key: ValueKey("imprint"), isMobile: isMobile, query:"imprint", tenantId: account.tenantId),
      "Terms": (_) => ContentPage(key: ValueKey("terms"), isMobile: isMobile, query:"terms", tenantId: account.tenantId),
      "Privacy": (_) => ContentPage(key: ValueKey("privacy"), isMobile: isMobile, query:"privacy", tenantId: account.tenantId),
      "Rules": (_) => ContentPage(key: ValueKey("rules"), isMobile: isMobile, query:"rules", tenantId: account.tenantId),
    };

    if (pageProvider.page.isEmpty) {
      //return Expanded(child: Center(child: AdaptableRow()));
      // return const HomePage();
      print("########## MainPage fragment $fragment");
      return ProcessPage(fragment: fragment ?? '');
    }

    if (availablePages.containsKey(pageProvider.page)) {
      return Builder(builder: availablePages[pageProvider.page]!);
    }

    return Expanded(child: Center(
      child: Text(pageProvider.page, style: Theme
          .of(context)
          .textTheme
          .headlineMedium),
    ),);
  }

  void showUserProfile(BuildContext context, PageProvider pageProvider, bool isLogin) {
    if (isLogin) {
      pageProvider.setPage("Profil");
    }else {
      onLogin(context);
    }
  }

  void showBookings(BuildContext context, PageProvider pageProvider, bool isLogin) {
    if (isLogin) {
      pageProvider.setPage("StatusPage");
    }else {
      onLogin(context);
    }
  }

  Future<void> onRegister(BuildContext context) async {
    Account user = context.read<Account>();
    user.onRegister();
  }

  Future<void> onLogin(BuildContext context) async {
    Account user = context.read<Account>();
    user.onLogin();
  }

  Future<void> onLogout(BuildContext context) async {
    Account user = context.read<Account>();
    user.onLogout();

    context.read<PageProvider>().setPage("Vorgang Bearbeiten");
  }

  Future<void> openLink(String link) async {
    final Uri url = Uri.parse(link);

    if (kIsWeb) {
      // html.window.open(link, '_blank');
      await launchUrl(url, webOnlyWindowName: "_blank");
    } else {
      await launchUrl(url, webOnlyWindowName: "_blank");
    }
  }
}
