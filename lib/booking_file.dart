class BookingFile {
  late String name;
  late int size;
  Stream<List<int>>? readStream;

  BookingFile({required this.name, required this.size});

  factory BookingFile.from(BookingFile objectA){
    BookingFile file =  BookingFile(
      name: objectA.name,
      size: objectA.size,
    );

    file.setStream(objectA.readStream);

    return file;
  }

  void setStream(Stream<List<int>>? readStream) {
    this.readStream = readStream;
  }

  Stream<List<int>>? getReadStream() {
    return readStream;
  }

  factory BookingFile.fromJSON(Map<String, dynamic> json) {
    return BookingFile(
        name: json['name'],
        size: int.parse("${json['size']}")
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'size': size,
  };
}