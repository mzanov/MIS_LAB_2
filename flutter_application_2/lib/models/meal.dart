class Meal {
  final String id;
  final String name;
  final String thumb;
  final String? category;

  Meal({
    required this.id,
    required this.name,
    required this.thumb,
    this.category,
  });

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    id: json['idMeal'] ?? '',
    name: json['strMeal'] ?? '',
    thumb: json['strMealThumb'] ?? '',
    category: json['strCategory'],
  );
}
