import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'svg_interactive_map.dart';

class SvgMapInteractiveMapPlaceholder extends StatefulWidget {
  final Uint8List? initialScreenshot;
  final String svg; // Wird direkt an SvgInteractiveMap weitergegeben
  final bool isMobile;
  final EventType eventType;
  final EventSize eventSize;
  final Function(String) onTap;

  const SvgMapInteractiveMapPlaceholder({
    super.key,
    this.initialScreenshot,
    required this.svg,
    required this.isMobile,
    required this.eventType,
    required this.eventSize,
    required this.onTap
  });

  @override
  SvgMapInteractiveMapPlaceholderState createState() => SvgMapInteractiveMapPlaceholderState();
}

class SvgMapInteractiveMapPlaceholderState extends State<SvgMapInteractiveMapPlaceholder> {
  bool _showPlaceholder = false;

  @override
  void initState() {
    super.initState();
    // Der Platzhalter wird angezeigt, wenn ein Screenshot vorhanden ist.
    // SvgInteractiveMap wird im Hintergrund initialisiert.
    _showPlaceholder = widget.initialScreenshot != null;
  }

  // Diese Methode wird von SvgInteractiveMap aufgerufen, wenn es bereit ist.
  void _onSvgMapReady() {
    if (mounted && _showPlaceholder) {
      setState(() {
        _showPlaceholder = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // SvgInteractiveMap wird immer im Stack sein,
        // entweder sichtbar oder unsichtbar/überdeckt.
        // Es kann seine eigene Ladeanzeige haben, falls das SVG-Laden selbst lange dauert.
        SvgInteractiveMap(
          key: ValueKey(widget.svg + widget.eventType.toString() + widget.eventSize.toString()), // Um Neuladen bei Parameteränderung zu triggern
          svg: widget.svg,
          isMobile: widget.isMobile,
          eventType: widget.eventType,
          eventSize: widget.eventSize,
          // Kein initialScreenshot mehr hier, das handelt der Wrapper
          onReady: _onSvgMapReady,
          onTap: (pathIndex) {
            widget.onTap(pathIndex);
          }, // Callback, wenn SVG fertig ist
        ),

        // Der Platzhalter (Screenshot), der das SvgInteractiveMap überdeckt,
        // solange _showPlaceholder true ist.
        if (_showPlaceholder && widget.initialScreenshot != null)
          Positioned.fill(
            child: Image.memory(
              widget.initialScreenshot!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),

        // Optional: Ein Ladeindikator im Wrapper, falls KEIN Screenshot da ist,
        // aber das SvgInteractiveMap noch nicht bereit ist (und seine eigene Ladeanzeige nicht ausreicht).
        // Dies ist seltener nötig, wenn SvgInteractiveMap selbst einen Ladeindikator hat.
        // if (_showPlaceholder && widget.initialScreenshot == null)
        //   const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}