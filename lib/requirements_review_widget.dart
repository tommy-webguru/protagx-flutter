import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RequirementsReviewWidget extends StatelessWidget {
  final String label;
  final String labelYes;
  final String labelNo;
  final bool accepted;
  final Function() onClicked;

  const RequirementsReviewWidget({super.key, required this.label, required this.labelYes, required this.labelNo, required this.accepted, required this.onClicked});

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
                  color: Colors.grey,
                  width: 1,
                ))),
        child:         InkWell(
          onTap: accepted ? null : () async {
            onClicked();
          },
          child: Row(
              children: [
                Flexible(
                  fit: FlexFit.tight,
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                Align(alignment: Alignment.centerRight, child:
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (accepted) ? labelYes: labelNo,
                      style: TextStyle(
                        color: (accepted) ? Color(0xFF357A5D) : Color(0xFFE40422),
                        fontSize: 18,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(width: 10.0),
                    Icon(
                      (accepted) ? Icons.check : CupertinoIcons.hand_point_left,
                      color: (accepted) ? Color(0xFF357A5D) : Color(0xFFE40422),
                      size: 40.0,
                    )
                  ],),
                ),
              ]
          ),
        )
    );
  }
}
