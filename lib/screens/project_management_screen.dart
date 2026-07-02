import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/time_entry_provider.dart';
import '../models/project.dart';

class ProjectManagementScreen extends StatelessWidget {
  const ProjectManagementScreen({super.key});

  void _showAddProjectDialog(BuildContext context) {
    final nameController = TextEditingController();
    int selectedColorValue = 0xFFFFCC00; // Default: MTN Yellow
    String category = 'CLIENT PROJECT';

    final List<int> colorOptions = [
      0xFFFFCC00, // MTN Yellow
      0xFF0C253F, // Dark Navy
      0xFF3F51B5, // Indigo
      0xFF009688, // Teal
      0xFFFF5722, // Deep Orange
      0xFF4CAF50, // Green
      0xFF9C27B0, // Purple
      0xFF8F9BB3, // Slate Grey
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final darkNavy = const Color(0xFF0C253F);

            return AlertDialog(
              title: Text(
                'Add New Project',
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
                      labelText: 'Project Name',
                      hintText: 'Enter project name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.folder_open_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'CLIENT PROJECT', child: Text('Client Project')),
                      DropdownMenuItem(value: 'OPERATIONS', child: Text('Operations')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          category = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Color Accent',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: colorOptions.map((colorVal) {
                      final isSelected = selectedColorValue == colorVal;
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            selectedColorValue = colorVal;
                          });
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Color(colorVal),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: isDark ? Colors.white : darkNavy, width: 2)
                                : Border.all(color: Colors.grey.withValues(alpha: 0.3), width: 1),
                          ),
                        ),
                      );
                    }).toList(),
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
                        const SnackBar(content: Text('Please enter a project name')),
                      );
                      return;
                    }

                    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
                    final newProject = Project(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      colorValue: selectedColorValue,
                      category: category,
                      status: 'Active',
                    );

                    provider.addProject(newProject);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Project "$name" created!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFCC00), // MTN Yellow
                    foregroundColor: const Color(0xFF0C253F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Add Project', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteProject(BuildContext context, TimeEntryProvider provider, Project project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project "${project.name}"?'),
        content: const Text(
          'Warning: Deleting this project will permanently remove all associated tasks and time entries! This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteProject(project.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Project "${project.name}" and all related data deleted.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete All', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);
    final projects = provider.projects;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkNavy = const Color(0xFF0C253F);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Manage Projects',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: isDark ? Colors.white : darkNavy,
          ),
        ),
      ),
      body: projects.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.folder_open_rounded,
                      size: 64,
                      color: isDark ? Colors.white30 : Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No projects registered',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : darkNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create a project first to start tracking time.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                final taskCount = provider.tasks.where((t) => t.projectId == project.id).length;
                final minutes = provider.getProjectTotalMinutes(project.id);
                final hoursStr = minutes > 0
                    ? '${(minutes / 60).toStringAsFixed(1)}h logged'
                    : 'No time logged';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Color(project.colorValue),
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      project.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : darkNavy,
                      ),
                    ),
                    subtitle: Text('$taskCount tasks  •  $hoursStr'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF8F9BB3)),
                      onPressed: () => _confirmDeleteProject(context, provider, project),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProjectDialog(context),
        heroTag: 'add_project_tag',
        backgroundColor: const Color(0xFFFFCC00),
        foregroundColor: const Color(0xFF0C253F),
        tooltip: 'Add Project',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
