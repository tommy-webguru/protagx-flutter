import 'package:flutter/material.dart';

class CategoryWidget extends StatefulWidget {
  final String title;
  final String content;
  final String src;
  final VoidCallback onTap;

  const CategoryWidget({super.key, required this.title, required this.content,  required this.src, required this.onTap});

  @override
  State<CategoryWidget> createState() => _CategoryWidgetState();
}

class _CategoryWidgetState extends State<CategoryWidget> {
  double elevation = 4.0;

  @override
  Widget build(BuildContext context) {
    return
    Card(
      color: Colors.white,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      elevation: elevation,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (PointerEvent details) {
          setState(() {
            elevation = 12.0;
          });
        },
        onExit: (PointerEvent details) {
          setState(() {
            elevation = 4.0;
          });
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            print("###### CategoryWidget onTap");
            widget.onTap();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Center(
                  child: Image.asset(widget.src, height: 160,),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 8,
                  left: 24,
                  right: 24,
                  bottom: 24,
                ), child:
              Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: TextStyle(color: Color(0xFF191919), fontSize: 20)),
                    Text(
                      widget.content,
                      style: TextStyle(
                        color: Color(0xFF191919),
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
