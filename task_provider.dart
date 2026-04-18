// lib/providers/task_provider.dart - State management con Provider

import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../data/database_helper.dart';
import 'package:uuid/uuid.dart';

class TaskProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  final _uuid = const Uuid();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String _filterStatus = 'all'; // 'all', 'todo', 'inProgress', 'done'

  List<Task> get tasks => _filteredTasks;
  bool get isLoading => _isLoading;
  String get filterStatus => _filterStatus;

  List<Task> get _filteredTasks {
    switch (_filterStatus) {
      case 'todo':
        return _tasks.where((t) => t.status == TaskStatus.todo).toList();
      case 'inProgress':
        return _tasks.where((t) => t.status == TaskStatus.inProgress).toList();
      case 'done':
        return _tasks.where((t) => t.status == TaskStatus.done).toList();
      default:
        return _tasks;
    }
  }

  int get todoCount => _tasks.where((t) => t.status == TaskStatus.todo).length;
  int get inProgressCount => _tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get doneCount => _tasks.where((t) => t.status == TaskStatus.done).length;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    _tasks = await _db.getAllTasks();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask({
    required String title,
    String description = '',
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      priority: priority,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );

    await _db.insertTask(task);
    _tasks.insert(0, task);
    notifyListeners();
  }

  Future<void> updateTaskStatus(String id, TaskStatus newStatus) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    _tasks[index].status = newStatus;
    await _db.updateTask(_tasks[index]);
    notifyListeners();
  }

  Future<void> updateTask(Task updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index == -1) return;

    _tasks[index] = updatedTask;
    await _db.updateTask(updatedTask);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _db.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void setFilter(String status) {
    _filterStatus = status;
    notifyListeners();
  }
}
