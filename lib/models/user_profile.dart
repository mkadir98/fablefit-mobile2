class UserProfile {
  final String id;
  final String name;
  final String email;
  final String avatarPath;
  final Map<String, String> preferences;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarPath,
    required this.preferences,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        avatarPath: json['avatarPath'],
        preferences: Map<String, String>.from(json['preferences'] ?? {}),
        createdAt: DateTime.parse(json['createdAt']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatarPath': avatarPath,
        'preferences': preferences,
        'createdAt': createdAt.toIso8601String(),
      };

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarPath,
    Map<String, String>? preferences,
    DateTime? createdAt,
  }) =>
      UserProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        avatarPath: avatarPath ?? this.avatarPath,
        preferences: preferences ?? this.preferences,
        createdAt: createdAt ?? this.createdAt,
      );
}