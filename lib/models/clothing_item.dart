class ClothingItem {
  final String id;
  final String name;
  final String category;
  final String imagePath;
  final String brand;
  final double price;
  final String size;
  final String color;
  final DateTime createdAt;

  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.imagePath,
    required this.brand,
    required this.price,
    required this.size,
    required this.color,
    required this.createdAt,
  });

  factory ClothingItem.fromJson(Map<String, dynamic> json) => ClothingItem(
        id: json['id'],
        name: json['name'],
        category: json['category'],
        imagePath: json['imagePath'],
        brand: json['brand'],
        price: json['price'].toDouble(),
        size: json['size'],
        color: json['color'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'imagePath': imagePath,
        'brand': brand,
        'price': price,
        'size': size,
        'color': color,
        'createdAt': createdAt.toIso8601String(),
      };
}