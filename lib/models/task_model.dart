enum TaskStatus { pending, inProgress, completed }

enum TaskPriority { low, medium, high }

enum TaskSortOption { priority, dueDateAscending, dueDateDescending }

class Task {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime dueDate;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
  });

  Task copyWith({
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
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

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "description": description,
      "status": status.name,
      "priority": priority.name,
      "dueDate": dueDate.toIso8601String(),
    };
  }

  factory Task.fromMap(String id, Map<String, dynamic> map) {
    return Task(
      id: id,
      title: map["title"] as String,
      description: map["description"] as String,
      status: TaskStatus.values.byName(map["status"] as String),
      priority: TaskPriority.values.byName(map["priority"] as String),
      dueDate: DateTime.parse(map["dueDate"] as String),
    );
  }
}
