import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/models/task_model.dart';
import 'package:taskflow/providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;
  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  bool _isSaving = false;

  DateTime? selectedDueDate;
  TaskPriority selectedPriority = TaskPriority.medium;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    final existingTask = widget.task;

    if (existingTask != null) {
      titleController.text = existingTask.title;
      descriptionController.text = existingTask.description;
      selectedPriority = existingTask.priority;
      selectedDueDate = existingTask.dueDate;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? "Create New Task" : "Edit Task"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Task Title',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter a task title";
                    }
                    return null;
                  },
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Enter task title',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Description",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: "Enter task description",
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Task Priority",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),
                DropdownButtonFormField<TaskPriority>(
                  initialValue: selectedPriority,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Select Priority",
                  ),

                  items: TaskPriority.values.map((priority) {
                    return DropdownMenuItem<TaskPriority>(
                      value: priority,
                      child: Text(priority.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPriority = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  "Due Date",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  onPressed: _selectDueDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    selectedDueDate == null
                        ? "Select Due Date"
                        : "${selectedDueDate!.day}/${selectedDueDate!.month}/${selectedDueDate!.year}",
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  onPressed: _isSaving ? null : _saveTask,
                  child: Text(
                    _isSaving
                        ? "Saving..."
                        : widget.task == null
                        ? "Save Task"
                        : "Update Task",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? today,
      firstDate: today,
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDueDate = pickedDate;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDueDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a due date")));
      return;
    }

    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final taskProvider = context.read<TaskProvider>();

      if (widget.task == null) {
        await taskProvider.addTask(
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          priority: selectedPriority,
          dueDate: selectedDueDate!,
        );
      } else {
        await taskProvider.updateTask(
          id: widget.task!.id,
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          priority: selectedPriority,
          dueDate: selectedDueDate!,
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to save task. Please try again")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
