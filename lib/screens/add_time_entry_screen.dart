import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/time_entry_provider.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _timeController = TextEditingController(text: '02:30'); // Matches duration style
  final _dateController = TextEditingController();

  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('MM/dd/yyyy').format(_selectedDate);

    // Auto-select first project if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TimeEntryProvider>(context, listen: false);
      if (provider.projects.isNotEmpty) {
        setState(() {
          _selectedProjectId = provider.projects.first.id;
          _updateTasksForProject();
        });
      }
    });
  }

  void _updateTasksForProject() {
    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
    final validTasks = provider.tasks.where((t) => t.projectId == _selectedProjectId).toList();
    if (validTasks.isNotEmpty) {
      _selectedTaskId = validTasks.first.id;
    } else {
      _selectedTaskId = null;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _timeController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  void _saveEntry() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a project')),
      );
      return;
    }

    if (_selectedTaskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a task')),
      );
      return;
    }

    // Parse time range format (HH:MM)
    final timeStr = _timeController.text.trim();
    final parts = timeStr.split(':');
    if (parts.length != 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter duration in HH:MM format (e.g. 02:30)')),
      );
      return;
    }

    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;
    final totalMinutes = (hours * 60) + minutes;

    if (totalMinutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify a duration greater than 0 minutes')),
      );
      return;
    }

    // Assign realistic start time (defaulting to current hour/minute formatted as HH:MM)
    final now = DateTime.now();
    final startTimeStr = DateFormat('HH:mm').format(now);

    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
    final newEntry = TimeEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: _selectedProjectId!,
      taskId: _selectedTaskId!,
      durationMinutes: totalMinutes,
      date: _selectedDate,
      notes: _notesController.text.trim(),
      startTime: startTimeStr,
    );

    provider.addTimeEntry(newEntry);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Time entry logged successfully!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<TimeEntryProvider>(context);
    final projects = provider.projects;
    final filteredTasks = provider.tasks.where((t) => t.projectId == _selectedProjectId).toList();
    final darkNavy = const Color(0xFF0C253F);
    const primaryYellow = Color(0xFFFFCC00);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryYellow,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(
            Icons.arrow_back,
            color: darkNavy,
            size: 24,
          ),
        ),
        title: Text(
          'Add Time Entry',
          style: GoogleFonts.inter(
            color: darkNavy,
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  // Subtitle Header
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Capture your progress',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : darkNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 65,
                        height: 4,
                        decoration: BoxDecoration(
                          color: primaryYellow,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // PROJECT FIELD
                  _buildLabel('PROJECT'),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedProjectId,
                    hint: const Text('Select a project'),
                    decoration: _buildInputDecoration(isDark),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isDark ? Colors.white70 : darkNavy.withValues(alpha: 0.7),
                    ),
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.white : darkNavy,
                      fontWeight: FontWeight.w600,
                    ),
                    dropdownColor: isDark ? const Color(0xFF161A22) : Colors.white,
                    items: projects.map((Project project) {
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
                      setState(() {
                        _selectedProjectId = val;
                        _updateTasksForProject();
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // TASK TYPE FIELD
                  _buildLabel('TASK TYPE'),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedTaskId,
                    hint: const Text('Select task'),
                    decoration: _buildInputDecoration(isDark),
                    icon: Icon(
                      Icons.business_center_outlined,
                      color: isDark ? Colors.white70 : darkNavy.withValues(alpha: 0.7),
                    ),
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.white : darkNavy,
                      fontWeight: FontWeight.w600,
                    ),
                    dropdownColor: isDark ? const Color(0xFF161A22) : Colors.white,
                    items: filteredTasks.map((Task task) {
                      return DropdownMenuItem<String>(
                        value: task.id,
                        child: Text(task.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedTaskId = val;
                      });
                    },
                    validator: (value) => value == null ? 'Task selection is required' : null,
                  ),
                  const SizedBox(height: 20),

                  // ROW FOR DURATION AND DATE
                  Row(
                    children: [
                      // TOTAL TIME
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('TOTAL TIME'),
                            TextFormField(
                              controller: _timeController,
                              keyboardType: TextInputType.datetime,
                              style: GoogleFonts.inter(
                                color: isDark ? Colors.white : darkNavy,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _buildInputDecoration(isDark).copyWith(
                                hintText: '00:00',
                                suffixIcon: Icon(
                                  Icons.watch_later_outlined,
                                  color: isDark ? Colors.white70 : darkNavy.withValues(alpha: 0.7),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) return 'Required';
                                final parts = val.split(':');
                                if (parts.length != 2) return 'Format HH:MM';
                                if (int.tryParse(parts[0]) == null || int.tryParse(parts[1]) == null) {
                                  return 'Invalid number';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // DATE
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('DATE'),
                            TextFormField(
                              controller: _dateController,
                              readOnly: true,
                              onTap: () => _selectDate(context),
                              style: GoogleFonts.inter(
                                color: isDark ? Colors.white : darkNavy,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _buildInputDecoration(isDark).copyWith(
                                suffixIcon: Icon(
                                  Icons.calendar_month_outlined,
                                  color: isDark ? Colors.white70 : darkNavy.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ACTIVITIES & NOTES
                  _buildLabel('ACTIVITIES & NOTES'),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.white : darkNavy,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: _buildInputDecoration(isDark).copyWith(
                      hintText: 'Detailed information about my activities',
                      hintStyle: GoogleFonts.inter(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // SAVE ENTRY BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _saveEntry,
                      icon: Icon(
                        Icons.save_rounded,
                        color: darkNavy,
                      ),
                      label: Text(
                        'Save Entry',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: darkNavy,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Inactive Bottom Navigation Bar matching the screens
            _buildBottomNavBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade500,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(bool isDark) {
    return InputDecoration(
      filled: true,
      fillColor: isDark ? const Color(0xFF161A22) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFFCC00), width: 2),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const activeBgColor = Color(0xFFFFCC00);
    final activeTextColor = const Color(0xFF0C253F);
    final inactiveTextColor = isDark ? Colors.grey.shade500 : const Color(0xFF8F9BB3);

    final items = [
      _NavBarItem(index: 0, icon: Icons.access_time_filled_rounded, label: 'Home'),
      _NavBarItem(index: 1, icon: Icons.folder_open_rounded, label: 'Projects'),
      _NavBarItem(index: 2, icon: Icons.settings_rounded, label: 'Settings'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161A22) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items.map((item) {
            final isSelected = item.index == 0;
            return GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 90,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? activeBgColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      color: isSelected ? activeTextColor : inactiveTextColor,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? activeTextColor : inactiveTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavBarItem {
  final int index;
  final IconData icon;
  final String label;
  _NavBarItem({required this.index, required this.icon, required this.label});
}
