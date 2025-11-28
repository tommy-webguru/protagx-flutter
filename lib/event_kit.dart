import 'package.dart';

class EventKit {
  final int id;
  final List<Package> packages;
  final String title;
  final String description;
  final String htmlDescription;
  final double price;
  final double assembly;
  final double dismantling;

  EventKit({required this.id, required this.packages, required this.title, required this.description, required this.price, required this.htmlDescription, required this.assembly, required this.dismantling });

  factory EventKit.from(EventKit objectA){
    return EventKit(
        id: objectA.id,
        packages: List<Package>.from(objectA.packages),
        title: objectA.title,
        description: objectA.description,
        price: objectA.price,
        assembly: objectA.assembly,
        dismantling: objectA.dismantling,
        htmlDescription: objectA.htmlDescription
    );
  }

  EventKit copyWith({
    int? id,
    List<Package>? packages,
    String? title,
    String? description,
    String? htmlDescription,
    double? price,
    double? assembly,
    double? dismantling,
  }) {
    return EventKit(
      id: id ?? this.id,
      packages: packages != null ? List<Package>.from(packages) : this.packages,
      title: title ?? this.title,
      description: description ?? this.description,
      htmlDescription: htmlDescription ?? this.htmlDescription,
      price: price ?? this.price,
      assembly: assembly ?? this.assembly,
      dismantling: dismantling ?? this.dismantling
    );
  }

  factory EventKit.fromJson(Map<String, dynamic> json) {
    try {
      var list = (json['paket'] as List?) ?? [];
      List<Package> packages = list
          .map((i) => Package.values.byName("$i"))
          .toList();

      int id = 0;
      double price = 0.0;
      double assembly = 0.0;
      double dismantling = 0.0;

      if (json.containsKey('id')) {
        id = int.parse("${json['id'] ?? 0}");
      }

      if (json.containsKey('aufbauzeit_h')) {
        assembly = double.parse("${json['aufbauzeit_h']  ?? 0.0}");
      }

      if (json.containsKey('abbauzeit_h')) {
        dismantling = double.parse("${json['abbauzeit_h']  ?? 0.0}");
      }

      if (json.containsKey('bruttopreis_pro_einheit')) {
        price = double.parse("${json['bruttopreis_pro_einheit']  ?? 0.0}");
      }

      return EventKit(
        id: id,
        packages: packages,
        title: json['vhp_name'] ?? 'title',
        description: json['description'] ?? '',
        htmlDescription: json['html_description'] ?? '',
        assembly: assembly,
        dismantling: dismantling,
        price: price,
      );
    } catch (e) {
      print ("############ $e");
      print(json);
    }

    return EventKit(id: DateTime.now().microsecond, packages: [], title: "demo title", description: "demo description", htmlDescription: "<b>demo description</b>", price: 15.0, assembly: 2.0, dismantling: 0.5);
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "vhp_product_type": "kit",
    "vhp_name": title,
    "description": description,
    "html_description": htmlDescription,
    "bruttopreis_pro_einheit": price,
    "aufbauzeit_h": assembly,
    "abbauzeit_h": dismantling
  };
}