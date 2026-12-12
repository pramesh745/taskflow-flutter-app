import 'package:flutter/material.dart';
import 'package:taskflow/models/task_model.dart';

class TaskProvider extends ChangeNotifier {


  TaskSortOption _sortOption = TaskSortOption.priority;

  String _searchQuery = "";
  TaskStatus? _statusFilter;

  final List<Task> _tasks = [
    Task(
      id: "1",
      title: "Complete Flutter UI",
      description: "Build the TaskFlow dashboard",
      status: TaskStatus.pending,
      priority: TaskPriority.high,
      dueDate: DateTime.now(),
    ),
    Task(
      id: "2",
      title: "Learn Provider",
      description: "Understand ChangeNotifier",
      status: TaskStatus.inProgress,
      priority: TaskPriority.medium,
      dueDate: DateTime.now(),
    ),
    Task(
      id: "3",
      title: "Create GitHub repository",
      description: "Upload the project source code",
      status: TaskStatus.completed,
      priority: TaskPriority.low,
      dueDate: DateTime.now(),
    ),
  ];

  List<Task> get tasks => List.unmodifiable(_tasks);
  int get totalTasks => _tasks.length;
  int get completedTasks =>
      _tasks.where((task) => task.status == TaskStatus.completed).length;

  int get pendingTasks =>
      _tasks.where((task) => task.status == TaskStatus.pending).length;

  int get inProgressTasks =>
      _tasks.where((task) => task.status == TaskStatus.inProgress).length;

  int get highPriorityTasks =>
      tasks.where((task) => task.priority == TaskPriority.high).length;

  double get completionPercentage {
    if (_tasks.isEmpty) return 0;

    return completedTasks / totalTasks;
  }

  List<Task> get filteredTasks {
    return _tasks.where((task) {
      final matchesSearch =
          task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus =
          _statusFilter == null || task.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  List<Task> get sortedTasks{
    final result = filteredTasks;

    switch(_sortOption){
      case TaskSortOption.priority:
      result.sort((a,b){
        return b.priority.index.compareTo(a.priority.index);
      });
      break;

      case TaskSortOption.dueDateAscending:
      result.sort((a,b){
        return a.dueDate.compareTo(b.dueDate);
      });
      break;

      case TaskSortOption.dueDateDescending:
      result.sort((a,b){
        return b.dueDate.compareTo(a.dueDate);
      });
      break;
    }
    return result;
  }


  void toggleTaskStatus(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) return;

    final task = _tasks[index];

    final newStatus = task.status == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;

    _tasks[index] = task.copyWith(status: newStatus);

    notifyListeners();
  }

  void startTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) return;

    final task = _tasks[index];

    if (task.status != TaskStatus.pending) return;

    _tasks[index] = task.copyWith(status: TaskStatus.inProgress);
    notifyListeners();
  }

  void completeTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) return;

    final task = _tasks[index];

    if (task.status != TaskStatus.inProgress) return;

    _tasks[index] = task.copyWith(status: TaskStatus.completed);
    notifyListeners();
  }

  void addTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
  }) {
    final newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      status: TaskStatus.pending,
      priority: priority,
      dueDate: dueDate,
    );

    _tasks.add(newTask);
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void updateTask({
    required String id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
  }) {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) {
      return;
    }

    _tasks[index] = _tasks[index].copyWith(
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
    );
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void updateStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }


  void updateSortOption(TaskSortOption option){
    _sortOption = option;
    notifyListeners();
  }
}
