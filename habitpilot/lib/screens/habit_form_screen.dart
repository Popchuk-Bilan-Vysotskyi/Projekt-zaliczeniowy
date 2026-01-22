import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitFormScreen extends StatefulWidget {
  final Habit? habit;

  const HabitFormScreen({super.key, this.habit});

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _description;
  List<int> _daysOfWeek = [];
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _name = widget.habit?.name ?? '';
    _description = widget.habit?.description ?? '';
    _daysOfWeek = List.from(widget.habit?.daysOfWeek ?? []);
    _selectedTime = widget.habit?.time;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'Add Habit' : 'Edit Habit'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: ListView(
              shrinkWrap: true,
              children: [
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _name,
                  decoration: const InputDecoration(labelText: 'Habit'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Required' : null,
                  onSaved: (value) => _name = value!,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  onSaved: (value) => _description = value ?? '',
                ),
                const SizedBox(height: 20),
                const Text(
                  'When to remind',
                  style: TextStyle(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(7, (index) {
                    final day = index + 1;
                    final isSelected = _daysOfWeek.contains(day);
                    return FilterChip(
                      label: Text(_dayLabel(day)),
                      selected: isSelected,
                      selectedColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected)
                            _daysOfWeek.add(day);
                          else
                            _daysOfWeek.remove(day);
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _pickTime,
                    child: Text(
                      _selectedTime != null
                          ? 'Time: ${_selectedTime!.format(context)}'
                          : 'Pick Time',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        if (_daysOfWeek.isEmpty || _selectedTime == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please select at least one day and pick a time',
                              ),
                            ),
                          );
                          return;
                        }

                        _formKey.currentState!.save();

                        final habit = Habit(
                          id:
                              widget.habit?.id ??
                              DateTime.now().millisecondsSinceEpoch.toString(),
                          name: _name,
                          description: _description,
                          daysOfWeek: _daysOfWeek,
                          time: _selectedTime,
                        );

                        Navigator.pop(context, habit);
                      }
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dayLabel(int day) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[day - 1];
  }
}
