import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/location_reminder.dart';
import '../../../domain/entities/task_item.dart';
import '../../providers/reminders_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/task_item_widget.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  final String reminderId;

  const TaskListScreen({super.key, required this.reminderId});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  final _taskController = TextEditingController();
  final _uuid = const Uuid();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  LocationReminder? _getReminder(List<LocationReminder> reminders) {
    try {
      return reminders.firstWhere((r) => r.id == widget.reminderId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _addTask(LocationReminder reminder) async {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;

    final updatedTasks = [
      ...reminder.tasks,
      TaskItem(id: _uuid.v4(), title: title, createdAt: DateTime.now()),
    ];
    await ref
        .read(remindersProvider.notifier)
        .updateReminder(reminder.copyWith(tasks: updatedTasks));
    _taskController.clear();
  }

  Future<void> _toggleTask(LocationReminder reminder, TaskItem task) async {
    final updatedTasks = reminder.tasks
        .map((t) => t.id == task.id ? t.copyWith(isCompleted: !t.isCompleted) : t)
        .toList();
    await ref
        .read(remindersProvider.notifier)
        .updateReminder(reminder.copyWith(tasks: updatedTasks));
  }

  Future<void> _deleteTask(LocationReminder reminder, String taskId) async {
    final updatedTasks = reminder.tasks.where((t) => t.id != taskId).toList();
    await ref
        .read(remindersProvider.notifier)
        .updateReminder(reminder.copyWith(tasks: updatedTasks));
  }

  Future<void> _resetAll(LocationReminder reminder) async {
    final updatedTasks =
        reminder.tasks.map((t) => t.copyWith(isCompleted: false)).toList();
    await ref
        .read(remindersProvider.notifier)
        .updateReminder(reminder.copyWith(tasks: updatedTasks));
  }

  @override
  Widget build(BuildContext context) {
    final remindersAsync = ref.watch(remindersProvider);

    return remindersAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (reminders) {
        final reminder = _getReminder(reminders);

        if (reminder == null) {
          return const Scaffold(
            body: Center(child: Text('Location not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: _AppBarTitle(reminder: reminder),
            actions: [
              if (reminder.tasks.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Reset all',
                  onPressed: () => _resetAll(reminder),
                ),
              IconButton(
                icon: const Icon(Icons.message_outlined),
                tooltip: 'Auto message',
                onPressed: () =>
                    context.push('/location/${reminder.id}/message'),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit location',
                onPressed: () =>
                    context.push('/edit-location/${reminder.id}'),
              ),
            ],
          ),
          body: reminder.tasks.isEmpty
              // ignore: prefer_const_constructors
              ? EmptyStateWidget(
                  icon: Icons.checklist,
                  title: 'No tasks yet',
                  subtitle:
                      'Add tasks that will appear when you arrive at this location.',
                )
              : ListView.separated(
                  padding:
                      const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: reminder.tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final task = reminder.tasks[index];
                    return TaskItemWidget(
                      task: task,
                      onToggle: () => _toggleTask(reminder, task),
                      onDelete: () => _deleteTask(reminder, task.id),
                    );
                  },
                ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      hintText: 'New task…',
                      prefixIcon: Icon(Icons.add_task),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _addTask(reminder),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _addTask(reminder),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AppBarTitle extends StatelessWidget {
  final LocationReminder reminder;
  const _AppBarTitle({required this.reminder});

  @override
  Widget build(BuildContext context) {
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withAlpha(153);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(reminder.name,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(
          '${reminder.completedTaskCount}/${reminder.tasks.length} completed',
          style: TextStyle(
            fontSize: 12,
            color: subtitleColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
