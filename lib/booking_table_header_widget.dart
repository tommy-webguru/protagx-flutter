import 'package:flutter/material.dart';

class BookingTableHeaderWidget extends StatelessWidget {
  final bool isMobile;
  final bool isBlurred;

  const BookingTableHeaderWidget({
    super.key,
    required this.isMobile,
    this.isBlurred = false
  });

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = isMobile ? 0.0 : 10.0;
    final List<String> texts = [
      'Anzahl',
      'Beschreibung',
      'Aufbau h',
      'Abbau h',
      'Preis',
      'Summe',
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(
            left: paddingHorizontal,
            right: paddingHorizontal,
          ),
          child: _buildRow(texts, isMobile),
        ),
        SizedBox(height: 10.0),
        Container(
          width: double.infinity,
          height: 2,
          decoration: BoxDecoration(color: Color(0xFFD9D9D9)),
        ),
        SizedBox(height: 10.0),
      ],
    );
  }

  Widget _buildRow(List<String> texts, bool isMobile) {
    return isMobile ?
    Row(
      children: [
        SizedBox(width: 115.0, child: _buildCell(texts[0], TextAlign.left, false)),
        Expanded(flex: 2, child: _buildCell(texts[1], TextAlign.left, false)),
        Expanded(flex: 1, child: _buildCell(texts[4], TextAlign.right, isBlurred)),
        Expanded(flex: 1, child: _buildCell(texts[5], TextAlign.right, isBlurred)),
      ],
    )
        :
    Row(
      children: [
        SizedBox(width: 115.0, child: _buildCell(texts[0], TextAlign.left, false)),
        Expanded(flex: 2, child: _buildCell(texts[1], TextAlign.left, false)),
        // Expanded(flex: 1, child: _buildCell(texts[2], TextAlign.right)),
        // Expanded(flex: 1, child: _buildCell(texts[3], TextAlign.right)),
        Expanded(flex: 1, child: _buildCell(texts[4], TextAlign.right, isBlurred)),
        Expanded(flex: 1, child: _buildCell(texts[5], TextAlign.right, isBlurred)),
      ],
    );
  }

  Widget _buildCell(String text, TextAlign textAlign, bool isBlurred) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        softWrap: false,
        style: TextStyle(
          color: isBlurred ? const Color(0xFFFFFFFF) : const Color(0xFF13245B),
          fontSize: 16,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
