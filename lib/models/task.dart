import 'package:hive_flutter/hive_flutter.dart';
part 'task.g.dart';

@HiveType(typeId: 0)

class Task {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String description;
  @HiveField(3)
  DateTime date;
  @HiveField(4)
  String category;
  @HiveField(5)
  bool isCompleted;
  @HiveField(6)
  String color;
  @HiveField(7)
  int priority; 

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.category,
    this.isCompleted = false,
    this.color = '#4CAF50',
    this.priority = 2,
  });

  Task copyWith({
    String? title,
    String? description,
    DateTime? date,
    String? category,
    bool? isCompleted,
    String? color,
    int? priority,
  })
  {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      color: color ?? this.color,
      priority: priority ?? this.priority,
    );
  }
}