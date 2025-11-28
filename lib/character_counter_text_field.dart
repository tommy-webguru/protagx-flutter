import 'package:flutter/material.dart';

class CharacterCountTextField extends StatefulWidget {
  final TextEditingController textEditingController;
  final String placeholder;
  final void Function(String) onChanged;

  const CharacterCountTextField({
    super.key,
    required this.textEditingController,
    required this.placeholder,
    required this.onChanged,
  });

  @override
  State<CharacterCountTextField> createState() => _CharacterCountTextFieldState();
}

class _CharacterCountTextFieldState extends State<CharacterCountTextField> {
  static const int maxLength = 3000;
  int currentLength = 0;

  @override
  void initState() {
    super.initState();
    widget.textEditingController.addListener(_updateLength);
    _updateLength(); // Initial update
  }

  void _updateLength() {
    setState(() {
      currentLength = widget.textEditingController.text.length;
    });
  }

  @override
  void dispose() {
    widget.textEditingController.removeListener(_updateLength);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = maxLength - currentLength;
    final counterColor = remaining < 0 ? Color(0xFFE40422) : Color(0xFF666666);

    return Stack(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 45.0,
            maxHeight: 150.0, // higher for multiple lines
          ),
          child: TextField(
            controller: widget.textEditingController,
            keyboardType: TextInputType.multiline,
            maxLines: null,
            // decoration: InputDecoration(
            //   hintText: widget.placeholder,
            //   border: InputBorder.none,
            //   contentPadding: const EdgeInsets.only(bottom: 24, left: 8, right: 8, top: 8),
            // ),
            decoration: InputDecoration.collapsed(hintText: widget.placeholder),
            style: TextStyle(
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
              fontSize: 16,
              color: Colors.black,
            ),
            onChanged: widget.onChanged,
          ),
        ),
        Positioned(
          bottom: 4,
          right: 8,
          child: Text(
            currentLength.toString(),
            style: TextStyle(
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
              fontSize: 16,
              color: counterColor,
            ),
          ),
        ),
      ],
    );
  }
}