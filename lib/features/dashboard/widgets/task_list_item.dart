import "package:material_ui/material_ui.dart";
import 'package:taskflow/models/task_model.dart';
import "package:provider/provider.dart";
import "package:taskflow/providers/task_provider.dart";
import 'package:taskflow/features/tasks/screens/task_details_screen.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  const TaskListItem({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskDetailsScreen(task: task),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _buildStatusBadge(task.status),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                task.description,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),

              const SizedBox(height: 12),
              _buildPriorityBadge(task.priority),

              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            "Due Date: ${task.dueDate.day}/${task.dueDate.month}/ ${task.dueDate.year}"
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (task.status == TaskStatus.pending)
                    ElevatedButton(
                      style: ButtonStyle(
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all(
                          Colors.blueAccent,
                        ),
                        foregroundColor: WidgetStatePropertyAll(Colors.white),
                        padding: WidgetStatePropertyAll(
                          const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                      onPressed: () async {
                        try {
                          await context.read<TaskProvider>().startTask(task.id);
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Unable to start task. Please try again.",
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text("Start Task"),
                    ),

                  if (task.status == TaskStatus.inProgress)
                    ElevatedButton(
                      style: ButtonStyle(
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all(Colors.green),
                        foregroundColor: WidgetStatePropertyAll(Colors.white),
                        padding: WidgetStatePropertyAll(
                          const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                      onPressed: () async {
                        try {
                          await context.read<TaskProvider>().completeTask(
                            task.id,
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Unable to complete task. Please try again.",
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text("Complete Task"),
                    ),

                  if (task.status == TaskStatus.completed)
                    OutlinedButton(
                      style: ButtonStyle(
                        padding: WidgetStatePropertyAll(
                          const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        foregroundColor: WidgetStatePropertyAll(Colors.red),
                        side: WidgetStatePropertyAll(
                          BorderSide(color: Colors.red),
                        ),
                      ),
                      onPressed: () {
                        debugPrint("Delete button clicked");
                        _showDeleteConfirmation(context);
                      },
                      child: const Text("Delete"),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    debugPrint("Opening delete confirmation dialog");

    final taskProvider = context.read<TaskProvider>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Delete Task?"),
          content: Text("Are you sure you want to delete ${task.title}?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () async {
                try {
                  await taskProvider.deleteTask(task.id);

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Unable to delete task. Please try again."),
                    ),
                  );
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusBadge(TaskStatus status) {
    Color color;

    switch (status) {
      case TaskStatus.pending:
        color = Colors.orange;
        break;

      case TaskStatus.inProgress:
        color = Colors.purple;
        break;

      case TaskStatus.completed:
        color = Colors.green;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status == TaskStatus.inProgress
            ? "In Progress"
            : status.name.toUpperCase()[0] + status.name.substring(1),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(TaskPriority priority) {
    Color color;

    switch (priority) {
      case TaskPriority.high:
        color = Colors.red;
        break;

      case TaskPriority.medium:
        color = Colors.orange;
        break;

      case TaskPriority.low:
        color = Colors.green;
        break;
    }
    return Row(
      children: [
        Text("Priority:", style: TextStyle(fontSize: 12)),
        Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            priority.name.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
