import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/fade_slide_transition.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tech_panel.dart';
import '../application/calendar_controller.dart';
import '../domain/calendar_event.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(calendarEventsProvider);
    final today = ref.watch(currentDateProvider).valueOrNull ?? DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('日历'),
        actions: [
          IconButton(
            tooltip: '新增计划',
            onPressed: () => _showAddEventDialog(context, ref),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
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
                  child: _MonthGrid(events: events, today: today),
                ),
                const SizedBox(height: AppSpacing.lg),
                FadeSlideTransition(
                  delay: const Duration(milliseconds: 90),
                  child: _EventAgenda(events: events),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddEventDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _AddCalendarEventDialog(
        onAdd: ({required day, required title, required time, required type}) {
          ref.read(calendarEventsProvider.notifier).addEvent(
                day: day,
                title: title,
                time: time,
                type: type,
              );
        },
      ),
    );
  }
}

class _AddCalendarEventDialog extends StatefulWidget {
  const _AddCalendarEventDialog({required this.onAdd});

  final void Function({
    required int day,
    required String title,
    required String time,
    required CalendarEventType type,
  }) onAdd;

  @override
  State<_AddCalendarEventDialog> createState() =>
      _AddCalendarEventDialogState();
}

class _AddCalendarEventDialogState extends State<_AddCalendarEventDialog> {
  final TextEditingController _dayController =
      TextEditingController(text: '12');
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  CalendarEventType _type = CalendarEventType.course;

  @override
  void dispose() {
    _dayController.dispose();
    _titleController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surface,
      title: const Text('新增近期安排'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _dayController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '日期',
                hintText: '1 - 31',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '安排名称',
                hintText: '例如：语文模拟考试',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _timeController,
              decoration: const InputDecoration(
                labelText: '时间',
                hintText: '例如：14:00 - 16:00',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<CalendarEventType>(
              value: _type,
              decoration: const InputDecoration(labelText: '类型'),
              dropdownColor: AppTheme.surfaceHigh,
              items: const [
                DropdownMenuItem(
                  value: CalendarEventType.course,
                  child: Text('课程'),
                ),
                DropdownMenuItem(
                  value: CalendarEventType.assignment,
                  child: Text('作业'),
                ),
                DropdownMenuItem(
                  value: CalendarEventType.exam,
                  child: Text('考试'),
                ),
                DropdownMenuItem(
                  value: CalendarEventType.wellness,
                  child: Text('放松/运动'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _type = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            widget.onAdd(
              day: int.tryParse(_dayController.text.trim()) ?? 1,
              title: _titleController.text,
              time: _timeController.text,
              type: _type,
            );
            Navigator.of(context).pop();
          },
          child: const Text('添加'),
        ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.events, required this.today});

  final List<CalendarEvent> events;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return TechPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: '${today.year} 年 ${today.month} 月'),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            itemCount: _visibleDayCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final day = index - _leadingEmptyDays + 1;
              final isInCurrentMonth = day >= 1 && day <= _daysInMonth;
              final hasEvent =
                  isInCurrentMonth && events.any((event) => event.day == day);
              final isToday = isInCurrentMonth && day == today.day;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: isToday
                      ? AppTheme.cyan.withOpacity(0.16)
                      : AppTheme.surfaceHigh,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isToday ? AppTheme.cyan : AppTheme.border,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        isInCurrentMonth ? '$day' : '',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color:
                              isInCurrentMonth ? Colors.white : Colors.white24,
                        ),
                      ),
                    ),
                    if (hasEvent)
                      Positioned(
                        bottom: 7,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppTheme.cyan,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  int get _daysInMonth => DateTime(today.year, today.month + 1, 0).day;

  int get _leadingEmptyDays {
    final firstDayOfMonth = DateTime(today.year, today.month);
    return firstDayOfMonth.weekday - 1;
  }

  int get _visibleDayCount {
    final totalCells = _leadingEmptyDays + _daysInMonth;
    return ((totalCells + 6) ~/ 7) * 7;
  }
}

class _EventAgenda extends ConsumerWidget {
  const _EventAgenda({required this.events});

  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '近期安排'),
        const SizedBox(height: AppSpacing.md),
        for (final event in events) ...[
          TechPanel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_iconFor(event.type), color: _colorFor(event.type)),
              title: Text(event.title),
              subtitle: Text(event.time),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${event.day} 日',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    tooltip: '删除安排',
                    onPressed: () => ref
                        .read(calendarEventsProvider.notifier)
                        .removeEvent(event.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  IconData _iconFor(CalendarEventType type) {
    return switch (type) {
      CalendarEventType.course => Icons.menu_book_outlined,
      CalendarEventType.assignment => Icons.assignment_outlined,
      CalendarEventType.exam => Icons.quiz_outlined,
      CalendarEventType.wellness => Icons.favorite_border,
    };
  }

  Color _colorFor(CalendarEventType type) {
    return switch (type) {
      CalendarEventType.course => AppTheme.cyan,
      CalendarEventType.assignment => AppTheme.blue,
      CalendarEventType.exam => AppTheme.amber,
      CalendarEventType.wellness => AppTheme.rose,
    };
  }
}
