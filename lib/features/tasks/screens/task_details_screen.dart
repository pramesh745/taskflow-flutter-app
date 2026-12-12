import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/screens/add_task_screen.dart';
import 'package:taskflow/models/task_model.dart';
import 'package:taskflow/providers/task_provider.dart';

class TaskDetailsScreen extends StatelessWidget {
  final Task task;
  const TaskDetailsScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final currentTask = context.watch<TaskProvider>().tasks.firstWhere(
      (item) => item.id == task.id,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentTask.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 15),
            Text(currentTask.description),

            const SizedBox(height: 25),

            Text(
              "Status: ${currentTask.status.name.toUpperCase()}",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 15),

            Text(
              "Priority: ${currentTask.priority.name.toUpperCase()}",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 25),

            Text(
              "Due Date: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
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

                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          title: const Text(
                            "Are you sure want to delete this task?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                              },
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () {
                                context.read<TaskProvider>().deleteTask(
                                  currentTask.id,
                                );
                                Navigator.pop(dialogContext);
                                Navigator.pop(context);
                              },
                              child: const Text("Delete"),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  child: Text("Delete Task"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
