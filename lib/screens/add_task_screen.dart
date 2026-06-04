import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import 'subscription_screen.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = "General";
  String _selectedColor = '#4CAF50';
  DateTime _selectedDate = DateTime.now();
  int _priority = 2;

  final List<String> _categories = ["General", "Work", "Study", "Health", "Sport", "Shopping", "Other"];
  final List<String> _colors = ['#4CAF50', '#2196F3', '#FF9800', '#F44336', '#9C27B0', '#673AB7'];

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _addTask() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final canAdd = await taskProvider.canAddNewTask(context);

    if (!canAdd) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
      );
      return;
    }

    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter task title')),
      );
      return;
    }

    final task = Task(
      id: const Uuid().v4(),
      title: _titleController.text,
      description: _descriptionController.text,
      date: _selectedDate,
      category: _selectedCategory,
      color: _selectedColor,
      priority: _priority,
    );

    await taskProvider.addTask(task, context);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Task')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Task Title', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),

            ListTile(
              title: const Text('Due Date'),
              subtitle: Text("${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}"),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            
            const SizedBox(height: 20),
            const Text('Priority', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Row(
              children: [
                _buildPriorityChip(1, "Low", Colors.green),
                _buildPriorityChip(2, "Medium", Colors.orange),
                _buildPriorityChip(3, "High", Colors.red),
              ],
            ),

            const SizedBox(height: 20),
            const Text('Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: _categories.map((cat) => ChoiceChip(
                label: Text(cat),
                selected: _selectedCategory == cat,
                onSelected: (sel) => sel ? setState(() => _selectedCategory = cat) : null,
              )).toList(),
            ),

            const SizedBox(height: 20),
            const Text('Color', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 12,
              children: _colors.map((color) => GestureDetector(
                onTap: () => setState(() => _selectedColor = color),
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Color(int.parse(color.replaceFirst('#', '0xff'))),
                    shape: BoxShape.circle,
                    border: _selectedColor == color ? Border.all(color: Colors.black, width: 3) : null,
                  ),
                ),
              )).toList(),
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _addTask,
                child: const Text('Add Task', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildPriorityChip(int value, String label, Color color) {
    return ChoiceChip(
      label: Text(label),
      selected: _priority == value,
      onSelected: (selected) => selected ? setState(() => _priority = value) : null,
      selectedColor: color.withOpacity(0.3),
    );
  }
}