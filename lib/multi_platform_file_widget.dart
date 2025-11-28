import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'booking_file.dart';

class MultiPlatformFileWidget extends StatelessWidget {
  final List<BookingFile> files;
  final Function(BookingFile) onSelected;

  const MultiPlatformFileWidget({super.key, required this.files, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return         Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: files.map((item) {
        final String name = item.name;
        final int size = item.size;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.all(10.0),
              color: Color(0xFFF2F2F2),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child:
                    Text(name,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    ),
                    Text("${(size/1024).round()} KB",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    IconButton(
                        onPressed: () async {
                          onSelected(item);
                        },
                        icon: Icon(CupertinoIcons.trash, color: Colors.black,)
                    ),
                  ]),
            ),
          ),
        );
      }).toList(),);
  }
}