import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/models/project.dart';
import 'package:time_tracker/models/task.dart';
import 'package:time_tracker/models/time_entry.dart';

void main() {
  group('Time Tracker Models Tests', () {
    test('Project Model Serialization', () {
      final project = Project(id: 'p1', name: 'Test Project', colorValue: 0xFF3F51B5);
      final json = project.toJson();
      
      expect(json['id'], 'p1');
      expect(json['name'], 'Test Project');
      expect(json['colorValue'], 0xFF3F51B5);

      final deserialized = Project.fromJson(json);
      expect(deserialized.id, 'p1');
      expect(deserialized.name, 'Test Project');
      expect(deserialized.colorValue, 0xFF3F51B5);
    });

    test('Task Model Serialization', () {
      final task = Task(id: 't1', name: 'Test Task', projectId: 'p1');
      final json = task.toJson();

      expect(json['id'], 't1');
      expect(json['name'], 'Test Task');
      expect(json['projectId'], 'p1');

      final deserialized = Task.fromJson(json);
      expect(deserialized.id, 't1');
      expect(deserialized.name, 'Test Task');
      expect(deserialized.projectId, 'p1');
    });

    test('TimeEntry Model Serialization', () {
      final date = DateTime(2026, 7, 2);
      final entry = TimeEntry(
        id: 'e1',
        projectId: 'p1',
        taskId: 't1',
        durationMinutes: 90,
        date: date,
        notes: 'Test notes',
      );
      
      final json = entry.toJson();
      expect(json['id'], 'e1');
      expect(json['projectId'], 'p1');
      expect(json['taskId'], 't1');
      expect(json['durationMinutes'], 90);
      expect(json['date'], date.toIso8601String());
      expect(json['notes'], 'Test notes');

      final deserialized = TimeEntry.fromJson(json);
      expect(deserialized.id, 'e1');
      expect(deserialized.projectId, 'p1');
      expect(deserialized.taskId, 't1');
      expect(deserialized.durationMinutes, 90);
      expect(deserialized.date, date);
      expect(deserialized.notes, 'Test notes');
    });

    test('New Design Fields and Logic', () {
      final project = Project(
        id: 'p1',
        name: 'Website Redesign',
        colorValue: 0xFFFFCC00,
        status: 'Active',
        category: 'CLIENT PROJECT',
      );
      expect(project.status, 'Active');
      expect(project.category, 'CLIENT PROJECT');
      
      final task = Task(
        id: 't1',
        name: 'Homepage UI',
        projectId: 'p1',
        type: 'DESIGN',
      );
      expect(task.type, 'DESIGN');
      
      final entry = TimeEntry(
        id: 'e1',
        projectId: 'p1',
        taskId: 't1',
        durationMinutes: 150,
        date: DateTime.now(),
        notes: '',
        startTime: '09:00',
      );
      expect(entry.startTime, '09:00');
      expect(entry.timeRangeString, '09:00 - 11:30');
      
      final entry2 = TimeEntry(
        id: 'e2',
        projectId: 'p1',
        taskId: 't1',
        durationMinutes: 75,
        date: DateTime.now(),
        notes: '',
        startTime: '13:00',
      );
      expect(entry2.timeRangeString, '13:00 - 14:15');
    });
  });
}
