import 'dart:isolate';
import 'dart:typed_data';

class ResizeParams {
  final SendPort sendPort;
  final Uint8List bytes;
  final int width;

  ResizeParams(this.sendPort, this.bytes, this.width);
}