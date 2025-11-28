import 'package:flutter/material.dart';

class OrgFormDropDownWidget extends StatelessWidget {
  final bool nonprofit;
  final int orgFormType;
  final   Map<int, String> orgFormTypes;
  final Function(int) onChanged;

  const OrgFormDropDownWidget({super.key, required this.nonprofit, required this.orgFormType, required this. orgFormTypes, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: nonprofit || orgFormType > 0,
              onChanged: (newValue) {
                if (newValue != null) {
                  onChanged(newValue ? orgFormType : 0);
                }
              },
              checkColor: Colors.black,
              activeColor: Colors.white,
              shape: CircleBorder(),
            ),
            SizedBox(width: 5.0),
            Flexible(
              fit: FlexFit.tight,
              child:
              DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  padding: EdgeInsets.only(left: 5.0),
                  focusColor: Colors.transparent,
                  value: orgFormType,
                  items: orgFormTypes.map((index, description) {
                    return MapEntry(
                        index,
                        DropdownMenuItem<int>(
                          value: index,
                          child: Text(description,
                              style: TextStyle(
                                fontSize: 20,
                                fontFamily: 'Berlin Type',
                                fontWeight: FontWeight.w400,
                              )
                          ),
                        ));
                  }).values.toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      onChanged(newValue);
                    }
                  },
                ),
              ),
            ),
          ],),
        Text(
          'Diese Angabe wird überprüft. '
              'Sollten Deine Angaben nicht mit der Prüfung übereinstimmen, fallen die Preise zurück auf den originalen Ursprungspreis.',
          style: TextStyle(
            color: Color(0xFFE40422),
            fontSize: 14,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 10.0,),
      ],);
  }
}
