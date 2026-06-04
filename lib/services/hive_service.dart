import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../models/subscription.dart';

class HiveService {
  static const String tasksBox = 'tasksBox';
  static const String usersBox = 'usersBox';
 
  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(SubscriptionAdapter());
    
    await Hive.openBox<Task>(tasksBox);
    await Hive.openBox<User>(usersBox);
  }

  // Tasks
  Box<Task> getTasksBox() => Hive.box<Task>(tasksBox);

  Future<void> addTask(Task task) async => await getTasksBox().put(task.id, task);
  Future<void> updateTask(Task task) async => await getTasksBox().put(task.id, task);
  Future<void> deleteTask(String id) async => await getTasksBox().delete(id);

  List<Task> getAllTasks() {
    return getTasksBox().values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Users
  Box<User> getUsersBox() => Hive.box<User>(usersBox);

  Future<void> registerUser(User user) async {
    await getUsersBox().put(user.id, user);
  }

  User? getUserByEmail(String email) {
    try {
      return getUsersBox().values.firstWhere((user) => user.email == email);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateUser(User user) async {
    await getUsersBox().put(user.id, user);
  }
}