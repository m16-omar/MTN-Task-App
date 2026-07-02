class Project {
  final String id;
  final String name;
  final int colorValue; // Hex color value, e.g., 0xFF42A5F5
  final String status;   // e.g. "Active", "Maintenance"
  final String category; // e.g. "CLIENT PROJECT", "OPERATIONS"

  Project({
    required this.id,
    required this.name,
    required this.colorValue,
    this.status = 'Active',
    this.category = 'CLIENT PROJECT',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'status': status,
      'category': category,
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      status: (json['status'] ?? 'Active') as String,
      category: (json['category'] ?? 'CLIENT PROJECT') as String,
    );
  }
}
