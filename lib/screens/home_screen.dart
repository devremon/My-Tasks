import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'welcome_screen.dart';
import '../widgets/task_card.dart';
import 'subscription_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isGuest;
  const HomeScreen({super.key, this.isGuest = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = "all"; // all, pending, completed
  String _searchQuery = "";
  String _sortBy = "date"; // date, priority, title

  Future<void> _addNewTask() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final canAdd = await taskProvider.canAddNewTask(context);

    if (canAdd) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddTaskScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('My Tasks', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            if (widget.isGuest) ...[
              const SizedBox(width: 8),
              const Chip(
                label: Text('Guest', style: TextStyle(fontSize: 12)),
                backgroundColor: Colors.orange,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
              ),
            ],
          ],
        ),
        centerTitle: true,
        actions: [
          // Theme Toggle Button
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  color: Colors.white,
                ),
                onPressed: () => themeProvider.toggleTheme(),
                tooltip: 'Toggle Theme',
              );
            },
          ),

          if (!widget.isGuest)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: () => _showLogoutDialog(context),
            ),

          if (widget.isGuest)
            IconButton(
              icon: const Icon(Icons.login, color: Colors.green),
              tooltip: 'Sign In',
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (route) => false,
                );
              },
            ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          List<Task> displayedTasks = List.from(provider.allTasks);

          // Filter
          if (_filter == "pending") {
            displayedTasks = provider.pendingTasks;
          } else if (_filter == "completed") {
            displayedTasks = provider.completedTasks;
          }

          // Search
          if (_searchQuery.isNotEmpty) {
            displayedTasks = displayedTasks.where((task) {
              final titleMatch = task.title.toLowerCase().contains(_searchQuery.toLowerCase());
              final descMatch = task.description.toLowerCase().contains(_searchQuery.toLowerCase());
              return titleMatch || descMatch;
            }).toList();
          }

          // Sorting
          if (_sortBy == "date") {
            displayedTasks.sort((a, b) => b.date.compareTo(a.date));
          } else if (_sortBy == "priority") {
            displayedTasks.sort((a, b) => b.priority.compareTo(a.priority));
          } else if (_sortBy == "title") {
            displayedTasks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
          }

          return Column(
            children: [
              // Statistics
              Padding(
                padding: const EdgeInsets.all(12),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat("Total", provider.allTasks.length.toString(), Icons.task_alt),
                        _buildStat("Done", provider.completedTasks.length.toString(), Icons.check_circle),
                        _buildStat(
                          "${provider.allTasks.isEmpty ? 0 : ((provider.completedTasks.length / provider.allTasks.length) * 100).round()}%",
                          "Progress",
                          Icons.trending_up,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Search Field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search tasks...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value.trim());
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilterChip(
                      label: const Text("All"),
                      selected: _filter == "all",
                      onSelected: (_) => setState(() => _filter = "all"),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text("Pending"),
                      selected: _filter == "pending",
                      onSelected: (_) => setState(() => _filter = "pending"),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text("Completed"),
                      selected: _filter == "completed",
                      onSelected: (_) => setState(() => _filter = "completed"),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: displayedTasks.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No tasks found', style: TextStyle(fontSize: 20)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: displayedTasks.length,
                        itemBuilder: (context, index) {
                          final task = displayedTasks[index];
                          return TaskCard(
                            task: task,
                            onEdit: () => Navigator.push(
                                context, MaterialPageRoute(builder: (_) => EditTaskScreen(task: task))),
                            onDelete: () => _showDeleteDialog(context, provider, task),
                            onToggle: () => provider.toggleComplete(task.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewTask,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStat(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.indigo),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context, TaskProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.deleteTask(task.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}