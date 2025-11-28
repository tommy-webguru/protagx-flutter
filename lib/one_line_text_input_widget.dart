import 'package:flutter/material.dart';

class OneLineTextInputWidget extends StatefulWidget {
  final String title;
  final String content;
  final String placeholder;
  final bool enabled;
  final Function(String) onChanged;

  const OneLineTextInputWidget({super.key, this.title = '', this.enabled = true, required this.placeholder, required this.content, required this.onChanged});

  @override
  State<OneLineTextInputWidget> createState() => OneLineTextInputWidgetState();
}

class OneLineTextInputWidgetState extends State<OneLineTextInputWidget> {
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
      padding: const EdgeInsets.only(bottom: 10.0),
      alignment: Alignment.topLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.title.isNotEmpty)
            Text(
              widget.title,
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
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
            child: TextField(
              enabled: widget.enabled,
              controller: textEditingController,
              keyboardType: TextInputType.multiline,
              maxLines: null,
              decoration: InputDecoration.collapsed(hintText: widget.placeholder),
              style: TextStyle(
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
                fontSize: 16,
                color: Colors.black,
              ),
              onChanged: (newValue) async {
                widget.onChanged(newValue);
              },
            ),
          ),

        ],
      ),
    );
  }
}