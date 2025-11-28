import 'package:flutter/material.dart';

import 'market_type.dart';

class MarketTypeDropDownWidget extends StatefulWidget {
  final MarketType marketType;
  final bool checked;
  final Function(MarketType) onChanged;

  const MarketTypeDropDownWidget({super.key, required this.marketType, required this.onChanged, required this.checked});

  @override
  State<MarketTypeDropDownWidget> createState() => MarketTypeDropDownWidgetState();
}

class MarketTypeDropDownWidgetState extends State<MarketTypeDropDownWidget> {
  bool checked = false;

  @override
  void initState() {
    super.initState();

    checked = widget.checked || widget.marketType != MarketType.none;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: checked || widget.marketType != MarketType.none,
              onChanged: (newValue) {
                if (newValue != null) {
                  widget.onChanged(newValue ? widget.marketType : MarketType.none);
                  setState(() {
                    checked = newValue;
                  });
                }
              },
              checkColor: Colors.black,
              activeColor: Colors.white,
              shape: CircleBorder(),
            ),
            SizedBox(width: 5.0),
            Flexible(
              fit: FlexFit.tight,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<MarketType>(
                  padding: EdgeInsets.only(left: 5.0),
                  focusColor: Colors.transparent,
                  value: widget.marketType,
                  items: getMarketTypeNames().map((marketType, description) {
                    return MapEntry(
                        marketType,
                        DropdownMenuItem<MarketType>(
                          value: marketType,
                          child: Text(description,
                            style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w400,
                          )
                          ),
                        )
                    );
                  }).values.toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      widget.onChanged(newValue);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        Visibility(
            visible: widget.marketType == MarketType.none,
            child: Text(
              'Dieses Feld muss ausgefüllt werden.',
              style: TextStyle(
                color: Color(0xFFE40422),
                fontSize: 14,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
                height: 0,
              ),
            )),
        SizedBox(height: 10.0,),
      ],);
  }

  Map<MarketType, String> getMarketTypeNames() {
    return {
      for (final type in MarketType.values)
        type: type == MarketType.none ? 'Marktart wählen' : type.name
    };
  }
}