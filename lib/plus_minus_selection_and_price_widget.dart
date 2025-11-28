import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PlusMinusSelectionAndPriceWidget extends StatefulWidget {
  final int id;
  final String title;
  final String description;
  final double price;
  final int min;
  final int max;
  final int counter;
  final String unit;
  final double assembly;
  final double dismantling;
  final bool disabled;
  final bool isMobile;
  final bool isBlurred;
  final Function(int, int) onChanged;

  const PlusMinusSelectionAndPriceWidget({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.min,
    required this.max,
    required this.counter,
    required this.unit,
    required this.assembly,
    required this.dismantling,
    required this.disabled,
    required this.onChanged,
    required this.isMobile,
    this.isBlurred = false
  });

  @override
  State<PlusMinusSelectionAndPriceWidget> createState() =>
      _PlusMinusSelectionAndPriceWidgetState();
}

class _PlusMinusSelectionAndPriceWidgetState
    extends State<PlusMinusSelectionAndPriceWidget> {
  int counter = 0;
  String unit = "";
  double total = 0.0;
  bool disabled = true;
  bool isBlurred = false;

  @override
  void initState() {
    super.initState();

    counter = widget.counter;
    unit = widget.unit;
    disabled = widget.disabled || widget.min == widget.max;
    isBlurred = widget.isBlurred;
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 0.0 : 10.0;

    return Container(
      padding: EdgeInsets.only(
        left: paddingHorizontal,
        right: paddingHorizontal,
      ),
      child: _buildRow(widget.isMobile),
    );
  }

  Widget _buildMinusTextPlus() {
    return Padding(padding: EdgeInsets.only(right: 10.0), child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          onPressed: disabled || counter == widget.min
              ? null
              : () async {
                  setState(() {
                    counter = counter > widget.min ? counter - 1 : widget.min;
                    widget.onChanged(widget.id, counter);
                  });
                },
          icon: Icon(
            CupertinoIcons.minus_circle,
            color: disabled || counter == widget.min
                ? Color(0xFFEFEFEF)
                : Color(0xFF13245B),
          ),
        ),
        SizedBox(width: 30.0,
          child: Text(
          "$counter",
          textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
          style: TextStyle(
            color: counter == 0 ? Color(0xFF999999) : Color(0xFF13245B),
            fontSize: 16,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
          ),
        ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          onPressed: disabled || counter == widget.max
              ? null
              : () async {
                  setState(() {
                    counter = counter < widget.max ? counter + 1 : widget.max;
                    widget.onChanged(widget.id, counter);
                  });
                },
          icon: Icon(
            CupertinoIcons.add_circled,
            color: disabled || counter == widget.max
                ? Color(0xFFEFEFEF)
                : Color(0xFF13245B),
          ),
        ),
      ],
    ));
  }

  Widget _buildTextSpan(String title, String description) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: "$title ",
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: description,
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(String text, TextAlign textAlign, bool isBlurred) {
    String displayText = text;

    if (isBlurred) {
      final RegExp numericRegex = RegExp(r'[0-9\,\.]');
      displayText = text.replaceAllMapped(numericRegex, (match) {
        return '•';
      });
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        displayText,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        softWrap: false,
        style: TextStyle(
          color: isBlurred ? const Color(0xFFFFFFFF) : const Color(0xFF13245B),
          fontSize: 16,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildCellTextWrap(String text, TextAlign textAlign) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        textAlign: textAlign,
        style: TextStyle(
          color: Color(0xFF13245B),
          fontSize: 16,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildRow(bool isMobile) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    return isMobile
        ? Row(
      crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMinusTextPlus(),
              Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildTextSpan(widget.title, ""),
                      ),
                      Expanded(
                        flex: 1,
                        child: _buildCell(euroFormatter.format(widget.price), TextAlign.right, isBlurred),
                      ),
                      Expanded(
                        flex: 1,
                        child: _buildCell(euroFormatter.format(widget.price * counter),
                          TextAlign.right, isBlurred
                        ),
                      ),
                    ],
                  ),
                    _buildCellTextWrap(
                      "${widget.description}${getTextUnit(unit)}${getTextAssembly(widget.assembly)}${getTextDismantling(widget.dismantling)}",
                      TextAlign.left,
                    )
                ],
              ),
              )
            ],
          )
        : Row(
      crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMinusTextPlus(),
              Expanded(
                flex: 2,
                child: _buildTextSpan(widget.title, "${widget.description}${getTextUnit(unit)}${getTextAssembly(widget.assembly)}${getTextDismantling(widget.dismantling)}"),
              ),
              // Expanded(
              //   flex: 1,
              //   child: _buildCell(getTextAssembly(widget.assembly, isMobile), TextAlign.right),
              // ),
              // Expanded(
              //   flex: 1,
              //   child: _buildCell(getTextDismantling(widget.dismantling, isMobile), TextAlign.right),
              // ),
              Expanded(
                flex: 1,
                child: _buildCell(euroFormatter.format(widget.price), TextAlign.right, isBlurred),
              ),
              Expanded(
                flex: 1,
                child: _buildCell(euroFormatter.format(widget.price * counter), TextAlign.right, isBlurred),
              ),
            ],
          );
  }

  String getTextUnit(String value) {
    if (value.isNotEmpty) {
        return ", Einheit ($value)";
    }
    return "";
  }

  String getTextAssembly(double value) {
    if (value > 0) {
      return ""; //return ", Aufbau (h): $value";
    }
    return "";
  }

  String getTextDismantling(double value) {
    if (value > 0) {
      return ""; //return ", Abbau (h): $value";
    }
    return "";
  }
}
