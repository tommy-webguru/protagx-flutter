import 'dart:isolate';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:provider/provider.dart';

import 'account.dart';
import 'loading_provider.dart';
import 'page_provider.dart';
import 'page_view_cubit.dart';
import 'resize_params.dart';

class EditImagePage extends StatefulWidget {
  final bool isMobile;

  const EditImagePage({super.key, required this.isMobile});

  @override
  State<EditImagePage> createState() {
    return _EditImagePageState();
  }
}

class _EditImagePageState extends State<EditImagePage> {
  Uint8List src = Uint8List.fromList([]);

  @override
  void initState() {
    super.initState();

    src = context.read<Account>().src;
  }

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = widget.isMobile ? 20.0 : 60.0;

    return Consumer2<LoadingProvider, Account>(
        builder: (context, provider, user, child)
        {
          return Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
          child: Padding(
          padding: EdgeInsets.only(left: paddingHorizontal, right: paddingHorizontal),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          fixedSize: Size(50.0, 50.0),
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: () {
                          context.read<PageViewCubit>().jumpToPage(0);
                        },
                        child: Image.asset(
                          'assets/images/arrow_left_20_20.png',
                        ),
                      ),),
                    Expanded(child: Text(
                      "Update Profile Image",
                      style: TextStyle(fontSize: 22),
                      textAlign: TextAlign.center,
                    ),),
                  ],
                ),
                SizedBox(height: 8),
                  Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                            color: Colors.grey,
                            width: 500,
                            height: 500,
                            child: InkWell(
                              onTap: () async {
                                int imageWidth = 500;
                                FilePickerResult? result = await FilePicker.platform.pickFiles(
                                  withData: true,
                                  type: FileType.custom,
                                  allowedExtensions: ['jpg', 'jpeg', 'png'],
                                );

                                if (result != null) {
                                  var bytes = result.files.single.bytes!;
                                  // ToDo String name = result.files.single.name;
                                  provider.setLoad(true);

                                  if (!kIsWeb) {
                                    final receivePort = ReceivePort();
                                    await Isolate.spawn(resizeImage, ResizeParams(receivePort.sendPort, bytes, imageWidth));
                                    var message = await receivePort.first;
                                    bytes = Uint8List.fromList(message);
                                  }

                                  if (bytes.isNotEmpty) {
                                    setState(() {
                                      src = Uint8List.fromList(bytes);
                                    });
                                  }
                                  provider.setLoad(false);
                                }
                              },
                              child: src.isNotEmpty ? Image.memory(Uint8List.fromList(src), fit: BoxFit.cover) : Image.network(user.image, fit: BoxFit.cover),
                            )
                        ),
                        if (provider.loading)
                          const Center(
                            child: SizedBox( width: 60, height: 60, child: CircularProgressIndicator(strokeWidth: 8.0,)),
                          ),
                      ]),
                Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          fixedSize: Size.fromHeight(50.0),
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                              side: BorderSide(color: Colors.black)
                          )
                      ),
                      onPressed: () async {
                        context.read<Account>().src = src;
                        context.read<PageProvider>().setPage("Profil");
                        context.read<PageViewCubit>().jumpToPage(0);
                      },
                      child: Text(
                          "Änderungen übernehmen".toUpperCase(),
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w700,
                          )
                      )
                  ),
                ),
              ],
            ),)
          );
        }
    );
  }

  /// decodeImage run on main thread
  /// copyResize run on main thread
  /// therefore wrapping this method in isolate
  /// final receivePort = ReceivePort();
  /// await Isolate.spawn(resizeImage, ResizeParams(receivePort.sendPort, bytes, 500));
  /// var message = await receivePort.first;
  /// bytes = Uint8List.fromList(message);
  void resizeImage(ResizeParams params) async {
    Uint8List bytes = params.bytes;
    int width = params.width;

    resizeUint8List(bytes, width);

    params.sendPort.send(bytes);
  }

  Uint8List resizeUint8List(Uint8List bytes, int width) {
    img.Image? decodedImage = img.decodeImage(bytes);
    img.Image resized = img.copyResize(decodedImage!, width: width);

    int cropSize = min(resized.width, resized.height);
    int offsetX = (resized.width - min(resized.width, resized.height)) ~/ 2;
    int offsetY = (resized.height - min(resized.width, resized.height)) ~/ 2;

    img.Image cropped = img.copyCrop(
      resized,
      x: offsetX,
      y: offsetY,
      width: cropSize,
      height: cropSize,
    );

    bytes = img.encodePng(cropped);

    return bytes;
  }

}