import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import 'product.dart';

class Overlay3DModelViewer extends StatefulWidget {
  final bool isMobile;
  final Product product;
  final Function() onClose;
  final Function(int, int) onChanged;

  const Overlay3DModelViewer({
    super.key,
    required this.product,
    required this.onClose,
    required this.onChanged,
    required this.isMobile,
  });

  @override
  State<Overlay3DModelViewer> createState() => Overlay3DModelViewerState();
}

class Overlay3DModelViewerState extends State<Overlay3DModelViewer> {
  String title = "";
  String description = "";
  int min = 0;
  int max = 0;
  int counter = 0;
  String unit = "";
  bool disabled = true;
  String file = "";

  @override
  void initState() {
    super.initState();

    min = widget.product.min;
    max = widget.product.max;
    counter = widget.product.counter;
    unit = widget.product.unit;
    title = widget.product.title;
    description = widget.product.description;
    disabled = min == max;
    file = widget.product.image;
  }

  @override
  Widget build(BuildContext context) {
    final double headerHeight = widget.isMobile ? 0 : 80.0;
    final double bottomHeight = widget.isMobile ? 60: 30.0;
    final double modalMaxHeight = MediaQuery.of(context).size.height - headerHeight - bottomHeight;

    // for example: "https://server.com/model.glb"
    // for example: "https://server.com/image.jpg"
    String src = widget.product.image;
    String mainFileUrl = src.isNotEmpty ? src : "stand.glb";
    String iosModelUrl = mainFileUrl.replaceAll(".glb", ".usdz");
    bool is3DModel = mainFileUrl.toLowerCase().endsWith('.glb');

    return Container(
      margin: EdgeInsets.only(top: headerHeight, bottom: bottomHeight),
      color: Colors.black54.withAlpha(64),
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: () {}, // prevent tap propagation
        child: Stack(
            children: [
              Container(
                constraints: BoxConstraints(
                  maxHeight: modalMaxHeight,
                  maxWidth: 600,
                ),
                //margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white, //.withAlpha(128),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: is3DModel
                        ? ModelViewer(
                        debugLogging: false,
                        backgroundColor: Colors.transparent,//Color.fromARGB(0xFF, 0xEE, 0xEE, 0xEE),
                        src: 'https://mariankulisch.de/cors-file-server.php?file=$mainFileUrl',
                        // src: 'https://svg.fair-urban-space.de/3d/$mainFileUrl',
                        alt: 'A 3D model of an astronaut',
                        ar: true,
                        autoRotate: true,
                        iosSrc: 'https://mariankulisch.de/cors-file-server.php?file=$iosModelUrl',
                        // iosSrc: 'https://svg.fair-urban-space.de/3d/$iosModelUrl',
                        disableZoom: false,
                      )
                       : Image.network(
                        // 'https://svg.fair-urban-space.de/3d/$mainFileUrl',
                        'https://mariankulisch.de/cors-file-server.php?file=$mainFileUrl',
                        key: ValueKey(mainFileUrl),
                        fit: BoxFit.contain,
                        loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                          return Center(child: Text('Bild konnte nicht geladen werden.\n$exception'));
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(title, style: TextStyle(
                      color: Color(0xFF13245B),
                      fontSize: 20,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700)
                    ),
                    Text("$description${getTextUnit(unit)}", style: TextStyle(
                      color: Color(0xFF13245B),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400)
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 10.0,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: disabled || counter == min
                              ? null
                              : () async {
                            setState(() {
                              counter = counter > min ? counter - 1 : min;
                              widget.onChanged(widget.product.id, counter);
                            });
                          },
                          icon: Icon(
                            CupertinoIcons.minus_circle,
                            size: 48.0,
                            color: disabled || counter == min
                                ? Color(0xFF999999)
                                : Color(0xFF13245B),
                          ),
                        ),
                        SizedBox(width: 40.0,
                          child: Text(
                            "$counter",
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: counter == 0 ? Color(0xFF999999) : Color(0xFF13245B),
                              fontSize: 24,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: disabled || counter == max
                              ? null
                              : () async {
                            setState(() {
                              counter = counter < max ? counter + 1 : max;
                              widget.onChanged(widget.product.id, counter);
                            });
                          },
                          icon: Icon(
                            CupertinoIcons.add_circled,
                            size: 48.0,
                            color: disabled || counter == max
                                ? Color(0xFF999999)
                                : Color(0xFF13245B),
                          ),
                        ),
                      ],),

                  ],
                ),
              ),
              Positioned(
                top: 20.0,
                right: 20.0,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onClose,
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        padding: const EdgeInsets.all(4.0),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(128),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 48.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
      ),
    );
  }

  String getTextUnit(String value) {
    if (value.isNotEmpty) {
      return ", Einheit ($value)";
    }
    return "";
  }
}