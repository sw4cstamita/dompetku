class Category {
  final int? id;
  final String name;
  final String icon;

  const Category({this.id, required this.name, required this.icon});

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'], name: map['name'], icon: map['icon']);
  }

  Map<String, dynamic> toMap() {
    return {if (id != null) 'id': id, 'name': name, 'icon': icon};
  }
}
