import 'package:flutter/material.dart';

class SimpleTextInputWidget extends StatefulWidget {
  final String label;
  final String content;
  final String placeholder;
  final String hint;
  final bool enabled;
  final bool mandatory;
  final Function(String) onChanged;

  const SimpleTextInputWidget({super.key, this.enabled = true, required this.label, required this.placeholder, required this.content, required this.onChanged, this.hint='', this.mandatory=false});

  @override
  State<SimpleTextInputWidget> createState() => _SimpleTextInputWidgetState();
}

class _SimpleTextInputWidgetState extends State<SimpleTextInputWidget> {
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
          Text(
            "${widget.label}${widget.mandatory ? " *Pflichtfeld" : ""}",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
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
          if (widget.hint.isNotEmpty)
            Text(
              widget.hint,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
    );
  }
}