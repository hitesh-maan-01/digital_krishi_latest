import 'package:flutter/material.dart';

enum WorkStatus { available, busy, offline }

class Labourer {
  final String id;
  final String name;
  final String location;
  final String workType;
  final double dailyWage;
  final double rating;
  final String experience;
  final String phone;
  final bool isVerified;

  // New Professional Features
  final bool isContractor;
  final int groupSize;
  final WorkStatus status;

  Labourer({
    required this.id,
    required this.name,
    required this.location,
    required this.workType,
    required this.dailyWage,
    required this.rating,
    required this.experience,
    required this.phone,
    this.isVerified = false,
    this.isContractor = false,
    this.groupSize = 1,
    this.status = WorkStatus.available,
  });

  Color get statusColor {
    switch (status) {
      case WorkStatus.available:
        return Colors.green;
      case WorkStatus.busy:
        return Colors.orange;
      case WorkStatus.offline:
        return Colors.grey;
    }
  }
}
