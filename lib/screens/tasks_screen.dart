import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/tasks_service.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final TasksService _tasksService = TasksService();
  late Future<List<Map<String, dynamic>>> _tasksFuture;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;
    setState(() {
      _tasksFuture = _tasksService.getTasks(userData['tenant_id'], userData['id']);
    });
  }

  Future<void> _pickDate(BuildContext context, Function(DateTime?) onDatePicked) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      onDatePicked(picked);
    }
  }

  Future<void> _addTask() async {
    final l10n = AppLocalizations.of(context)!;
    final titleController = TextEditingController();
    DateTime? selectedDate;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.addTaskTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: l10n.taskTitleLabel),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _pickDate(context, (picked) {
                  setDialogState(() => selectedDate = picked);
                }),
                child: InputDecorator(
                  decoration: InputDecoration(labelText: l10n.dueDateLabel),
                  child: Text(
                    selectedDate == null ? l10n.pickDate : DateFormat('yyyy-MM-dd').format(selectedDate!),
                    style: TextStyle(color: selectedDate == null ? Colors.grey : Colors.black),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  final userData = ref.read(currentUserProvider).value;
                  if (userData != null) {
                    await _tasksService.addTask(
                      userData['tenant_id'],
                      userData['id'],
                      titleController.text,
                      selectedDate,
                    );
                    if (context.mounted) Navigator.pop(context);
                    _loadTasks();
                  }
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tasksTitle)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _tasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final tasks = snapshot.data ?? [];

          if (tasks.isEmpty) {
            return Center(child: Text(l10n.noTasks));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              final isCompleted = task['is_completed'] ?? false;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Checkbox(
                    value: isCompleted,
                    onChanged: (value) async {
                      await _tasksService.toggleTask(task['id'], value!);
                      _loadTasks();
                    },
                  ),
                  title: Text(
                    task['title'] ?? '',
                    style: TextStyle(
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                      color: isCompleted ? Colors.grey : Colors.black,
                    ),
                  ),
                  subtitle: task['due_date'] != null
                      ? Text(l10n.dueDate(DateFormat('yyyy-MM-dd').format(DateTime.parse(task['due_date']))))
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await _tasksService.deleteTask(task['id']);
                      _loadTasks();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}