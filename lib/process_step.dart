import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProgressStep extends StatelessWidget {
  final bool left;
  final bool right;
  final bool checked;
  final bool active;
  final String label;
  final String description;
  final Function() onClicked;

  const ProgressStep({super.key, required this.left, required this.right, required this.checked, required this.label, required this.description, required this.active, required this.onClicked});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child:
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Row(children: [
                Visibility(
                  visible: left,
                  replacement: Expanded(
                    child: Container(
                      color: checked || active ? Colors.black : Color(0xFFCCCCCC),
                      height: 5.0,
                    ),
                  ),
                  child: Expanded(child: SizedBox.shrink(),),
                ),
                Visibility(
                  visible: right,
                  replacement: Expanded(
                    child: Visibility(
                      visible: active,
                      replacement: Container(
                        color: checked ? Colors.black : Color(0xFFCCCCCC),
                        height: 5.0,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black,
                              Color(0xFFCCCCCC),
                            ],
                          ),
                        ),
                        height: 5.0,
                      ),
                    ),
                  ),
                  child: Expanded(
                    child: SizedBox.shrink(),),
                ),
              ],),
              Align(
                alignment: Alignment.center,
                child:
                SizedBox(
                  height: 28.0, // <-- Your height
                  child: TextButton(
                    onPressed: !checked ? null : () {
                      onClicked();
                    },
                    style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(checked || active ? Colors.black : Colors.white),
                        shape: WidgetStateProperty.all(CircleBorder(
                          side: BorderSide(color: checked || active ? Colors.black : Color(0xFFCCCCCC), width: 2.0),
                        ))
                    ),
                    child: checked ? Icon(CupertinoIcons.check_mark, color: Colors.white, size: 14.0) : Text(label, textAlign: TextAlign.center,
                      style: TextStyle(
                        color: checked || active ? Colors.white : Color(0xFFCCCCCC),
                        fontSize: 12,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5.0),
            child: Text(description,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,)
            ),
          ),
        ],
      ),
    );
  }

}