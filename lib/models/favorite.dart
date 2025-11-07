class Favorite {
  final String id;
  final String userId;
  final String recipeId;

  Favorite({required this.id, required this.userId, required this.recipeId});

  factory Favorite.fromJson(Map<String, dynamic> json) => Favorite(
    id: json['id'] as String,
    userId: json['userId'] as String,
    recipeId: json['recipeId'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'recipeId': recipeId,
  };
}
