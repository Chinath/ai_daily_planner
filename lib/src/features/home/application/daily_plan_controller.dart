import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../check_in/application/check_in_controller.dart';
import '../../statistics/application/statistics_controller.dart';
import '../domain/daily_plan.dart';

final dailyPlanProvider = Provider<DailyPlan>((ref) {
  return const DailyPlan(
    focus: '把课程、复习、运动和休息排成一张可执行的日程表',
    aiScore: 86,
    schedule: [
      ScheduleBlock(
        id: 'schedule-1',
        time: '08:00',
        title: '高数课',
        subtitle: '课前 10 分钟复盘上节错题',
        color: AppTheme.cyan,
      ),
      ScheduleBlock(
        id: 'schedule-2',
        time: '10:20',
        title: '英语听力复习',
        subtitle: '25 分钟专注 + 5 分钟放松',
        color: AppTheme.blue,
      ),
      ScheduleBlock(
        id: 'schedule-3',
        time: '13:30',
        title: '作业处理',
        subtitle: '优先完成今晚截止内容',
        color: AppTheme.amber,
      ),
      ScheduleBlock(
        id: 'schedule-4',
        time: '18:40',
        title: '运动打卡',
        subtitle: '慢跑 20 分钟，结束后补水',
        color: AppTheme.rose,
      ),
    ],
    tasks: [
      PlanTask(
        id: 'task-1',
        title: '整理高数第三章笔记',
        meta: '复习提醒',
        done: false,
      ),
      PlanTask(id: 'task-2', title: '提交英语作文初稿', meta: '作业', done: true),
      PlanTask(id: 'task-3', title: '背诵 40 个四级词汇', meta: '备考计划', done: false),
    ],
    expenses: [
      ExpenseRecord(category: '早餐', amount: 12.0, note: '食堂'),
      ExpenseRecord(category: '资料打印', amount: 8.5, note: '备考'),
    ],
    habits: [
      QuickHabit(
        id: 'water',
        title: '饮水',
        progress: 0.62,
        icon: Icons.water_drop_outlined,
      ),
      QuickHabit(
        id: 'exercise',
        title: '运动',
        progress: 0.35,
        icon: Icons.directions_run_outlined,
      ),
      QuickHabit(
        id: 'relax',
        title: '放松',
        progress: 0.8,
        icon: Icons.self_improvement_outlined,
      ),
      QuickHabit(
        id: 'study',
        title: '学习',
        progress: 0.5,
        icon: Icons.school_outlined,
      ),
    ],
  );
});

final quickHabitsProvider = Provider<List<QuickHabit>>((ref) {
  final checkInItems = ref.watch(checkInControllerProvider);

  return [
    for (final item in checkInItems)
      QuickHabit(
        id: item.id,
        title: item.title,
        progress: item.progress,
        icon: item.icon,
      ),
  ];
});

final scheduleBlocksProvider =
    NotifierProvider<ScheduleBlocksController, List<ScheduleBlock>>(
  ScheduleBlocksController.new,
);

class ScheduleBlocksController extends Notifier<List<ScheduleBlock>> {
  int _nextId = 5;

  @override
  List<ScheduleBlock> build() {
    return ref.read(dailyPlanProvider).schedule;
  }

  void addBlock({
    required String time,
    required String title,
    required String subtitle,
  }) {
    state = [
      ...state,
      ScheduleBlock(
        id: 'schedule-${_nextId++}',
        time: time.trim().isEmpty ? '待定' : time.trim(),
        title: title.trim().isEmpty ? '未命名安排' : title.trim(),
        subtitle: subtitle.trim().isEmpty ? '暂无备注' : subtitle.trim(),
        color: _colorForIndex(state.length),
      ),
    ];
  }

  void removeBlock(String id) {
    state = state.where((block) => block.id != id).toList();
  }

  Color _colorForIndex(int index) {
    const colors = [
      AppTheme.cyan,
      AppTheme.blue,
      AppTheme.amber,
      AppTheme.rose,
    ];
    return colors[index % colors.length];
  }
}

final planTasksProvider = NotifierProvider<PlanTasksController, List<PlanTask>>(
  PlanTasksController.new,
);

class PlanTasksController extends Notifier<List<PlanTask>> {
  int _nextId = 4;

  @override
  List<PlanTask> build() {
    return ref.read(dailyPlanProvider).tasks;
  }

