import 'package:flutter/material.dart';
import '../models/habit.dart';
import 'habit_form_screen.dart';

class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  final List<Habit> _habits = [];

  void _addHabit(Habit habit) {
    setState(() {
      _habits.add(habit);
    });
  }

  void _updateHabit(Habit updatedHabit) {
    setState(() {
      final index = _habits.indexWhere((h) => h.id == updatedHabit.id);
      if (index != -1) {
        _habits[index] = updatedHabit;
      }
    });
  }

  void _deleteHabit(String id) {
    setState(() {
      _habits.removeWhere((h) => h.id == id);
    });
  }

  String _formatDaysAndTime(Habit habit) {
    if (habit.daysOfWeek.isEmpty) return '';
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayStr = habit.daysOfWeek.map((d) => days[d - 1]).join(', ');
    final timeStr = habit.time != null
        ? ', ${habit.time!.format(context)}'
        : '';
    return dayStr + timeStr;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HabitPilot')),
      body: Center(
        child: _habits.isEmpty
            ? Image.asset('habit.png', height: 300)
            : Padding(
                padding: const EdgeInsets.all(16),
                child: ListView.separated(
                  itemCount: _habits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final habit = _habits[index];
                    return Card(
                      color: Colors.green,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        title: Text(
                          habit.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (habit.description.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  habit.description,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            if (habit.daysOfWeek.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _formatDaysAndTime(habit),
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.white),
                          onPressed: () => _deleteHabit(habit.id),
                        ),
                        onTap: () async {
                          final updated = await Navigator.push<Habit>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HabitFormScreen(habit: habit),
                            ),
                          );
                          if (updated != null) _updateHabit(updated);
                        },
                      ),
                    );
                  },
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newHabit = await Navigator.push<Habit>(
            context,
            MaterialPageRoute(builder: (_) => const HabitFormScreen()),
          );
          if (newHabit != null) _addHabit(newHabit);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
