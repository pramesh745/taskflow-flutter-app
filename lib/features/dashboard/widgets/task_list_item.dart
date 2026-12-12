import "package:flutter/widgets.dart";
import "package:material_ui/material_ui.dart";
import 'package:taskflow/models/task_model.dart';
import "package:provider/provider.dart";
import "package:taskflow/providers/task_provider.dart";
import 'package:taskflow/features/tasks/screens/add_task_screen.dart';
import 'package:taskflow/features/tasks/screens/task_details_screen.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  const TaskListItem({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: (){
      Navigator.push(context, MaterialPageRoute(builder: (context)=> TaskDetailsScreen(task: task)));
    },
      child: Card(
        color: Colors.white,
        elevation: 0,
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
              Text(
                "Priority: ${task.priority.name.toUpperCase()}",
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
      
              const SizedBox(height: 15),
      
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Due Date: ${task.dueDate.day}/${task.dueDate.month}/ ${task.dueDate.year}"
                        .toUpperCase(),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
      
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddTaskScreen(task: task),
                        ),
                      );
                    },
                    child: Text("Edit"),
                  ),
      
                  if (task.status == TaskStatus.pending)
                    ElevatedButton(
                      onPressed: () {
                        context.read<TaskProvider>().startTask(task.id);
                      },
                      child: const Text("Start Task"),
                    ),
      
                  if (task.status == TaskStatus.inProgress)
                    ElevatedButton(
                      onPressed: () {
                        context.read<TaskProvider>().completeTask(task.id);
                      },
                      child: const Text("Complete Task"),
                    ),
      
                  if (task.status == TaskStatus.completed)
                    TextButton(
                      onPressed: () {
                        debugPrint("Delete button clicked");
                        _showDeleteConfirmation(context);
                      },
                      child: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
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
              onPressed: () {
                taskProvider.deleteTask(task.id);
                Navigator.pop(dialogContext);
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
}
