import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task;

  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  late String _selectedCategory;
  late String _selectedColor;
  late DateTime _selectedDate;
  late int _priority;

  final List<String> _categories = ["General", "Work", "Study", "Health", "Sport", "Shopping", "Other"];
  final List<String> _colors = ['#4CAF50', '#2196F3', '#FF9800', '#F44336', '#9C27B0', '#673AB7'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _selectedCategory = widget.task.category;
    _selectedColor = widget.task.color;
    _selectedDate = widget.task.date;
    _priority = widget.task.priority;
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Task')),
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
              subtitle: Text("${_selectedDate.day.toString().padLeft(2,'0')}/${_selectedDate.month.toString().padLeft(2,'0')}/${_selectedDate.year}"),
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
                onSelected: (selected) => selected ? setState(() => _selectedCategory = cat) : null,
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
                onPressed: () {
                  if (_titleController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter task title')));
                    return;
                  }
                  final updatedTask = widget.task.copyWith(
                    title: _titleController.text,
                    description: _descriptionController.text,
                    date: _selectedDate,
                    category: _selectedCategory,
                    color: _selectedColor,
                    priority: _priority,
                  );
                  Provider.of<TaskProvider>(context, listen: false).updateTask(updatedTask);
                  Navigator.pop(context);
                },
                child: const Text('Save Changes', style: TextStyle(fontSize: 18)),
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

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}