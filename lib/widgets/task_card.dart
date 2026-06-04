import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  bool get _isOverdue => !task.isCompleted && task.date.isBefore(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final priorityColor = task.priority == 3 ? Colors.red : task.priority == 2 ? Colors.orange : Colors.green;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: _isOverdue ? Colors.red.withOpacity(0.1) : null,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: GestureDetector(
          onTap: onToggle,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: task.isCompleted ? Colors.green : Colors.grey, width: 2.5),
              color: task.isCompleted ? Colors.green : Colors.transparent,
            ),
            child: task.isCompleted ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
          ),
        ),
        title: Row(
          children: [
            Expanded(child: Text(
              task.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                color: task.isCompleted ? Colors.grey : null,
              ),
            )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: priorityColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                task.priority == 3 ? "High" : task.priority == 2 ? "Med" : "Low",
                style: TextStyle(fontSize: 12, color: priorityColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(int.parse(task.color.replaceFirst('#', '0xff'))).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    task.category,
                    style: TextStyle(color: Color(int.parse(task.color.replaceFirst('#', '0xff'))), fontSize: 12),
                  ),
                ),
                const Spacer(),
                Text(
                  "${task.date.day.toString().padLeft(2,'0')}/${task.date.month.toString().padLeft(2,'0')}/${task.date.year}",
                  style: TextStyle(
                    fontSize: 13,
                    color: _isOverdue ? Colors.red : Colors.grey,
                    fontWeight: _isOverdue ? FontWeight.bold : null,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}