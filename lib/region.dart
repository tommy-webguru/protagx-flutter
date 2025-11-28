class Region {
  final String id;
  final String path;
  final String color;
  final String name;
  final bool disabled;

  const Region({required this.id, required this.path, required this.name, this.color = 'D7D3D2', required this.disabled});
}