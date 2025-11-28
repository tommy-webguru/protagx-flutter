import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'draft.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'scenario.dart';
import 'services/product_service.dart';
import 'store.dart';

class SubMenuEventRow extends StatefulWidget {
  final EventType eventType;
  final bool isMobile;

  const SubMenuEventRow({super.key, required this.isMobile, required this.eventType});

  @override
  State<SubMenuEventRow> createState() => SubMenuEventRowState();
}

class SubMenuEventRowState extends State<SubMenuEventRow> {
  bool _activeMarket = false;
  bool _activeCulture = false;
  bool _activeInfo = false;

  @override
  void initState() {
    super.initState();

    switch(widget.eventType) {
      case EventType.market:
        _activeMarket = true;
        break;
      case EventType.culture:
        _activeCulture = true;
        break;
      case EventType.info:
        _activeInfo = true;
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<Store, Draft>(
      builder: (context, store, draft, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return widget.isMobile
                ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welche Veranstaltungsart planst Du?',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: Color(0xFF191919),
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Bitte wähle mindestes eine Option.',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: Color(0xFF191919),
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 20), // optional spacing
                    Row(
                      spacing: 10.0,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _customButton(store, draft, 'Markt', 'market', _activeMarket),
                        _customButton(store, draft, widget.isMobile ? 'Info' : 'Infoveranstaltung', 'info', _activeInfo),
                        _customButton(store, draft, widget.isMobile ? 'Kultur' : 'Kulturveranstaltung', 'culture', _activeCulture)
                      ]),
            ]
                )
                : Column(
              spacing: 10.0,
                  crossAxisAlignment:
                      CrossAxisAlignment.center, // Center vertically
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Just a Text, no need for nested Row
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                Expanded(child: Text(
                    'Welche Veranstaltungsart planst Du? Bitte wähle mindestes eine Option.',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: Color(0xFF191919),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              ],),
                    ),
                    // Right side with buttons and spacing
                    Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      spacing: 10.0,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _customButton(store, draft, 'Markt', 'market', _activeMarket),
                        _customButton(store, draft, widget.isMobile ? 'Info' : 'Infoveranstaltung', 'info', _activeInfo),
                        _customButton(store, draft, widget.isMobile ? 'Kultur' : 'Kulturveranstaltung', 'culture', _activeCulture)
                      ]
                    ),
                    )
                  ],
                );
          },
        );
      },
    );
  }

  Color _textColor(bool isActive) {
    return isActive ? Color(0xFF0E4C38) : Color(0xFF333333);
  }

  void _handleClick(BuildContext context, Store store, Draft draft, String label) {
    switch (label) {
      case "market":
        draft.updateEventType(EventType.market);
        updateCachedProducts(store, draft);
        setState(() {
          _activeCulture = false;
          _activeInfo = false;
          _activeMarket = true;
        });
        break;
      case "info":
        draft.updateEventType(EventType.info);
        updateCachedProducts(store, draft);
        setState(() {
          _activeCulture = false;
          _activeInfo = true;
          _activeMarket = false;
        });
        break;
      case "culture":
        draft.updateEventType(EventType.culture);
        updateCachedProducts(store, draft);
        setState(() {
          _activeCulture = true;
          _activeInfo = false;
          _activeMarket = false;
        });
        break;
    }
  }

  ButtonStyle _buttonStyle(bool isActive) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFFFFFFF),
      foregroundColor: Color(0xFF666666),
      side: const BorderSide(color: Color(0xFF666666), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 12.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(120, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleSelected = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFB5D4B7),
      foregroundColor: Color(0xFFB5D4B7),
      side: const BorderSide(color: Color(0xFF357A5D), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 12.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(120, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    return isActive ? buttonStyleSelected : buttonStyle;
  }

  Widget _customButton(Store store, Draft draft, String label, String identifier, bool isActive) {
    return Flexible(
      fit: FlexFit.loose,
      child: ElevatedButton(
          style: _buttonStyle(isActive),
          onPressed: () => _handleClick(context, store, draft, identifier),
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: _textColor(isActive),
              fontSize: 20,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),
      ),
    );
  }

  Future<void> updateCachedProducts(Store store, Draft draft) async {
    EventType eventType = draft.eventType;
    EventSize eventSize = draft.eventSize;
    Scenario scenario = store.getEventCategoryByEventTypeAndEventSize(
      eventType,
      eventSize,
    );

    print("############ update products by scenario id ${scenario.id}");
    if (scenario.id > 0) {
      await ProductService(scenario: scenario).fetchData();
    }
  }
}
