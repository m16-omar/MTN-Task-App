import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/time_entry_provider.dart';
import '../models/task.dart';
import '../models/project.dart';

class TaskManagementScreen extends StatelessWidget {
  const TaskManagementScreen({super.key});

  void _showAddTaskDialog(BuildContext context) {
    final nameController = TextEditingController();
    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
    String? selectedProjectId = provider.projects.isNotEmpty ? provider.projects.first.id : null;
    String taskType = 'DESIGN';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final darkNavy = const Color(0xFF0C253F);

            return AlertDialog(
              title: Text(
                'Add New Task',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : darkNavy,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Task Name',
                      hintText: 'Enter task name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.assignment_turned_in_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedProjectId,
                    decoration: InputDecoration(
                      labelText: 'Assign to Project',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: provider.projects.map((Project project) {
                      return DropdownMenuItem<String>(
                        value: project.id,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Color(project.colorValue),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(project.name),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setDialogState(() {
                        selectedProjectId = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: taskType,
                    decoration: InputDecoration(
                      labelText: 'Task Type',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'DESIGN', child: Text('Design')),
                      DropdownMenuItem(value: 'ENGINEERING', child: Text('Engineering')),
                      DropdownMenuItem(value: 'MEETING', child: Text('Meeting')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          taskType = val;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a task name')),
                      );
                      return;
                    }

                    if (selectedProjectId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select a project')),
                      );
                      return;
                    }

                    final newTask = Task(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      projectId: selectedProjectId!,
                      type: taskType,
                    );

                    provider.addTask(newTask);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Task "$name" created!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFCC00), // MTN Yellow
                    foregroundColor: const Color(0xFF0C253F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteTask(BuildContext context, TimeEntryProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task "${task.name}"?'),
        content: const Text(
          'Warning: Deleting this task will remove it and all recorded time logs associated with it. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTask(task.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Task "${task.name}" deleted.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);
    final tasks = provider.tasks;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkNavy = const Color(0xFF0C253F);

    if (provider.projects.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            'Manage Tasks',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w900,
              fontSize: 22,
              color: isDark ? Colors.white : darkNavy,
            ),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.folder_off_rounded,
                  size: 64,
                  color: isDark ? Colors.white30 : Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'Projects Required First',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : darkNavy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'You must create at least one project before you can manage tasks.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Manage Tasks',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: isDark ? Colors.white : darkNavy,
          ),
        ),
      ),
      body: tasks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 64,
                      color: isDark ? Colors.white30 : Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No tasks registered',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : darkNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create a task to assign it to projects and log time against it.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final projName = provider.getProjectName(task.projectId);
                final projColor = Color(provider.getProjectColor(task.projectId));
                final minutesTracked = provider.entries
                    .where((e) => e.taskId == task.id)
                    .fold(0, (sum, e) => sum + e.durationMinutes);

                final trackedStr = minutesTracked > 0
                    ? '${minutesTracked ~/ 60}h ${minutesTracked % 60}m tracked'
                    : 'No time logged';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(Icons.assignment_rounded, color: projColor),
                    title: Text(
                      task.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : darkNavy,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: projColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          projName,
                          style: TextStyle(color: projColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•  $trackedStr',
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF8F9BB3)),
                      onPressed: () => _confirmDeleteTask(context, provider, task),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        heroTag: 'add_task_tag',
        backgroundColor: const Color(0xFFFFCC00),
        foregroundColor: const Color(0xFF0C253F),
        tooltip: 'Add Task',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
