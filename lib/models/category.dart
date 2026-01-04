class Category {
  final String id;
  final String name;
  final String iconPath;
  final bool isCustom;

  Category({
    required this.id,
    required this.name,
    required this.iconPath,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconPath': iconPath,
        'isCustom': isCustom,
      };

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      iconPath: map['iconPath'],
      isCustom: map['isCustom'] ?? false,
    );
  }
}
