import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:taskflow/models/task_model.dart';
import 'package:taskflow/services/firestore_service.dart';

class TaskProvider extends ChangeNotifier {
  final FirestoreService _fireStoreService = FirestoreService();
  StreamSubscription<List<Task>>? _tasksSubscription;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TaskSortOption _sortOption = TaskSortOption.priority;

  String _searchQuery = "";
  TaskStatus? _statusFilter;

  final List<Task> _tasks = [];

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

  List<Task> get sortedTasks {
    final result = filteredTasks;

    switch (_sortOption) {
      case TaskSortOption.priority:
        result.sort((a, b) {
          return b.priority.index.compareTo(a.priority.index);
        });
        break;

      case TaskSortOption.dueDateAscending:
        result.sort((a, b) {
          return a.dueDate.compareTo(b.dueDate);
        });
        break;

      case TaskSortOption.dueDateDescending:
        result.sort((a, b) {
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

  Future<void> startTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) {
      return;
    }

    final task = _tasks[index];

    if (task.status != TaskStatus.pending) return;

    final updatedTask = task.copyWith(status: TaskStatus.inProgress);

    await _fireStoreService.updateTask(updatedTask);

    _tasks[index] = updatedTask;

    notifyListeners();
  }

  Future<void> completeTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) return;

    final task = _tasks[index];

    if (task.status != TaskStatus.inProgress) return;

    final updatedTask = task.copyWith(status: TaskStatus.completed);

    await _fireStoreService.updateTask(updatedTask);

    _tasks[index] = updatedTask;

    notifyListeners();
  }

  Future<void> addTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
  }) async {
    final newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      status: TaskStatus.pending,
      priority: priority,
      dueDate: dueDate,
    );

    await _fireStoreService.addTask(newTask);
  }

  Future<void> deleteTask(String id) async {
    await _fireStoreService.deleteTask(id);

    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  Future<void> updateTask({
    required String id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
  }) async {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) {
      return;
    }

    final updatedTask = _tasks[index].copyWith(
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
    );

    await _fireStoreService.updateTask(updatedTask);

    _tasks[index] = updatedTask;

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

  void updateSortOption(TaskSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void listenToTasks() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _tasksSubscription?.cancel();

    _tasksSubscription = _fireStoreService.getTasksStream().listen(
      (loadedTasks) {
        _tasks.clear();
        _tasks.addAll(loadedTasks);
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = "Unable to listen to tasks. Please try again.";
        debugPrint("Error listening to tasks: $error");
        notifyListeners();
      },
    );
  }

  Future<void> loadTasks() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final loadedTasks = await _fireStoreService.getTasks();

      _tasks.clear();
      _tasks.addAll(loadedTasks);
    } catch (e) {
      _errorMessage = "Unable to load task. Please try again.";
      debugPrint("Error loading tasks: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void stopListeningToTasks(){
    _tasksSubscription?.cancel();
    _tasksSubscription = null;
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }

}
