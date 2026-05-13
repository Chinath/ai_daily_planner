import 'package:flutter/material.dart';

class DailyPlan {
  const DailyPlan({
    required this.focus,
    required this.aiScore,
    required this.schedule,
    required this.tasks,
    required this.expenses,
    required this.habits,
  });

  final String focus;
  final int aiScore;
  final List<ScheduleBlock> schedule;
  final List<PlanTask> tasks;
  final List<ExpenseRecord> expenses;
  final List<QuickHabit> habits;
}

class ScheduleBlock {
  const ScheduleBlock({
    required this.id,
    required this.time,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String id;
  final String time;
  final String title;
  final String subtitle;
  final Color color;
}

class PlanTask {
  const PlanTask({
    required this.id,
    required this.title,
    required this.meta,
    required this.done,
  });

  final String id;
  final String title;
  final String meta;
  final bool done;

  PlanTask copyWith({String? title, String? meta, bool? done}) {
    return PlanTask(
      id: id,
      title: title ?? this.title,
      meta: meta ?? this.meta,
      done: done ?? this.done,
    );
  }
}

class ExpenseRecord {
  const ExpenseRecord({
    required this.category,
    required this.amount,
    required this.note,
  });

  final String category;
  final double amount;
  final String note;
}

class QuickHabit {
  const QuickHabit({
    required this.id,
    required this.title,
    required this.progress,
    required this.icon,
  });

  final String id;
  final String title;
  final double progress;
  final IconData icon;
}

enum HomeBlockType {
  study('学习规划', Icons.school_outlined),
  task('任务', Icons.task_alt_outlined),
  workout('运动', Icons.directions_run_outlined),
  relax('放松', Icons.self_improvement_outlined),
  custom('自定义', Icons.widgets_outlined);

  const HomeBlockType(this.label, this.icon);

  final String label;
  final IconData icon;
}

class CustomHomeBlock {
  const CustomHomeBlock({
    required this.id,
    required this.name,
    required this.type,
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.isRunning,
  });

  final String id;
  final String name;
  final HomeBlockType type;
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;

  double get progress {
    if (totalSeconds <= 0) return 0;
    return (remainingSeconds.clamp(0, totalSeconds) / totalSeconds).toDouble();
  }

  CustomHomeBlock copyWith({
    String? name,
    HomeBlockType? type,
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
  }) {
    return CustomHomeBlock(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}
