import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/fade_slide_transition.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tech_panel.dart';
import '../application/daily_plan_controller.dart';
import '../domain/daily_plan.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(dailyPlanProvider);
    final customBlocks = ref.watch(customHomeBlocksProvider);
    final schedule = ref.watch(scheduleBlocksProvider);
    final tasks = ref.watch(planTasksProvider);
    final habits = ref.watch(quickHabitsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.pageMaxWidth(context),
            ),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.xxl + 72,
                  ),
                  sliver: SliverList.list(
                    children: [
                      FadeSlideTransition(child: _HeroSummary(plan: plan)),
                      const SizedBox(height: AppSpacing.lg),
                      FadeSlideTransition(
                        delay: const Duration(milliseconds: 80),
                        child: _CustomBlocksSection(blocks: customBlocks),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FadeSlideTransition(
                        delay: const Duration(milliseconds: 120),
                        child: _HabitGrid(habits: habits),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FadeSlideTransition(
                        delay: const Duration(milliseconds: 180),
                        child: _Timeline(schedule: schedule),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FadeSlideTransition(
                        delay: const Duration(milliseconds: 240),
                        child: _TaskAndExpenseSection(
                          tasks: tasks,
                          expenses: plan.expenses,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomBlocksSection extends ConsumerWidget {
  const _CustomBlocksSection({required this.blocks});

  final List<CustomHomeBlock> blocks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '自定义区块',
          action: IconButton.filledTonal(
            tooltip: '添加区块',
            onPressed: () => _showAddBlockDialog(context, ref),
            icon: const Icon(Icons.add),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: blocks.isEmpty
              ? const _EmptyCustomBlocks()
              : GridView.builder(
                  key: ValueKey(blocks.length),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: blocks.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.isCompact(context)
                        ? 1
                        : Responsive.columnsFor(context),
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio:
                        Responsive.isCompact(context) ? 1.7 : 1.12,
                  ),
                  itemBuilder: (context, index) {
                    return _CustomBlockCard(block: blocks[index]);
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showAddBlockDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _AddBlockDialog(
        onAdd: ({required name, required type, required minutes}) {
          ref.read(customHomeBlocksProvider.notifier).addBlock(
                name: name,
                type: type,
                minutes: minutes,
              );
        },
      ),
    );
  }
}

class _AddBlockDialog extends StatefulWidget {
  const _AddBlockDialog({required this.onAdd});

  final void Function({
    required String name,
    required HomeBlockType type,
    required int minutes,
  }) onAdd;

  @override
  State<_AddBlockDialog> createState() => _AddBlockDialogState();
}

class _AddBlockDialogState extends State<_AddBlockDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController(
    text: '25',
  );

  HomeBlockType _selectedType = HomeBlockType.study;

  @override
  void dispose() {
    _nameController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surface,
      title: const Text('添加首页区块'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: '区块名称',
                  hintText: '例如：物理错题复盘',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<HomeBlockType>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: '区块类型'),
                dropdownColor: AppTheme.surfaceHigh,
                items: [
                  for (final type in HomeBlockType.values)
                    DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Icon(type.icon, size: 18),
                          const SizedBox(width: AppSpacing.xs),
                          Text(type.label),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _selectedType = value);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '计时器分钟',
                  hintText: '1 - 180',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final minutes = int.tryParse(_minutesController.text.trim()) ?? 25;
            widget.onAdd(
              name: _nameController.text,
              type: _selectedType,
              minutes: minutes,
            );
            Navigator.of(context).pop();
          },
          child: const Text('添加'),
        ),
      ],
    );
  }
}

class _EmptyCustomBlocks extends StatelessWidget {
  const _EmptyCustomBlocks();

  @override
  Widget build(BuildContext context) {
    return const TechPanel(
      child: Row(
        children: [
          Icon(Icons.widgets_outlined, color: Colors.white54),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '还没有自定义区块，可以添加学习、运动、放松或任务计时器。',
              style: TextStyle(color: Colors.white60),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomBlockCard extends ConsumerWidget {
  const _CustomBlockCard({required this.block});

  final CustomHomeBlock block;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(customHomeBlocksProvider.notifier);

    return TechPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(block.type.icon, color: AppTheme.cyan),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  block.type.label,
                  style: const TextStyle(color: Colors.white60),
                ),
              ),
              IconButton(
                tooltip: '删除区块',
                onPressed: () => controller.removeBlock(block.id),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          const Spacer(),
          Text(
            block.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Align(
                    key: ValueKey('${block.id}-${block.remainingSeconds}'),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _formatSeconds(block.remainingSeconds),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: AppTheme.cyan, fontSize: 22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              IconButton.filledTonal(
                tooltip: block.isRunning ? '暂停计时' : '开始计时',
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                onPressed: () {
                  if (block.isRunning) {
                    _showPauseDialog(context, ref, block);
                    return;
                  }
                  controller.toggleTimer(block.id);
                },
                icon: Icon(block.isRunning ? Icons.pause : Icons.play_arrow),
              ),
              IconButton(
                tooltip: '重置计时',
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                onPressed: () => controller.resetTimer(block.id),
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(
            value: block.progress,
            minHeight: 5,
            borderRadius: BorderRadius.circular(99),
            color: AppTheme.cyan,
            backgroundColor: AppTheme.border,
          ),
        ],
      ),
    );
  }

  String _formatSeconds(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _showPauseDialog(
    BuildContext context,
    WidgetRef ref,
    CustomHomeBlock block,
  ) async {
    final reasonController = TextEditingController();
    final controller = ref.read(customHomeBlocksProvider.notifier);

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('是否记录为打断？'),
        content: TextField(
          controller: reasonController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '打断理由',
            hintText: '例如：消息、临时任务、疲劳',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.pauseTimer(block.id);
              Navigator.of(context).pop();
            },
            child: const Text('仅暂停'),
          ),
          FilledButton(
            onPressed: () {
              controller.pauseTimer(
                block.id,
                interrupted: true,
                reason: reasonController.text,
              );
              Navigator.of(context).pop();
            },
            child: const Text('记录打断'),
          ),
        ],
      ),
    );

    reasonController.dispose();
  }
}

class _HeroSummary extends StatelessWidget {
  const _HeroSummary({required this.plan});

  final DailyPlan plan;

  @override
  Widget build(BuildContext context) {
    return TechPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppTheme.cyan, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'AI 今日规划',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppTheme.cyan),
              ),
              const Spacer(),
              _ScorePill(score: plan.aiScore),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('今天专注什么？', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            plan.focus,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppSpacing.lg),
          LinearProgressIndicator(
            value: plan.aiScore / 100,
            minHeight: 6,
            borderRadius: BorderRadius.circular(99),
            color: AppTheme.cyan,
            backgroundColor: AppTheme.border,
          ),
        ],
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.cyan.withOpacity(0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppTheme.cyan.withOpacity(0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          '$score%',
          style: const TextStyle(
            color: AppTheme.cyan,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _HabitGrid extends StatelessWidget {
  const _HabitGrid({required this.habits});

  final List<QuickHabit> habits;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '提醒与进度'),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: habits.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.columnsFor(context),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            final habit = habits[index];
            return TechPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(habit.icon, color: AppTheme.cyan),
                  const Spacer(),
                  Text(
                    habit.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  LinearProgressIndicator(
                    value: habit.progress,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(99),
                    color: AppTheme.blue,
                    backgroundColor: AppTheme.border,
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

class _Timeline extends ConsumerWidget {
  const _Timeline({required this.schedule});

  final List<ScheduleBlock> schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '专属时间表',
          action: IconButton.filledTonal(
            tooltip: '添加时间表',
            onPressed: () => _showAddScheduleDialog(context, ref),
            icon: const Icon(Icons.add),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechPanel(
          child: Column(
            children: [
              for (final block in schedule) ...[
                _TimelineRow(block: block),
                if (block != schedule.last) const Divider(height: 24),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showAddScheduleDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final timeController = TextEditingController();
    final titleController = TextEditingController();
    final subtitleController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('添加时间表'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: timeController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: '时间',
                  hintText: '例如：19:30',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: '标题',
                  hintText: '例如：化学错题复盘',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: subtitleController,
                decoration: const InputDecoration(
                  labelText: '备注',
                  hintText: '例如：完成 20 道选择题',
                ),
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
              ref.read(scheduleBlocksProvider.notifier).addBlock(
                    time: timeController.text,
                    title: titleController.text,
                    subtitle: subtitleController.text,
                  );
              Navigator.of(context).pop();
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );

    timeController.dispose();
    titleController.dispose();
    subtitleController.dispose();
  }
}

class _TimelineRow extends ConsumerWidget {
  const _TimelineRow({required this.block});

  final ScheduleBlock block;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 54,
          child: Text(
            block.time,
            style: const TextStyle(
              color: Colors.white54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 5, right: 12),
          decoration: BoxDecoration(
            color: block.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: block.color.withOpacity(0.35), blurRadius: 14),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(block.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                block.subtitle,
                style: const TextStyle(color: Colors.white60),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '删除时间表',
          onPressed: () =>
              ref.read(scheduleBlocksProvider.notifier).removeBlock(block.id),
          icon: const Icon(Icons.delete_outline, size: 20),
        ),
      ],
    );
  }
}

class _TaskAndExpenseSection extends StatelessWidget {
  const _TaskAndExpenseSection({
    required this.tasks,
    required this.expenses,
  });

  final List<PlanTask> tasks;
  final List<ExpenseRecord> expenses;

  @override
  Widget build(BuildContext context) {
    final children = [
      _TaskList(tasks: tasks),
      _ExpenseList(expenses: expenses),
    ];

    return Column(
      children: [
        children[0],
        const SizedBox(height: AppSpacing.lg),
        children[1],
      ],
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.tasks});

  final List<PlanTask> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '任务',
          action: IconButton.filledTonal(
            tooltip: '添加任务',
            onPressed: () => _showAddTaskDialog(context, ref),
            icon: const Icon(Icons.add_task),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechPanel(
          child: Column(
            children: [
              for (final task in tasks)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => ref
                      .read(planTasksProvider.notifier)
                      .toggleTaskDone(task.id),
                  leading: IconButton(
                    tooltip: task.done ? '标记未完成' : '标记完成',
                    onPressed: () => ref
                        .read(planTasksProvider.notifier)
                        .toggleTaskDone(task.id),
                    icon: Icon(
                      task.done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: task.done ? AppTheme.cyan : Colors.white38,
                    ),
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      color: task.done ? Colors.white54 : Colors.white,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    task.meta,
                    style: TextStyle(
                      color: task.done ? Colors.white38 : Colors.white60,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: '删除任务',
                    onPressed: () => ref
                        .read(planTasksProvider.notifier)
                        .removeTask(task.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showAddTaskDialog(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final metaController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('添加任务'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '任务名称',
                hintText: '例如：完成英语阅读',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: metaController,
              decoration: const InputDecoration(
                labelText: '任务类型',
                hintText: '例如：作业 / 复习提醒',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(planTasksProvider.notifier).addTask(
                    title: titleController.text,
                    meta: metaController.text,
                  );
              Navigator.of(context).pop();
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );

    titleController.dispose();
    metaController.dispose();
  }
}

class _ExpenseList extends StatelessWidget {
  const _ExpenseList({required this.expenses});

  final List<ExpenseRecord> expenses;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '记录'),
        const SizedBox(height: AppSpacing.md),
        TechPanel(
          child: Column(
            children: [
              for (final expense in expenses)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppTheme.amber,
                  ),
                  title: Text(expense.category),
                  subtitle: Text(expense.note),
                  trailing: Text(
                    '¥${expense.amount.toStringAsFixed(1)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
