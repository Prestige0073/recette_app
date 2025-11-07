class Recipe {
  final String id;
  final String title;
  final String category;
  final String image;
  final String description;
  final double rating;
  final int minutes;
  final List<String> ingredients;
  final List<String> steps;
  final String authorInitial;

  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.image,
    this.description = '',
    this.rating = 4.5,
    this.minutes = 30,
    this.ingredients = const [],
    this.steps = const [],
    this.authorInitial = 'A',
  });
}
