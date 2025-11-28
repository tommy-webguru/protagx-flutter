import 'package:flutter/material.dart';

import 'market_type.dart';

class MarketTypeSummaryWidget extends StatelessWidget{
  final MarketType marketType;
  final bool isMobile;

  const MarketTypeSummaryWidget({super.key, required this.marketType, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return isMobile ?
    Row(
      spacing: 10.0,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Marktart:',
          style: TextStyle(
            color: Color(0xFF13245B),
            fontSize: 20,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          getLabel(marketType),
          style: TextStyle(
            color: Color(0xFF13245B),
            fontSize: 20,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
          ),
        ),
      ],)
    :
    Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Marktart',
          style: TextStyle(
            color: Color(0xFF13245B),
            fontSize: 20,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          getLabel(marketType),
          style: TextStyle(
            color: Color(0xFF13245B),
            fontSize: 20,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
          ),
        ),
      ],);
  }
  
  String getLabel(MarketType marketType) {
    if (marketType == MarketType.none) {
      return "Kein passender Eintrag vorhanden.";
    }
    
    return marketType.name;
  }
}