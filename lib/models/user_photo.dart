class UserPhoto {
  final String id;
  final String imagePath;
  final String name;
  final DateTime createdAt;

  UserPhoto({
    required this.id,
    required this.imagePath,
    required this.name,
    required this.createdAt,
  });

  factory UserPhoto.fromJson(Map<String, dynamic> json) => UserPhoto(
        id: json['id'],
        imagePath: json['imagePath'],
        name: json['name'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
      };
}