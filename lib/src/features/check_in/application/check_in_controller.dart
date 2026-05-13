import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/check_in_item.dart';

final checkInControllerProvider =
    NotifierProvider<CheckInController, List<CheckInItem>>(
  CheckInController.new,
);

final checkInSummaryProvider = Provider<CheckInSummary>((ref) {
  final items = ref.watch(checkInControllerProvider);
  final completedCount =
      items.where((item) => item.value >= item.targetValue).length;
  final totalProgress = items.fold<double>(
    0,
    (sum, item) => sum + item.progress,
  );

  return CheckInSummary(
    streakDays: items.any((item) => item.value > 0) ? 1 : 0,
    completedCount: completedCount,
    totalCount: items.length,
    progress: items.isEmpty ? 0 : totalProgress / items.length,
  );
});

class CheckInSummary {
  const CheckInSummary({
    required this.streakDays,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
  });

  final int streakDays;
  final int completedCount;
  final int totalCount;
  final double progress;

  int get progressPercent => (progress * 100).round();
}

class CheckInController extends Notifier<List<CheckInItem>> {
  @override
  List<CheckInItem> build() {
    return const [
      CheckInItem(
        id: 'water',
        title: '饮水',
        target: '目标 8 杯',
        targetValue: 8,
        value: 5,
        icon: Icons.water_drop_outlined,
      ),
      CheckInItem(
        id: 'exercise',
        title: '运动',
        target: '目标 30 分钟',
        targetValue: 30,
        value: 18,
        icon: Icons.directions_run_outlined,
      ),
      CheckInItem(
        id: 'relax',
        title: '放松',
        target: '目标 20 分钟',
        targetValue: 20,
        value: 16,
        icon: Icons.self_improvement_outlined,
      ),
      CheckInItem(
        id: 'study',
        title: '学习',
        target: '目标 4 小时',
        targetValue: 4,
        value: 2,
        icon: Icons.school_outlined,
      ),
    ];
  }

  void increment(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(value: item.value + 1) else item,
    ];
  }

  void decrement(String id) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(value: item.value <= 0 ? 0 : item.value - 1)
        else
          item,
    ];
  }

  void updateTargetValue(String id, int targetValue) {
    final normalizedTargetValue = targetValue.clamp(1, 999);

    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(
            target: _targetTextFor(item, normalizedTargetValue),
            targetValue: normalizedTargetValue,
          )
        else
          item,
    ];
  }

  String _targetTextFor(CheckInItem item, int targetValue) {
    final numberPattern = RegExp(r'\d+');
    if (!numberPattern.hasMatch(item.target)) {
      return '目标 $targetValue';
    }
    return item.target.replaceFirst(numberPattern, '$targetValue');
  }
}
