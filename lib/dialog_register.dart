import 'package:flutter/material.dart';

import 'register_page.dart';

class DialogRegister extends StatelessWidget{
  final bool nonprofit;

  const DialogRegister({super.key, required this.nonprofit});

  @override
  Widget build(BuildContext context) {
    final GlobalKey alertKey = GlobalKey();

    /// https://stackoverflow.com/questions/55634168/how-to-check-whether-alert-dialog-is-open-in-flutter
    if (alertKey.currentContext != null) {
      Navigator.of(context).pop();
    }

    final maxWidth = 800.0;
    final screenWidth = MediaQuery.of(context).size.width;

    return Dialog(
      key: alertKey,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12.0))),
      // backgroundColor: Colors.transparent,
      elevation: 4,
      child:
      ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth > maxWidth ? maxWidth : screenWidth,
        ),
        child: Padding(
          padding: EdgeInsets.only(left:20.0, right: 20.0, top: 10.0, bottom: 40.0),
          child: RegisterPage(nonprofit: nonprofit),
        ),
      ),
    );
  }
}