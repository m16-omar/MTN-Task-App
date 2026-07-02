class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final int durationMinutes;
  final DateTime date;
  final String notes;
  final String startTime; // e.g. "09:00", "13:00"

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.durationMinutes,
    required this.date,
    required this.notes,
    this.startTime = '09:00',
  });

  String get timeRangeString {
    try {
      final parts = startTime.split(':');
      if (parts.length != 2) return startTime;
      final startHour = int.parse(parts[0]);
      final startMinute = int.parse(parts[1]);
      
      final totalStartMinutes = startHour * 60 + startMinute;
      final totalEndMinutes = totalStartMinutes + durationMinutes;
      
      final endHour = (totalEndMinutes ~/ 60) % 24;
      final endMinute = totalEndMinutes % 60;
      
      final endHourStr = endHour.toString().padLeft(2, '0');
      final endMinuteStr = endMinute.toString().padLeft(2, '0');
      
      return '$startTime - $endHourStr:$endMinuteStr';
    } catch (e) {
      return startTime;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'taskId': taskId,
      'durationMinutes': durationMinutes,
      'date': date.toIso8601String(),
      'notes': notes,
      'startTime': startTime,
    };
  }

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      taskId: json['taskId'] as String,
      durationMinutes: json['durationMinutes'] as int,
      date: DateTime.parse(json['date'] as String),
      notes: (json['notes'] ?? '') as String,
      startTime: (json['startTime'] ?? '09:00') as String,
    );
  }
}
