import 'package:uuid/uuid.dart';

import 'process_status.dart';

class UpdateBooking {
  String editor = const Uuid().v1();
  String bookingNumber = const Uuid().v1();
  ProcessingStatus processingStatus = ProcessingStatus.none;

  UpdateBooking({required this.bookingNumber, required this.processingStatus, required this.editor});

  Map<String, dynamic> toJson() => {
    'bookingNumber': bookingNumber,
    'processingStatus': processingStatus.value,
    'editor': editor,
  };
}