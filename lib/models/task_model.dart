enum TaskStatus{
  pending,
  inProgress,
  completed
}

enum TaskPriority{
  low,
  medium,
  high
}

enum TaskSortOption{
  priority,
  dueDateAscending,
  dueDateDescending
}

class Task{
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime dueDate;

  
  Task({required this.id,
        required this.title,
        required this.description,
        required this.status,
        required this.priority,
        required this.dueDate});


Task copyWith({
  String? title,
  String? description,
  TaskStatus? status,
  TaskPriority? priority,
  DateTime? dueDate
}) {
  return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
    );
}
}