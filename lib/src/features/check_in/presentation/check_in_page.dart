import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/fade_slide_transition.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tech_panel.dart';
import '../../statistics/application/statistics_controller.dart';
import '../application/check_in_controller.dart';
import '../domain/check_in_item.dart';

class CheckInPage extends ConsumerWidget {
  const CheckInPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(checkInControllerProvider);
    final summary = ref.watch(checkInSummaryProvider);
    final statistics = ref.watch(statisticsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('打卡')),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.pageMaxWidth(context),
            ),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xxl + 72,
              ),
              children: [
                FadeSlideTransition(
                  child: _CheckInHero(
                    summary: summary,
                    statistics: statistics,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FadeSlideTransition(
                  delay: const Duration(milliseconds: 90),
                  child: _CheckInGrid(items: items),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showTargetDialog(
  BuildContext context,
  WidgetRef ref,
  CheckInItem item,
) async {
  final targetController = TextEditingController(
    text: item.targetValue.toString(),
  );

  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppTheme.surface,
      title: Text('${item.title} 目标'),
      content: TextField(
        controller: targetController,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: '目标',
          hintText: '1 - 999',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final targetValue =
                int.tryParse(targetController.text.trim()) ?? item.targetValue;
            ref
                .read(checkInControllerProvider.notifier)
                .updateTargetValue(item.id, targetValue);
            Navigator.of(context).pop();
          },
          child: const Text('保存'),
        ),
      ],
    ),
  );

  targetController.dispose();
}

class _CheckInHero extends StatelessWidget {
  const _CheckInHero({required this.summary, required this.statistics});

  final CheckInSummary summary;
  final StatisticsState statistics;

  @override
  Widget build(BuildContext context) {
    return TechPanel(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: AppTheme.cyan, size: 42),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '连续打卡 ${summary.streakDays} 天',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '今日已完成 ${summary.completedCount}/${summary.totalCount} 项，整体进度 ${summary.progressPercent}%',
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: AppSpacing.sm),
                LinearProgressIndicator(
                  value: summary.progress,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(99),
                  color: AppTheme.cyan,
                  backgroundColor: AppTheme.border,
                ),
                const SizedBox(height: AppSpacing.md),
                Consumer(
                  builder: (context, ref, child) {
                    final controller =
                        ref.read(statisticsControllerProvider.notifier);

                    return Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => controller.recordBedtime(),
                          icon: const Icon(Icons.bedtime_outlined),
                          label: const Text('就寝'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => controller.recordWakeTime(),
                          icon: const Icon(Icons.wb_sunny_outlined),
                          label: const Text('起床'),
                        ),
                        Text(
                          _sleepStatusText(statistics),
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _sleepStatusText(StatisticsState statistics) {
    final pendingBedtime = statistics.pendingBedtime;
    if (pendingBedtime != null) {
      return '已记录就寝 ${_timeLabel(pendingBedtime)}';
    }

    if (statistics.sleepRecords.isNotEmpty) {
      final latestRecord = statistics.sleepRecords.first;
      return '上次睡眠 ${_durationLabel(latestRecord.durationMinutes)}';
    }

    if (statistics.lastWakeWithoutBedtime != null) {
      return '请先点击就寝，再记录起床';
    }

    return '记录就寝和起床后会生成睡眠统计';
  }
}

class _CheckInGrid extends ConsumerWidget {
  const _CheckInGrid({required this.items});

  final List<CheckInItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '今日打卡'),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.columnsFor(context),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.02,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return TechPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(item.icon, color: AppTheme.cyan),
                      const Spacer(),
                      IconButton(
                        tooltip: '修改目标',
                        onPressed: () => _showTargetDialog(context, ref, item),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: '减少一次',
                        onPressed: () => ref
                            .read(checkInControllerProvider.notifier)
                            .decrement(item.id),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        tooltip: '增加一次',
                        onPressed: () => ref
                            .read(checkInControllerProvider.notifier)
                            .increment(item.id),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.target,
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      '${item.value}',
                      key: ValueKey('${item.id}-${item.value}'),
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: AppTheme.cyan),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

String _timeLabel(DateTime date) {
  return '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';
}

String _durationLabel(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  if (hours == 0) return '$remainingMinutes 分钟';
  if (remainingMinutes == 0) return '$hours 小时';
  return '$hours 小时 $remainingMinutes 分钟';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
