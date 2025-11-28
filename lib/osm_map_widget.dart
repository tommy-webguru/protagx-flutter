import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'universal_tile_provider.dart';

class OsmMapWidget extends StatefulWidget {
  final List<MapEntry<LatLng, String>> locations;
  final void Function(LatLng) onMarkerTap;

  const OsmMapWidget({
    super.key,
    required this.locations,
    required this.onMarkerTap,
  });

  @override
  State<OsmMapWidget> createState() => _OsmMapWidgetState();
}

class _OsmMapWidgetState extends State<OsmMapWidget> with TickerProviderStateMixin {
  Key _mapKey = UniqueKey();
  final _mapController = MapController();
  late Future<TileProvider> _tileProviderFuture;
  late final List<Marker> _markers;

  // 1. AnimationController als Instanzvariable deklarieren
  AnimationController? _animationController; // Nullable machen, da er erst in _moveFirstMarkerIntoView erstellt wird
  Animation<LatLng>? _mapAnimation;

  @override
  void initState() {
    super.initState();

    _markers = widget.locations.map((entry) {
      return Marker(
        width: 80,
        height: 80,
        point: entry.key,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => widget.onMarkerTap(entry.key),
            child: const Icon(
              Icons.location_on,
              size: 80,
              color: Colors.red,
            ),
          ),
        ),
      );
    }).toList();

    _tileProviderFuture = UniversalTileProvider.create('tileCacheBox');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndReloadIfEmpty();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _moveFirstMarkerIntoView();
        });
      });
    });
  }

  void _checkAndReloadIfEmpty() async {
    await Future.delayed(const Duration(seconds: 2)); // warten auf ersten Render

    final camera = _mapController.camera;
    final center = camera.center;
    final zoom = camera.zoom;

    final hasValidZoom = zoom > 2.0; // Zoom 0.0 deutet oft auf Fehler hin
    final hasValidCenter = !(center.latitude == 0.0 && center.longitude == 0.0);
    final hasMarkers = _markers.isNotEmpty; // du musst Marker im State haben
    final needReload = !(hasValidZoom && hasValidCenter && hasMarkers);

    if (needReload) {
      setState(() {
        _mapKey = UniqueKey(); // erzwingt komplettes Rebuild der FlutterMap
      });
    }
  }

  void _moveFirstMarkerIntoView() async {
    if (widget.locations.isEmpty) return;

    final zoom = 16.0;
    final firstLatLng = widget.locations.first.key;
    final camera = _mapController.camera;

    await Future.delayed(const Duration(milliseconds: 500));

    final from = _mapController.camera.center;
    final toPoint = camera.projectAtZoom(firstLatLng, zoom);
    final adjustedToPoint = toPoint.translate(0, 0);
    final adjustedTo = camera.unprojectAtZoom(adjustedToPoint, zoom);

    // 1. Alten Controller sicher disposen und Listener entfernen
    if (_animationController != null) {
      _animationController!.removeListener(_onAnimationTick); // Explizit Listener entfernen
      _animationController!.removeStatusListener(_onAnimationStatusChanged); // Explizit Listener entfernen
      _animationController!.dispose();
      _animationController = null; // Auf null setzen, um sicherzustellen, dass er nicht wiederverwendet wird
    }

    // 2. Neuen Controller erstellen
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Animation erstellen und speichern
    _mapAnimation = LatLngTween(
      begin: from,
      end: adjustedTo,
    ).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOutCubic,
    ));

    // 3. Neue Listener hinzufügen
    _animationController!.addListener(_onAnimationTick);
    _animationController!.addStatusListener(_onAnimationStatusChanged);

    _animationController!.forward();
  }

  // Listener-Methoden als Teil der Klasse
  void _onAnimationTick() {
    // Wenn der Controller null ist, wurde er bereits disposed und auf null gesetzt.
    if (_animationController == null || _mapAnimation == null) return;

    // Da der Listener entfernt wird, bevor der Controller disposed wird,
    // sollte diese Prüfung in den meisten Fällen ausreichen.
    // Die AnimationController-Implementierung wirft selbst Fehler, wenn man
    // versucht, auf einen disposed Controller zuzugreifen (z.B. .value).
    // Das Wichtigste ist, dass wir nicht .dispose() mehrfach aufrufen.
    try {
      // Die aktuelle Zoom-Variable muss hier verfügbar sein.
      // Ggf. als Instanzvariable speichern, wenn sie sich nicht ändert,
      // oder aus _mapController.camera.zoom holen, wenn das passt.
      final currentZoom = _mapController.camera.zoom; // Beispiel
      _mapController.move(_mapAnimation!.value, currentZoom);
    } catch (e) {
      // Fängt Fehler ab, falls doch versucht wird, auf einen disposed Controller zuzugreifen.
      // Dies ist eine zusätzliche Sicherheitsebene.
      print("Error in _onAnimationTick (likely accessing disposed controller): $e");
    }
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
      // Wichtig: Nur disposen und auf null setzen, wenn es noch einen Controller gibt.
      // Der Aufruf von _moveFirstMarkerIntoView könnte diesen Controller bereits
      // disposed und auf null gesetzt haben.
      if (_animationController != null) {
        _animationController!.removeListener(_onAnimationTick); // Aufräumen
        _animationController!.removeStatusListener(_onAnimationStatusChanged); // Sich selbst entfernen
        _animationController!.dispose();
        _animationController = null; // Sehr wichtig, um doppelten Dispose zu verhindern!
      }
    }
  }

  @override
  void dispose() {
    // Den Controller sicher disposen, falls er noch existiert und nicht bereits
    // durch den StatusListener oder einen erneuten Aufruf von _moveFirstMarkerIntoView disposed wurde.
    if (_animationController != null) {
      _animationController!.removeListener(_onAnimationTick);
      _animationController!.removeStatusListener(_onAnimationStatusChanged);
      _animationController!.dispose();
      _animationController = null; // Sicherstellen, dass er als disposed markiert ist
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TileProvider>(
        future: _tileProviderFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return FlutterMap(
            key: _mapKey,
            mapController: _mapController,
            options: MapOptions(
              onMapReady: () {
                _checkAndReloadIfEmpty(); // one-time reload if necessary
              },
              initialCenter: widget.locations.isNotEmpty
                  ? widget.locations.first.key
                  : LatLng(0, 0),
              initialZoom: 16,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                tileProvider: snapshot.data!,
                userAgentPackageName: 'com.example.webmap',
              ),
              MarkerLayer(
                markers: _markers
              ),
            ],
          );
        },
      );
  }
}

class LatLngTween extends Tween<LatLng> {
  LatLngTween({required LatLng begin, required LatLng end})
      : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) {
    return LatLng(
      begin!.latitude + (end!.latitude - begin!.latitude) * t,
      begin!.longitude + (end!.longitude - begin!.longitude) * t,
    );
  }
}