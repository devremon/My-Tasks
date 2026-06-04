import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../services/hive_service.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class TaskProvider with ChangeNotifier {
  final HiveService _hiveService = HiveService();
  List<Task> _tasks = [];

  List<Task> get allTasks => _tasks;
  List<Task> get completedTasks => _tasks.where((task) => task.isCompleted).toList();
  List<Task> get pendingTasks => _tasks.where((task) => !task.isCompleted).toList();

  Future<void> loadTasks() async {
    _tasks = _hiveService.getAllTasks();
    notifyListeners();
  }

  Future<bool> canAddNewTask(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    int currentTaskCount = _tasks.length;
    if (currentTaskCount < 3) {
      return true;
    }
    if (user != null && 
        user.subscription != null && 
        user.subscription!.isValid) {
      return true;
    }
    return false;
  }

  Future<void> addTask(Task task, BuildContext context) async {
    await _hiveService.addTask(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _hiveService.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _hiveService.deleteTask(id);
    await loadTasks();
  }
  Future<void> toggleComplete(String id) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == id);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await updateTask(updatedTask);
    }
  }
}