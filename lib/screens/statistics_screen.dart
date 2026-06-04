import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          final total = provider.allTasks.length;
          final completed = provider.completedTasks.length;
          final pending = provider.pendingTasks.length;
          final progress = total == 0 ? 0.0 : completed / total;

          final priorityData = _getPriorityData(provider.allTasks);
          final categoryData = _getCategoryData(provider.allTasks);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total', total.toString(), Icons.task_alt, Colors.indigo)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Completed', completed.toString(), Icons.check_circle, Colors.green)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Pending', pending.toString(), Icons.pending, Colors.orange)),
                  ],
                ),

                const SizedBox(height: 24),

                Center(
                  child: SizedBox(
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 18,
                          backgroundColor: Colors.grey.shade300,
                          color: Colors.deepPurple,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold)),
                            const Text('Completed', style: TextStyle(fontSize: 16, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),
                const Text('Priority Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: PieChart(PieChartData(sections: priorityData, centerSpaceRadius: 40, sectionsSpace: 2)),
                ),

                const SizedBox(height: 32),
                const Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 240,
                  child: BarChart(BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: categoryData.isEmpty ? 10 : categoryData.values.reduce((a, b) => a > b ? a : b).toDouble() + 2,
                    barGroups: _buildBarGroups(categoryData),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const categories = ['General', 'Work', 'Study', 'Health', 'Sport', 'Shopping', 'Other'];
                            if (value.toInt() >= 0 && value.toInt() < categories.length) {
                              return Text(categories[value.toInt()], style: const TextStyle(fontSize: 10));
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                  )),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _getPriorityData(List<Task> tasks) {
    int low = tasks.where((t) => t.priority == 1).length;
    int medium = tasks.where((t) => t.priority == 2).length;
    int high = tasks.where((t) => t.priority == 3).length;

    return [
      PieChartSectionData(color: Colors.green, value: low.toDouble(), title: low > 0 ? 'Low' : '', radius: 80),
      PieChartSectionData(color: Colors.orange, value: medium.toDouble(), title: medium > 0 ? 'Med' : '', radius: 80),
      PieChartSectionData(color: Colors.red, value: high.toDouble(), title: high > 0 ? 'High' : '', radius: 80),
    ];
  }

  Map<String, int> _getCategoryData(List<Task> tasks) {
    final map = <String, int>{};
    for (var task in tasks) {
      map[task.category] = (map[task.category] ?? 0) + 1;
    }
    return map;
  }

  List<BarChartGroupData> _buildBarGroups(Map<String, int> categoryData) {
    final categories = ['General', 'Work', 'Study', 'Health', 'Sport', 'Shopping', 'Other'];
    List<BarChartGroupData> bars = [];

    for (int i = 0; i < categories.length; i++) {
      final count = categoryData[categories[i]] ?? 0;
      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: count.toDouble(),
              color: Colors.deepPurple,
              width: 22,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
            ),
          ],
        ),
      );
    }
    return bars;
  }
}