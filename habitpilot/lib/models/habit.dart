import 'package:flutter/material.dart';

class Habit {
  final String id;
  String name;
  String description;
  List<int> daysOfWeek;
  TimeOfDay? time;

  Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.daysOfWeek,
    this.time,
  });
}
