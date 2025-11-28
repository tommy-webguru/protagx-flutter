import 'dart:math';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:provider/provider.dart';
import 'package:xml/xml.dart';

import 'event_size.dart';
import 'event_type.dart';
import 'filled_path_painter.dart';
import 'order.dart';
import 'product.dart';
import 'region.dart';
import 'selection_provider.dart';
import 'svg_path_data.dart';
import 'svg_path_painter.dart';
import 'svg_picture_path.dart';

class SvgInteractiveMap extends StatefulWidget {
  final String svg;
  final bool isMobile;
  final EventType eventType;
  final EventSize eventSize;
  final Function(String) onTap;
  final VoidCallback? onReady;

  const SvgInteractiveMap({
    super.key,
    required this.eventType,
    required this.eventSize,
    required this.isMobile,
    required this.svg,
    required this.onTap,
    this.onReady,
  });

  @override
  State<SvgInteractiveMap> createState() => SvgInteractiveMapState();
}

class SvgInteractiveMapState extends State<SvgInteractiveMap>
    with TickerProviderStateMixin {
  final GlobalKey _globalKey = GlobalKey();
  String _selection = "";
  double scale = 1.0;
  TransformationController transformationController =
      TransformationController();
  double width = 1193.1;
  double height = 482.89;
  List<Widget> _svgGroups = [];
  List<Region> regions = [];
  String _svg = "";
  final Map<String, bool> _pathIndexSelection= {};
  late Size size;
  late AnimationController animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  int selectedPathIndex = -1;
  SelectionProvider? _selectionProviderInstance;
  late Future<List<SvgPathData>> _processedSvgDataFuture;

  @override
  void initState() {
    super.initState();

    _svg = widget.svg;

    switch (widget.eventType) {
      case EventType.market:
        switch (widget.eventSize) {
          case EventSize.small:
            _selection = "scenario_market_small";
            break;
          case EventSize.medium:
            _selection = "scenario_market_medium";
            break;
          case EventSize.large:
            _selection = "scenario_market_large";
            break;
          default:
            break;
        }
        break;
      case EventType.culture:
        switch (widget.eventSize) {
          case EventSize.small:
            _selection = "scenario_culture_small";
            break;
          case EventSize.medium:
            _selection = "scenario_culture_medium";
            break;
          case EventSize.large:
            _selection = "scenario_culture_large";
            break;
          default:
            break;
        }
        break;
      case EventType.info:
        switch (widget.eventSize) {
          case EventSize.small:
            _selection = "scenario_info_small";
            break;
          case EventSize.medium:
            _selection = "scenario_info_medium";
            break;
          case EventSize.large:
            _selection = "scenario_info_large";
            break;
          default:
            break;
        }
        break;
      default:
        break;
    }

    final zoomFactor = widget.isMobile ? 4.0 : 8.0;
    final xTranslate = widget.isMobile ? 1400.0 : 2800.0;
    final yTranslate = widget.isMobile ? 650.0 : 1300.0;

    transformationController.value.setEntry(0, 0, zoomFactor);
    transformationController.value.setEntry(1, 1, zoomFactor);
    transformationController.value.setEntry(2, 2, zoomFactor);
    transformationController.value.setEntry(0, 3, -xTranslate);
    transformationController.value.setEntry(1, 3, -yTranslate);

    /// center mid point of all regions inside interactive viewer
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      setState(() {
        Size size = getSizeOfWidget();
        final dx = size.width / 2.0;
        final dy = size.height / 2.0;

        // todo
        if (regions.isNotEmpty) {
          List<Offset> offsets = [];

          for (Region region in regions) {
            Path path = parseSvgPathData(region.path);
            Offset offset = path.getBounds().center;
            offsets.add(offset);
          }

          Offset offset = getMidPoint(offsets);

          transformationController.value.translate(
            -(offset.dx - dx),
            -(offset.dy - dy),
          );
        }
      });
    });

    animationController.addListener(_animationTick);

    _processedSvgDataFuture = _loadAndProcessSvg()
        .then((value) {
          widget.onReady?.call(); // SVG ist fertig, informiere den Wrapper
          return value;
        })
        .catchError((error, stacktrace) {
          widget.onReady
              ?.call(); // Auch im Fehlerfall, damit der Wrapper den Screenshot ausblendet
          throw error; // Fehler weiterwerfen für den FutureBuilder
        });
  }

  Future<List<SvgPathData>> _loadAndProcessSvg() async {
    Order order = context.read<Order>();
    List<Widget> svgGroups = await extractSvgGroups(_svg, _selection);

    _svgGroups = svgGroups;

    List<SvgPathData> svgPaths = await extractPathsFromWidgets(svgGroups);

    Map<int, int> mapProductCounter = {};

    for(var item in svgPaths) {
      Product product = order.getProduct(item.pathIndex);
      int sku = product.sku;
      int counter = product.counter;
      if (sku > 0) {
        mapProductCounter[sku] = counter;
      }
    }

    for(var item in svgPaths) {
      _pathIndexSelection[item.pathIndex] = false;
    }

    mapProductCounter.forEach((sku, counter) {
      int selectedCounter = counter;

      _pathIndexSelection.forEach((pathIndex, selected) {
        if (selectedCounter > 0) {
          String skuPattern = "";
          var tokens = pathIndex.split("-");

          if (tokens.length > 2) {
            skuPattern = tokens[1];
          }

          skuPattern = skuPattern.replaceAll(RegExp(r'[^0-9]'), '');

          if (sku.toString().startsWith(skuPattern)) {
            _pathIndexSelection[pathIndex] = true;
            selectedCounter--;
          }
        }
      });
    });

    return svgPaths;
  }

  Future<List<SvgPathData>> extractPathsFromWidgets(
    List<Widget> widgets,
  ) async {
    return widgets
        .whereType<SvgPicturePath>()
        .map((w) => w.getSvgPathData())
        .toList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final order = context.watch<Order>();

    Map<int, int> mapProductCounter = {};

    _pathIndexSelection.forEach((key, value) {
      Product product = order.getProduct(key);
      int sku = product.sku;
      int counter = product.counter;

      if (sku > 0) {
        mapProductCounter[sku] = counter;
      }
    });

    _pathIndexSelection.forEach((key, value) {
      _pathIndexSelection[key] = false;
    });

    mapProductCounter.forEach((sku, counter) {
      int selectedCounter = counter;

      _pathIndexSelection.forEach((pathIndex, selected) {
        if (selectedCounter > 0) {
          String skuPattern = "";
          var tokens = pathIndex.split("-");

          if (tokens.length > 2) {
            skuPattern = tokens[1];
          }

          skuPattern = skuPattern.replaceAll(RegExp(r'[^0-9]'), '');

          if (sku.toString().startsWith(skuPattern)) {
            _pathIndexSelection[pathIndex] = true;
            selectedCounter--;
          }
        }
      });
    });

    _selectionProviderInstance?.updateSelections(_pathIndexSelection);
  }

  @override
  void didUpdateWidget(covariant SvgInteractiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    bool needsReprocessing = false;

    if (oldWidget.eventSize != widget.eventSize ||
        oldWidget.eventType != widget.eventType) {
      // trigger animation or update
      setState(() {
        switch (widget.eventType) {
          case EventType.market:
            switch (widget.eventSize) {
              case EventSize.small:
                _selection = "scenario_market_small";
                break;
              case EventSize.medium:
                _selection = "scenario_market_medium";
                break;
              case EventSize.large:
                _selection = "scenario_market_large";
                break;
              default:
                break;
            }
            break;
          case EventType.culture:
            switch (widget.eventSize) {
              case EventSize.small:
                _selection = "scenario_culture_small";
                break;
              case EventSize.medium:
                _selection = "scenario_culture_medium";
                break;
              case EventSize.large:
                _selection = "scenario_culture_large";
                break;
              default:
                break;
            }
            break;
          case EventType.info:
            switch (widget.eventSize) {
              case EventSize.small:
                _selection = "scenario_info_small";
                break;
              case EventSize.medium:
                _selection = "scenario_info_medium";
                break;
              case EventSize.large:
                _selection = "scenario_info_large";
                break;
              default:
                break;
            }
            break;
          default:
            break;
        }
      });
      needsReprocessing = true;
    }

    if (needsReprocessing) {
      _processedSvgDataFuture = _loadAndProcessSvg()
          .then((value) {
            widget.onReady?.call();
            return value;
          })
          .catchError((error, stacktrace) {
            widget.onReady?.call();
            throw error;
          });
    }
  }

  @override
  void dispose() {
    transformationController.dispose();
    animationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          size = constraints.biggest;
          return Stack(
            key: _globalKey,
            children: [
              FutureBuilder<List<SvgPathData>>(
                future: _processedSvgDataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done &&
                      snapshot.hasData) {
                    return InteractiveViewer(
                      transformationController: transformationController,
                      constrained: false,
                      maxScale: 16.0,
                      minScale: 8.0,
                      child: MultiProvider(
                        providers: [
                          ChangeNotifierProvider<SelectionProvider>(
                            create: (_) {
                              _selectionProviderInstance = SelectionProvider(_pathIndexSelection);
                              return _selectionProviderInstance!;
                            }
                          ),
                        ],
                        builder: (context, child) {
                          return GestureDetector(
                            onTapDown: (details) {
                              RenderBox box =
                                  context.findRenderObject() as RenderBox;
                              Offset localOffset = box.globalToLocal(
                                details.globalPosition,
                              );
                              handleTap(
                                localOffset,
                                snapshot.data!,
                                context.read<SelectionProvider>(),
                              );
                            },
                            behavior: HitTestBehavior.translucent,
                            child: Stack(children: _svgGroups),
                          );
                        },
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Error loading SVG"));
                  } else {
                    return Center(child: CircularProgressIndicator());
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void handleTap(
    Offset tapPosition,
    List<SvgPathData> paths,
    SelectionProvider provider,
  ) {
    for (int i = 0; i < paths.length; i++) {
      if (paths[i].path.contains(tapPosition)) {
        // setState(() {
        //   selectedPathIndex = i;
        // });
        // provider.setSelection(paths[i].pathIndex, !provider.isSelected(paths[i].pathIndex));
        widget.onTap(paths[i].pathIndex);
        print("Tapped on path in group ${paths[i].pathIndex} at index $i");
        return;
      }
    }
    // Wenn kein Pfad getroffen wurde
    setState(() {
      selectedPathIndex = -1;
    });
    print("Tapped on empty area.");
  }

  Size getSizeOfWidget() {
    RenderBox? renderBox =
        _globalKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      return renderBox.size;
    }
    return const Size(0, 0);
  }

  Offset getMidPoint(List<Offset> points) {
    double sumX = 0;
    double sumY = 0;
    int n = points.length;

    for (Offset point in points) {
      sumX += point.dx;
      sumY += point.dy;
    }

    double midX = sumX / n;
    double midY = sumY / n;

    return Offset(midX, midY);
  }

  /// https://stackoverflow.com/questions/74478910/zooming-in-at-the-center-of-interactiveviewer-using-matrix4-transformation
  /// https://stackoverflow.com/questions/74968026/compositedtransformfollower-how-to-transform-container-but-not-decoration-borde
  /// https://gist.github.com/pskink/d1f591eca19359c09d38bf8cc35df4ca
  Matrix4 composeMatrixFromOffsets({
    double scale = 1,
    double rotation = 0,
    Offset translate = Offset.zero,
    Offset anchor = Offset.zero,
  }) {
    final double c = cos(rotation) * scale;
    final double s = sin(rotation) * scale;
    final double dx = translate.dx - c * anchor.dx + s * anchor.dy;
    final double dy = translate.dy - s * anchor.dx - c * anchor.dy;
    return Matrix4(c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, dx, dy, 0, 1);
  }

  /// use dart:ui FontVariation lerp static method
  void _animationTick() {
    final center = size.center(Offset.zero);
    final anchor = transformationController.toScene(center);
    transformationController.value = composeMatrixFromOffsets(
      scale: lerpDouble(1, 2, animationController.value)!,
      anchor: anchor,
      translate: center,
    );
  }

  List<Widget> svgStack(BuildContext context, List<SvgPathData> paths) {
    final List<Widget> regionsFromSvg = [];

    for (var widget in _svgGroups) {
      regionsFromSvg.add(widget);
    }

    if (regionsFromSvg.isNotEmpty) {
      Widget widget = regionsFromSvg.elementAt(regionsFromSvg.length - 1);

      regionsFromSvg.removeLast();

      regionsFromSvg.add(
        Positioned.fill(
          child: CustomPaint(
            painter: SvgPathPainter(
              paths: paths.map((p) => p.path).toList(),
              onPathTap: (int index) {
                setState(() {
                  selectedPathIndex = index;
                });
              },
              selectedPathIndex: selectedPathIndex,
            ),
          ),
        ),
      );

      regionsFromSvg.add(widget);
    }

    return regionsFromSvg;
  }

  XmlElement? findLayerById(Iterable<XmlElement> groupElements, String id) {
    for (final e in groupElements) {
      if (e.getAttribute('id') == id) return e;
    }
    return null;
  }

  String? extractFillFromStyle(String? style) {
    if (style == null || style.isEmpty) return null;

    final parts = style.split(';');
    for (final part in parts) {
      final keyValue = part.split(':');
      if (keyValue.length == 2) {
        final key = keyValue[0].trim().toLowerCase();
        final value = keyValue[1].trim();
        if (key == 'fill') {
          return value;
        }
      }
    }
    return null;
  }

  Color hexToColor(String hexString) {
    String localHexString = hexString.toUpperCase().replaceAll("#", "");

    if (localHexString.length == 3) {
      // Kurzform wie "66C" oder "RGB"
      String r = localHexString[0] + localHexString[0];
      String g = localHexString[1] + localHexString[1];
      String b = localHexString[2] + localHexString[2];
      localHexString = r + g + b; // Ergibt "6666CC"
    }

    if (localHexString.length == 6) {
      // Standard 6-stellige Hex-Farbe (RRGGBB), füge Alpha für volle Opazität hinzu
      localHexString = "FF$localHexString"; // Ergibt "FF6666CC"
    }

    if (localHexString.length == 8) {
      // Vollständige 8-stellige Hex-Farbe (AARRGGBB)
      return Color(int.parse(localHexString, radix: 16));
    } else {
      // Fallback oder Fehlerbehandlung, falls das Format unerwartet ist
      // print("Invalid hex color string: $hexString. Using black as fallback.");
      return Colors.black; // Oder werfen Sie einen Fehler
    }
  }

  Future<List<Widget>> extractSvgGroups(
    String svgString,
    String selection,
  ) async {
    // Parse the SVG
    final document = XmlDocument.parse(svgString);
    final svgElement = document.rootElement;

    // Extract the viewBox attribute from the main <svg> element
    final viewBox = svgElement.getAttribute('viewBox') ?? '0 0 100 100';

    final defsElements = svgElement.findAllElements('defs');

    final patternElements = svgElement.findAllElements('pattern');
    for (var patternElement in patternElements) {
      patternElement.remove();
    }

    // Find all <g> elements inside the SVG
    final groupElements = svgElement.findElements('g');
    final layer = findLayerById(groupElements, 'layer1');

    final parts = selection.split('_');
    if (parts.length > 1) {
      final suffix = parts.last;
      final prefix = parts.first; //sublist(0, parts.length - 1).join('_');
      if (layer != null) {
        final nestedGroups = layer.findElements('g');
        for (final group in nestedGroups) {
          final id = group.getAttribute('id');
          if (id == null) continue;

          // Condition 1: IDs start with prefix, but not exactly selection
          if (id.startsWith(prefix) && id != selection) {
            group.setAttribute('style', 'display:none');
          }

          // Condition 2: IDs start with "flex", but not exactly suffix
          if (id.startsWith('flex') && !id.endsWith(suffix)) {
            group.setAttribute('display', 'none');
          }

          // Condition 2: IDs start with "space", but not exactly suffix
          if (id.startsWith('space') && !id.endsWith(suffix)) {
            group.setAttribute('display', 'none');
          }
        }
      }
    }

    List<Widget> svgPictures = [];

    print(
      "@@@@ extractSvgGroups from ${svgString.length} by selection: $selection",
    );
    for (var gElement in groupElements) {
      print("@@@@ svg snippet: ${gElement.getAttribute("id")}");
      if (gElement.getAttribute("id") == "layer1") {
        final nestedGroups = gElement.findElements('g');
        for (var gElement in nestedGroups) {
          if (gElement.getAttribute("id")!.startsWith("scenario_")) {
            if (gElement.getAttribute("id")!.compareTo(selection) == 0) {
              final pathElements = gElement.findElements('path');
              print("@@@@ found: ${gElement.getAttribute("id")}");

              List<Widget> pathPictures = [];
              for (var pathElement in pathElements) {
                final viewId = pathElement.getAttribute("id") ?? "";
                if (viewId.isNotEmpty) {
                  final styleData = pathElement.getAttribute('style') ?? 'none';
                  final pathData = pathElement.getAttribute('d');
                  if (pathData != null) {
                    Path path = parseSvgPathData(pathData);
                    Color color = Colors.grey;
                    if (styleData != "none") {
                      String? fillData = extractFillFromStyle(styleData);
                      if (fillData != null) {
                        color = hexToColor(fillData);
                      }
                    }

                    path.close();

                    // Create a new SVG structure with extracted <g> inside an SVG root
                    //                 String newSvg = '''
                    //   <svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">
                    //     ${pathElement.toXmlString(pretty: true)}
                    //   </svg>
                    // ''';
                    // Create an SvgPicture from the new string
                    pathPictures.add(
                      SvgPicturePath(
                        id: viewId,
                        widget: CustomPaint(
                          painter: FilledPathPainter(path: path, color: color),
                        ), //SvgPicture.string(newSvg),
                        path: path,
                        color: color
                      ),
                    );

                    pathElement.setAttribute('style', 'display:none');
                  }
                }
              }

              // clipPath not supported
              // https://github.com/dnfield/flutter_svg/issues/136

              // Create a new SVG structure with extracted <g> inside an SVG root
              final svgTagName =
                  svgElement.name.qualified; // Gets the tag name (e.g. "g")
              final svgAttributes = svgElement.attributes
                  .map((attr) => '${attr.name.qualified}="${attr.value}"')
                  .join(' '); // Formats the parent's attributes
              final parent = gElement.parentElement!;
              final parentTagName =
                  parent.name.qualified; // Gets the tag name (e.g. "g")
              final parentAttributes = parent.attributes
                  .map((attr) => '${attr.name.qualified}="${attr.value}"')
                  .join(' '); // Formats the parent's attributes

              String newSvg =
                  '''
<$svgTagName $svgAttributes>
  ${defsElements.map((elm) => elm.toXmlString(pretty: true)).toList().join("\n")}
  <$parentTagName $parentAttributes>
    ${gElement.toXmlString(pretty: true)}
  </$parentTagName>
</svg>
''';
              // Create an SvgPicture from the new string
              svgPictures.add(SvgPicture.string(newSvg));

              svgPictures.addAll(pathPictures);
            }
          }
        }
      } else {
        // Create a new SVG structure with extracted <g> inside an SVG root
        String newSvg =
            '''
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">
        ${gElement.toXmlString(pretty: true)}
      </svg>
    ''';
        // Create an SvgPicture from the new string
        svgPictures.add(SvgPicture.string(newSvg));
      }
    }

    return svgPictures;
  }
}
