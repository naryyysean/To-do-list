class Category {
  final int id;
  final String title;
  final String? color;
  final String? description;

  Category({
    required this.id,
    required this.title,
    this.color,
    this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      title: json['title'] as String,
      color: json['color'] as String?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'color': color,
      'description': description,
    };
  }

  @override
  String toString() => title; // ✅ great for DropdownButton
}
