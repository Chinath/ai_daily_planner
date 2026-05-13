import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tech_panel.dart';
import '../application/statistics_controller.dart';

class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statisticsControllerProvider);
    final today = DateTime.now();
    final focusTotalMinutes = _focusMinutes(state.focusSessions);
    final todayFocusSessions = state.focusSessions
        .where((session) => _isSameDay(session.endedAt, today))
        .toList();
    final todayInterruptions = state.interruptions
        .where((record) => _isSameDay(record.interruptedAt, today))
        .toList();
    final todaySleepRecords = state.sleepRecords
        .where((record) => _isSameDay(record.wakeAt, today))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('数据统计')),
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
                _MetricPanel(
                  title: '累计专注',
                  metrics: [
                    _Metric('次数', '${state.focusSessions.length}'),
                    _Metric('时长', '$focusTotalMinutes 分钟'),
                    _Metric(
                      '日均时长',
                      '${_averageMinutes(focusTotalMinutes, state.focusSessions.length)} 分钟',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _MetricPanel(
                  title: '今日专注',
                  metrics: [
                    _Metric('次数', '${todayFocusSessions.length}'),
                    _Metric('时长', '${_focusMinutes(todayFocusSessions)} 分钟'),
                    _Metric('放弃次数', '${todayInterruptions.length}'),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SleepPanel(
                  pendingBedtime: state.pendingBedtime,
                  records: todaySleepRecords,
                ),
                const SizedBox(height: AppSpacing.lg),
                _RecordPanel(
                  title: '专注记录 ${_dateLabel(today)}',
                  emptyText: '暂无数据，开始自定义区块计时后会记录专注时长',
                  children: [
                    for (final session in todayFocusSessions)
                      _RecordTile(
                        icon: Icons.timer_outlined,
                        title: session.title,
                        subtitle:
                            '${_timeLabel(session.startedAt)} - ${_timeLabel(session.endedAt)}',
                        value: '${session.durationMinutes} 分钟',
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _RecordPanel(
                  title: '月度打断原因分布 ${today.year}-${_twoDigits(today.month)}',
                  emptyText: '暂无打断记录，手动暂停并选择打断后会出现在这里',
                  children: [
                    for (final entry in _reasonCounts(state.interruptions))
                      _ReasonRow(reason: entry.key, count: entry.value),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _RecordPanel(
                  title: '睡眠记录 ${today.year}-${_twoDigits(today.month)}',
                  emptyText: '暂无睡眠记录，点击就寝和起床后会计算睡眠时长',
                  children: [
                    for (final record in state.sleepRecords)
                      _RecordTile(
                        icon: Icons.bedtime_outlined,
                        title: '${_dateLabel(record.wakeAt)} 睡眠',
                        subtitle:
                            '${_timeLabel(record.bedAt)} - ${_timeLabel(record.wakeAt)}',
                        value: _durationLabel(record.durationMinutes),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _focusMinutes(List<FocusSessionRecord> sessions) {
    return sessions.fold(0, (sum, session) => sum + session.durationMinutes);
  }

  int _averageMinutes(int totalMinutes, int count) {
    if (count == 0) return 0;
    return (totalMinutes / count).round();
  }

  List<MapEntry<String, int>> _reasonCounts(List<InterruptionRecord> records) {
    final counts = <String, int>{};
    for (final record in records) {
      counts[record.reason] = (counts[record.reason] ?? 0) + 1;
    }
    return counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }
}

class _MetricPanel extends StatelessWidget {
  const _MetricPanel({required this.title, required this.metrics});

  final String title;
  final List<_Metric> metrics;

  @override
  Widget build(BuildContext context) {
    return TechPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final metric in metrics)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        metric.label,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        metric.value,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: AppTheme.cyan),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SleepPanel extends StatelessWidget {
  const _SleepPanel({required this.pendingBedtime, required this.records});

  final DateTime? pendingBedtime;
  final List<SleepRecord> records;

  @override
  Widget build(BuildContext context) {
    final totalMinutes =
        records.fold(0, (sum, record) => sum + record.durationMinutes);
    final averageMinutes =
        records.isEmpty ? 0 : (totalMinutes / records.length).round();

    return _MetricPanel(
      title: '今日睡眠',
      metrics: [
        _Metric(
          '就寝',
          pendingBedtime == null ? '--:--' : _timeLabel(pendingBedtime!),
        ),
        _Metric('睡眠时长', _durationLabel(totalMinutes)),
        _Metric('平均时长', _durationLabel(averageMinutes)),
      ],
    );
  }
}

class _RecordPanel extends StatelessWidget {
  const _RecordPanel({
    required this.title,
    required this.emptyText,
    required this.children,
  });

  final String title;
  final String emptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return TechPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          const SizedBox(height: AppSpacing.md),
          if (children.isEmpty)
            SizedBox(
              height: 132,
              child: Center(
                child: Text(
                  emptyText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white60),
                ),
              ),
            )
          else
            ...children,
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.cyan),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({required this.reason, required this.count});

  final String reason;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(reason)),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$count 次',
            style: const TextStyle(
              color: AppTheme.cyan,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric {
  const _Metric(this.label, this.value);

  final String label;
  final String value;
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _dateLabel(DateTime date) {
  return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';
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
