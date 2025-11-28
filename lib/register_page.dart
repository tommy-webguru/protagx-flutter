import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'account.dart';

class RegisterPage extends StatefulWidget {
  final bool nonprofit;

  const RegisterPage({super.key, required this.nonprofit});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool isCheckedNonprofit = false;

  @override
  void initState() {
    super.initState();

    isCheckedNonprofit = widget.nonprofit;
  }

  @override
  Widget build(BuildContext context) {
    bool portraitMode = (MediaQuery.of(context).orientation == Orientation.portrait);
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.topRight,
          child: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(Icons.close_rounded),
            color: Colors.black,
          ),
        ),
        Text(
          'Ab hier musst du dich Anmelden!',
          style: TextStyle(
            color: Colors.black,
            fontSize: 32,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 20.0,),
        Text(
          'Wenn du noch nicht registriert bist, musst du dich registrieren.',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 20.0,),
        Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Align(alignment: Alignment.center, child:
              Container(
                padding: const EdgeInsets.only(right:10.0),
                width: double.infinity,
                height: 280,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Image.asset('assets/images/giraffe.png'),
                ),
              ),
              ),
              ),
              Expanded(child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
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
                            "Anmelden".toUpperCase(),
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            )
                        )
                    ),
                  ),
                  SizedBox(height: 10.0,),
                  SizedBox(
                    width: double.infinity,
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
                          onForgotPassword(context);
                        },
                        child: Text(
                            "Passwort vergessen".toUpperCase(),
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            )
                        )
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top:10.0, bottom: 10.0),
                    child: Row(children: [
                      Expanded(child: Container(
                        height: 1,
                        decoration: BoxDecoration(color: Color(0xFFCCCCCC)),
                      ),),
                      Text(
                        'oder',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Expanded(child: Container(
                        height: 1,
                        decoration: BoxDecoration(color: Color(0xFFCCCCCC)),
                      ),),
                    ],),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Tooltip(
                      message: "Neuer Benutzer? Klicke im Anmeldeformular unten auf 'Registrieren'!",
                      textStyle: TextStyle(
                        color: Colors.black,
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
                          onPressed: () async {
                            onRegister(context);
                          },
                          child: Text(
                              "Registrieren".toUpperCase(),
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w700,
                              )
                          )
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0,),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Die Registrierung erfolgt in 3 Schritten:",
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w400,
                          )),
                      Padding(
                        padding: EdgeInsets.only(left:20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("1.",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )),
                                SizedBox(width: 10.0),
                                Expanded(child: Text("Auf Registrieren klicken",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )),
                                ),
                              ],),

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("2.",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )),
                                SizedBox(width: 10.0),
                                Expanded(child: Text("Es erfolgt eine Weiterleitung auf unsere Anmeldeseite mit Link zum Registrieren", //Registrierungsseite",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )),),
                              ],),

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("3.",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )),
                                SizedBox(width: 10.0),
                                Expanded(child: Text("Deine bisherigen Eingaben gehen nicht verloren",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Berlin Type',
                                      fontWeight: FontWeight.w400,
                                    )),
                                ),
                              ],),
                          ],),
                      ),
                    ],),
                ],),
              ),
            ]),
        SizedBox(height: 20.0,),
      ],);
  }

  Future<void> onForgotPassword(BuildContext context) async {
    Navigator.of(context).pop();
    context.read<Account>().onForgotPassword();
  }

  Future<void> onLogin(BuildContext context) async {
    Navigator.of(context).pop();
    context.read<Account>().onLogin();
  }

  Future<void> onRegister(BuildContext context) async {
    Navigator.of(context).pop();
    context.read<Account>().onRegister();
  }
}