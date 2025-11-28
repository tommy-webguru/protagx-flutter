import 'package:flutter/material.dart';

import 'character_counter_text_field.dart';

class MultilineTextInputWidget extends StatefulWidget {
  final String title;
  final String subtitle;
  final String label;
  final String content;
  final String placeholder;
  final Function(String) onChanged;

  const MultilineTextInputWidget({super.key, required this.title, required this.subtitle, required this.label, required this.placeholder, required this.content, required this.onChanged});

  @override
  State<MultilineTextInputWidget> createState() => _MultilineTextInputWidgetState();
}

class _MultilineTextInputWidgetState extends State<MultilineTextInputWidget> {
  final textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();

    textEditingController.text = widget.content;
  }

  @override
  void dispose() {
    textEditingController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      alignment: Alignment.topLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "${widget.title} ",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: widget.subtitle,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            widget.label,
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),
          Container(
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                side: BorderSide(width: 1, color: Color(0xFF666666)),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            padding: EdgeInsets.all(7.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: 45.0,
                maxHeight: 150.0,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: CharacterCountTextField(
                  textEditingController: textEditingController,
                  //keyboardType: TextInputType.multiline,
                  //maxLines: null,
                  placeholder: widget.placeholder,
                  //decoration: InputDecoration.collapsed(hintText: widget.placeholder),
                  onChanged: (newValue) async {
                    widget.onChanged(newValue);
                  },
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}