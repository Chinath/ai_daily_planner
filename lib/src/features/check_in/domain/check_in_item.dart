import 'package:flutter/material.dart';

class CheckInItem {
  const CheckInItem({
    required this.id,
    required this.title,
    required this.target,
    required this.targetValue,
    required this.value,
    required this.icon,
  });

  final String id;
  final String title;
  final String target;
  final int targetValue;
  final int value;
  final IconData icon;

  double get progress {
    if (targetValue <= 0) return 0;
    return (value / targetValue).clamp(0, 1).toDouble();
  }

  CheckInItem copyWith({String? target, int? value, int? targetValue}) {
    return CheckInItem(
      id: id,
      title: title,
      target: target ?? this.target,
      targetValue: targetValue ?? this.targetValue,
      value: value ?? this.value,
      icon: icon,
    );
  }
}
