class TryOnResult {
  final String id;
  final String userPhotoId;
  final String clothingItemId;
  final String resultImagePath;
  final DateTime createdAt;
  final bool isFavorite;

  TryOnResult({
    required this.id,
    required this.userPhotoId,
    required this.clothingItemId,
    required this.resultImagePath,
    required this.createdAt,
    this.isFavorite = false,
  });

  factory TryOnResult.fromJson(Map<String, dynamic> json) => TryOnResult(
        id: json['id'],
        userPhotoId: json['userPhotoId'],
        clothingItemId: json['clothingItemId'],
        resultImagePath: json['resultImagePath'],
        createdAt: DateTime.parse(json['createdAt']),
        isFavorite: json['isFavorite'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userPhotoId': userPhotoId,
        'clothingItemId': clothingItemId,
        'resultImagePath': resultImagePath,
        'createdAt': createdAt.toIso8601String(),
        'isFavorite': isFavorite,
      };

  TryOnResult copyWith({
    String? id,
    String? userPhotoId,
    String? clothingItemId,
    String? resultImagePath,
    DateTime? createdAt,
    bool? isFavorite,
  }) =>
      TryOnResult(
        id: id ?? this.id,
        userPhotoId: userPhotoId ?? this.userPhotoId,
        clothingItemId: clothingItemId ?? this.clothingItemId,
        resultImagePath: resultImagePath ?? this.resultImagePath,
        createdAt: createdAt ?? this.createdAt,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}