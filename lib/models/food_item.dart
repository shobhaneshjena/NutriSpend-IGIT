class FoodItem {
  int? id;
  String name;
  int calories;
  DateTime date;
  bool isVeg;
  bool isHealthy;
  String source;
  String? imagePath;

  FoodItem({
    this.id,
    required this.name,
    required this.calories,
    required this.date,
    required this.isVeg,
    required this.isHealthy,
    required this.source,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'date': date.toIso8601String(),
      'isVeg': isVeg ? 1 : 0,
      'isHealthy': isHealthy ? 1 : 0,
      'source': source,
      'imagePath': imagePath
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'],
      name: map['name'],
      calories: map['calories'],
      date: DateTime.parse(map['date']),
      isVeg: map['isVeg'] == 1,
      isHealthy: map['isHealthy'] == 1,
      source: map['source'],
      imagePath: map['imagePath'],
    );
  }
}