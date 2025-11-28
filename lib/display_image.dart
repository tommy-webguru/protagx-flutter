
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for listEquals

class DisplayImage extends StatefulWidget {
  final String imagePath;
  final Uint8List src;
  final VoidCallback onPressed;

  const DisplayImage({
    super.key,
    required this.imagePath,
    required this.src,
    required this.onPressed,
  });

  @override
  State<DisplayImage> createState() => DisplayImageState();
}

class DisplayImageState extends State<DisplayImage> {
  late ImageProvider imageProvider;

  @override
  void initState() {
    super.initState();
    _updateImageProvider();
  }

  @override
  void didUpdateWidget(covariant DisplayImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.src, oldWidget.src) ||
        widget.imagePath != oldWidget.imagePath) {
      _updateImageProvider();
    }
  }

  void _updateImageProvider() {
    if (widget.src.isNotEmpty) {
      imageProvider = Image.memory(widget.src).image;
    } else if (widget.imagePath.contains('https://')) {
      imageProvider = NetworkImage(widget.imagePath);
    } else {
      imageProvider = AssetImage(widget.imagePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFBDCDE7);

    return Center(
      child: Stack(
        children: [
          buildImage(color),
          Positioned(
            right: 4,
            top: 10,
            child: buildEditIcon(color),
          ),
        ],
      ),
    );
  }

  Widget buildImage(Color color) {
    return CircleAvatar(
      radius: 100,
      backgroundColor: color,
      child: CircleAvatar(
        backgroundImage: imageProvider,
        radius: 95,
      ),
    );
  }

  Widget buildEditIcon(Color color) => buildCircle(
    all: 8,
    child: Icon(
      Icons.edit,
      color: color,
      size: 20,
    ),
  );

  Widget buildCircle({
    required Widget child,
    required double all,
  }) =>
      ClipOval(
        child: Container(
          padding: EdgeInsets.all(all),
          color: Colors.white,
          child: child,
        ),
      );
}
