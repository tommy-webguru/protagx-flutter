import 'package.dart';
import 'category.dart';

class Product {
  final int id;
  final int sku;
  final Category category;
  final List<Package> packages;
  final String title;
  final String description;
  final double price;
  final int min;
  final int max;
  final int counter;
  final String unit;
  final double assembly;
  final double dismantling;
  final String icon;
  final String image;

  Product({required this.id, required this.sku, required this.category, required this.packages, required this.title, required this.description, required this.price, required this.counter, required this.unit, required this.min, required this.max, required this.assembly, required this.dismantling, required this.icon, required this.image });

  factory Product.from(Product objectA){
    return Product(
      id: objectA.id,
      sku: objectA.sku,
      category: objectA.category,
      packages: List<Package>.from(objectA.packages),
      title: objectA.title,
      description: objectA.description,
      price: objectA.price,
      counter: objectA.counter,
      unit: objectA.unit,
      min: objectA.min,
      max: objectA.max,
      assembly: objectA.assembly,
      dismantling: objectA.dismantling,
      icon: objectA.icon,
      image: objectA.image
    );
  }

  Product copyWith({
    int? id,
    int? sku,
    Category? category,
    List<Package>? packages,
    String? title,
    String? description,
    double? price,
    int? counter,
    String? unit,
    int? min,
    int? max,
    double? assembly,
    double? dismantling,
    String? icon,
    String? image
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      packages: packages != null ? List<Package>.from(packages) : this.packages,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      counter: counter ?? this.counter,
      unit: unit ?? this.unit,
      min: min ?? this.min,
      max: max ?? this.max,
      assembly: assembly ?? this.assembly,
      dismantling: dismantling ?? this.dismantling,
      icon: icon ?? this.icon,
      image: image ?? this.image,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      var list = (json['paket'] as List?) ?? [];
      List<Package> packages = list
          .map((i) => Package.values.byName("$i"))
          .toList();
      int min = int.parse("${json['mindestabnahme'] ?? 0}");
      int max = int.parse("${json['maximalmenge'] ?? 0}");
      int counter = int.parse("${json['counter'] ?? 0}");
      double assembly = 0.0;
      double dismantling = 0.0;
      int id = 0;
      int sku = 0;
      String unit = "";
      double price = 0.0;
      Category category = Category.none;
      String icon = "";
      String image = "";

      if (json.containsKey('id')) {
        id = int.parse("${json['id'] ?? 0}");
      }

      if (json.containsKey('vhp_sku')) {
        sku = int.parse("${json['vhp_sku'] ?? 0}");
      }

      if (json.containsKey('product_catalog_id')) {
        id = int.parse("${json['product_catalog_id'] ?? 0}");
      }

      if (json.containsKey('layout_position')) {
        category = Category.values.byName("${json['layout_position'] ?? 'none'}");
      }

      if (json.containsKey('aufbauzeit_h')) {
        assembly = double.parse("${json['aufbauzeit_h']  ?? 0.0}");
      }

      if (json.containsKey('abbauzeit_h')) {
        dismantling = double.parse("${json['abbauzeit_h']  ?? 0.0}");
      }

      if (json.containsKey('icon_asset')) {
        icon = json['icon_asset']  ?? '';
      }

      if (json.containsKey('unit')) {
        unit = json['unit']  ?? '';
      }

      if (json.containsKey('vhp_image_url')) {
        image = json['vhp_image_url']   ?? '';
      }

      if (json.containsKey('bruttopreis_pro_einheit')) {
        price = double.parse("${json['bruttopreis_pro_einheit']  ?? 0.0}");
      }

      if (min < max && counter == 0) {
        counter = min;
      }

      if (min == max && max > 0) {
        counter = max;
      }

      return Product(
        id: id,
        sku: sku,
        category: category,
        packages: packages,
        title: json['vhp_name'] ?? 'title',
        description: json['description'] ?? '',
        price: price,
        counter: counter,
        unit: unit,
        min: min,
        max: max,
        assembly: assembly,
        dismantling: dismantling,
        icon: icon,
        image: image
      );
    } catch (e) {
      print ("############ $e");
      print(json);
    }

    return Product(id: DateTime.now().microsecond, sku: 0, category: Category.Pflicht, packages: [], title: "demo title", description: "demo description", price: 15.0, counter: 0, unit: "", min: 1, max: 10, assembly: 2.0, dismantling: 0.5, icon: "", image: "");
  }

  Map<String, dynamic> toJson() => {
    "item_type": "product",
    "id": id,
    "vhp_sku": sku,
    "service_catalog_id": 0,
    "scenario_id": 0,
    "quantity": counter,
    "unit_price": 0,
    "total_price": 0,
    "bruttopreis_pro_einheit": price,
    "unit": "string"
  };
}