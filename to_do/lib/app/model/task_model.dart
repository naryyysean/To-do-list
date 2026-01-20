class Task {
  final int id;
  final String title;
  final String description;
  final String startDate;
  final String endDate;
  int status; 
  int categoryId;
  final String? categoryTitle;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.categoryId,
    this.categoryTitle,
  });

  String get formattedTime {
    try {
      return endDate.split(' ').last;
    } catch (e) {
      return endDate; 
    }
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      // Ensure the key is 'description'. If Laravel returns 'desc', change this.
      description: json['description']?.toString() ?? '', 
      title: json['title']?.toString() ?? '', 
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      status: _parseStatus(json['status']), 
      // This parses 'category_id' into the integer 'categoryId'
      categoryId: _parseStatus(json['category_id']), 
      categoryTitle: json['category_title']?.toString(),
    );
  }

  static int _parseStatus(dynamic status) {
    if (status is int) return status;
    if (status is String) return int.tryParse(status) ?? 0;
    return 0;
  }
}