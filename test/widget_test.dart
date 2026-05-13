import 'package:ai_daily_planner/src/app.dart';
import 'package:ai_daily_planner/src/features/check_in/application/check_in_controller.dart';
import 'package:ai_daily_planner/src/features/home/application/daily_plan_controller.dart';
import 'package:ai_daily_planner/src/features/statistics/application/statistics_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('renders primary planner navigation', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AiDailyPlannerApp()));
    await tester.pumpAndSettle();

    expect(find.text('AI 今日规划'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('日历'), findsOneWidget);
    expect(find.text('打卡'), findsOneWidget);
    expect(find.text('自定义区块'), findsOneWidget);

    await tester.tap(find.byTooltip('添加区块'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, '化学错题复盘');
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();
    expect(find.text('化学错题复盘'), findsOneWidget);

    await tester.tap(find.text('日历'));
    await tester.pumpAndSettle();
    expect(find.text('2026 年 5 月'), findsOneWidget);

    await tester.tap(find.text('打卡'));
    await tester.pumpAndSettle();
    expect(find.text('今日打卡'), findsOneWidget);
  });

  test('home quick habits mirror check-in state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final items = container.read(checkInControllerProvider);
    final habits = container.read(quickHabitsProvider);

    expect(habits.map((habit) => habit.id), items.map((item) => item.id));
    expect(habits.first.progress, closeTo(5 / 8, 0.001));

    container.read(checkInControllerProvider.notifier).increment('water');

    final updatedHabits = container.read(quickHabitsProvider);
    expect(updatedHabits.first.progress, closeTo(6 / 8, 0.001));

    container.read(checkInControllerProvider.notifier).updateTargetValue(
          'water',
          12,
        );

    final retargetedHabits = container.read(quickHabitsProvider);
    expect(retargetedHabits.first.progress, closeTo(6 / 12, 0.001));
  });

  test('check-in summary updates from today items', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final summary = container.read(checkInSummaryProvider);
    expect(summary.streakDays, 1);
    expect(summary.completedCount, 0);
    expect(
      summary.progress,
      closeTo((5 / 8 + 18 / 30 + 16 / 20 + 2 / 4) / 4, 0.001),
    );

    container.read(checkInControllerProvider.notifier).updateTargetValue(
          'study',
          2,
        );

    final updatedSummary = container.read(checkInSummaryProvider);
    expect(updatedSummary.completedCount, 1);
    expect(
      updatedSummary.progressPercent,
      greaterThan(summary.progressPercent),
    );
  });

  test('statistics record interruptions and sleep duration', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(statisticsControllerProvider.notifier);
    controller.recordInterruption(
      title: 'Math',
      reason: 'Message',
      elapsedSeconds: 8 * 60,
    );
    controller.recordBedtime(at: DateTime(2026, 5, 12, 23, 30));
    controller.recordWakeTime(at: DateTime(2026, 5, 13, 7, 10));

    final state = container.read(statisticsControllerProvider);
    expect(state.interruptions, hasLength(1));
    expect(state.interruptions.first.reason, 'Message');
    expect(state.sleepRecords, hasLength(1));
    expect(state.sleepRecords.first.durationMinutes, 460);
  });
}
