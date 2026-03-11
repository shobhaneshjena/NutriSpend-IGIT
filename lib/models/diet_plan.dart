class DietPlan {
  int? id;
  String planText;
  DateTime createdAt;

  DietPlan({
    this.id,
    required this.planText,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'planText': planText,
      'createdAt': createdAt.toIso8601String()
    };
  }

  factory DietPlan.fromMap(Map<String, dynamic> map) {
    return DietPlan(
      id: map['id'],
      planText: map['planText'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}