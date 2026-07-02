class Task {
  final String id;
  final String name;
  final String projectId; // Links this task to a specific project
  final String type;      // e.g. "DESIGN", "ENGINEERING", "MEETING"

  Task({
    required this.id,
    required this.name,
    required this.projectId,
    this.type = 'DESIGN',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'projectId': projectId,
      'type': type,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      name: json['name'] as String,
      projectId: json['projectId'] as String,
      type: (json['type'] ?? 'DESIGN') as String,
    );
  }
}
