import 'package:flutter/material.dart';

class MultilineTextBoxWidget extends StatefulWidget {
  final String label;
  final String content;
  final String placeholder;
  final Function(String) onChanged;

  const MultilineTextBoxWidget({super.key, required this.label, required this.placeholder, required this.content, required this.onChanged});

  @override
  State<MultilineTextBoxWidget> createState() => _MultilineTextBoxWidgetState();
}

class _MultilineTextBoxWidgetState extends State<MultilineTextBoxWidget> {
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
          Text(
            widget.label,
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
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: 45.0,
                maxHeight: 75.0,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: TextField(
                  controller: textEditingController,
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  decoration: InputDecoration.collapsed(hintText: widget.placeholder),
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