  void addTask({required String title, required String meta}) {
    state = [
      ...state,
      PlanTask(
        id: 'task-${_nextId++}',
        title: title.trim().isEmpty ? '未命名任务' : title.trim(),
        meta: meta.trim().isEmpty ? '日常任务' : meta.trim(),
        done: false,
      ),
    ];
  }

  void removeTask(String id) {
    state = state.where((task) => task.id != id).toList();
  }

  void toggleTaskDone(String id) {
    state = [
      for (final task in state)
        if (task.id == id) task.copyWith(done: !task.done) else task,
    ];
  }
}

final customHomeBlocksProvider =
    NotifierProvider<CustomHomeBlocksController, List<CustomHomeBlock>>(
  CustomHomeBlocksController.new,
);

class CustomHomeBlocksController extends Notifier<List<CustomHomeBlock>> {
  final Map<String, Timer> _timers = {};
  int _nextId = 3;

  @override
  List<CustomHomeBlock> build() {
    ref.onDispose(() {
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
    });

    return const [
      CustomHomeBlock(
        id: 'block-1',
        name: '四级听力复习',
        type: HomeBlockType.study,
        totalSeconds: 25 * 60,
        remainingSeconds: 25 * 60,
        isRunning: false,
      ),
      CustomHomeBlock(
        id: 'block-2',
        name: '晚间放松',
        type: HomeBlockType.relax,
        totalSeconds: 10 * 60,
        remainingSeconds: 10 * 60,
        isRunning: false,
      ),
    ];
  }

  void addBlock({
    required String name,
    required HomeBlockType type,
    required int minutes,
  }) {
    final normalizedName = name.trim().isEmpty ? '未命名区块' : name.trim();
    final seconds = minutes.clamp(1, 180) * 60;

    state = [
      CustomHomeBlock(
        id: 'block-${_nextId++}',
        name: normalizedName,
        type: type,
        totalSeconds: seconds,
        remainingSeconds: seconds,
        isRunning: false,
      ),
      ...state,
    ];
  }

  void removeBlock(String id) {
    _stopTimer(id);
    state = state.where((block) => block.id != id).toList();
  }

  void toggleTimer(String id) {
    final block = _findBlock(id);
    if (block == null) return;

    if (block.isRunning) {
      pauseTimer(id);
      return;
    }

    if (block.remainingSeconds <= 0) {
      _updateBlock(
        id,
        (block) => block.copyWith(remainingSeconds: block.totalSeconds),
      );
    }

    _updateBlock(id, (block) => block.copyWith(isRunning: true));
    _timers[id] = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = _findBlock(id);
      if (current == null) {
        _stopTimer(id);
        return;
      }

      if (current.remainingSeconds <= 1) {
        _stopTimer(id);
        ref.read(statisticsControllerProvider.notifier).recordFocusSession(
              title: current.name,
              durationSeconds: current.totalSeconds,
            );
        _updateBlock(
          id,
          (block) => block.copyWith(remainingSeconds: 0, isRunning: false),
        );
        return;
      }

      _updateBlock(
        id,
        (block) => block.copyWith(
          remainingSeconds: block.remainingSeconds - 1,
        ),
      );
    });
  }

  void pauseTimer(String id, {bool interrupted = false, String reason = ''}) {
    final block = _findBlock(id);
    if (block == null) return;

    _stopTimer(id);
    if (interrupted) {
      ref.read(statisticsControllerProvider.notifier).recordInterruption(
            title: block.name,
            reason: reason,
            elapsedSeconds: block.totalSeconds - block.remainingSeconds,
          );
    }
    _updateBlock(id, (block) => block.copyWith(isRunning: false));
  }

  void resetTimer(String id) {
    _stopTimer(id);
    _updateBlock(
      id,
      (block) => block.copyWith(
        remainingSeconds: block.totalSeconds,
        isRunning: false,
      ),
    );
  }

  void _stopTimer(String id) {
    _timers.remove(id)?.cancel();
  }

  void _updateBlock(
    String id,
    CustomHomeBlock Function(CustomHomeBlock block) update,
  ) {
    state = [
      for (final block in state)
        if (block.id == id) update(block) else block,
    ];
  }

  CustomHomeBlock? _findBlock(String id) {
    for (final block in state) {
      if (block.id == id) return block;
    }
    return null;
  }
}
