import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/summary_card.dart';
import '../widgets/spending_chart.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3FB),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading || state is TaskInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = state is TaskLoaded ? state.allTasks : <Task>[];
          final totalSpent =
              tasks.fold<double>(0, (s, t) => s + t.expenseAmount);
          final unsyncedCount =
              state is TaskLoaded ? state.unsyncedCount : 0;
          final isSyncing =
              state is TaskLoaded ? state.isSyncing : false;

          return RefreshIndicator(
            onRefresh: () async =>
                context.read<TaskBloc>().add(TaskSyncTriggered()),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── App Bar Header ──
                const SliverToBoxAdapter(
                  child: _DashboardHeader(),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // ── Budget Card ──
                      BlocBuilder<BudgetCubit, double>(
                        builder: (context, budget) {
                          return SummaryCard(
                            budget: budget,
                            spent: totalSpent,
                            onBudgetEdit: () => _editBudget(context, budget),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // ── Spending Overview ──
                      if (tasks.isNotEmpty) ...[
                        SpendingChart(
                          spendingByCategory: state is TaskLoaded
                              ? state.spendingByCategory
                              : {},
                          totalSpent: totalSpent,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Sync Banner ──
                      _SyncBanner(
                        unsyncedCount: unsyncedCount,
                        isSyncing: isSyncing,
                      ),
                      const SizedBox(height: 16),

                      // ── Your Tasks Section ──
                      _YourTasksSection(
                        tasks: tasks,
                        state: state,
                        onViewAll: () => context.go('/tasks'),
                      ),

                      const SizedBox(height: 80), // FAB clearance
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/tasks'),
        backgroundColor: const Color(0xFF6C4CE7),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  void _editBudget(BuildContext context, double current) {
    final ctrl = TextEditingController(text: current.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Budget'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Total Budget (₹)',
            prefixIcon: Icon(Icons.currency_rupee),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.trim());
              if (v != null && v > 0) {
                context.read<BudgetCubit>().updateBudget(v);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF3F3FB),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // App icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF6C4CE7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_box_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 10),
          // Title + Tagline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Task & Expense',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                    height: 1.1,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Tracker',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Plan • Track • Achieve',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8E8EA0),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Notification Bell
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(Icons.notifications_outlined,
                    size: 20, color: Color(0xFF1A1A2E)),
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B30),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '2',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Sync Banner ──────────────────────────────────────────────────────────────

class _SyncBanner extends StatelessWidget {
  final int unsyncedCount;
  final bool isSyncing;

  const _SyncBanner({
    required this.unsyncedCount,
    required this.isSyncing,
  });

  @override
  Widget build(BuildContext context) {
    final isSynced = unsyncedCount == 0 && !isSyncing;
    final now = DateTime.now();
    final timeStr = DateFormat('hh:mm a').format(now);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isSynced
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSynced
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFFFF9800),
              shape: BoxShape.circle,
            ),
            child: isSyncing
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Icon(
                    isSynced ? Icons.sync_rounded : Icons.sync_problem_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSyncing
                      ? 'Syncing changes...'
                      : isSynced
                          ? 'All changes are synced'
                          : '$unsyncedCount change(s) pending sync',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Last synced: Today, $timeStr',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8E8EA0),
                  ),
                ),
              ],
            ),
          ),
          if (isSynced)
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF4CAF50),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 18),
            ),
        ],
      ),
    );
  }
}

// ─── Your Tasks Section ───────────────────────────────────────────────────────

class _YourTasksSection extends StatefulWidget {
  final List<Task> tasks;
  final TaskState state;
  final VoidCallback onViewAll;

  const _YourTasksSection({
    required this.tasks,
    required this.state,
    required this.onViewAll,
  });

  @override
  State<_YourTasksSection> createState() => _YourTasksSectionState();
}

class _YourTasksSectionState extends State<_YourTasksSection> {
  int _filterIndex = 0; // 0=All, 1=Pending, 2=Completed

  @override
  Widget build(BuildContext context) {
    final allTasks = widget.tasks;
    final pendingTasks =
        allTasks.where((t) => t.status.isPending).toList();
    final completedTasks =
        allTasks.where((t) => t.status.isCompleted).toList();

    final displayTasks = switch (_filterIndex) {
      1 => pendingTasks,
      2 => completedTasks,
      _ => allTasks,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF6C4CE7).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.check_box_outlined,
                  size: 18, color: Color(0xFF6C4CE7)),
            ),
            const SizedBox(width: 10),
            const Text(
              'Your Tasks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: widget.onViewAll,
              child: Row(
                children: const [
                  Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6C4CE7),
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded,
                      size: 16, color: Color(0xFF6C4CE7)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _TaskFilterChip(
                label: 'All (${allTasks.length})',
                isSelected: _filterIndex == 0,
                onTap: () => setState(() => _filterIndex = 0),
              ),
              const SizedBox(width: 10),
              _TaskFilterChip(
                label: 'Pending (${pendingTasks.length})',
                isSelected: _filterIndex == 1,
                onTap: () => setState(() => _filterIndex = 1),
              ),
              const SizedBox(width: 10),
              _TaskFilterChip(
                label: 'Completed (${completedTasks.length})',
                isSelected: _filterIndex == 2,
                onTap: () => setState(() => _filterIndex = 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Task list (show up to 5)
        if (displayTasks.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No tasks here',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
          )
        else
          ...displayTasks.take(5).map((t) => _DashboardTaskTile(task: t)),
      ],
    );
  }
}

class _TaskFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TaskFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected ? const Color(0xFF6C4CE7) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6C4CE7)
                : const Color(0xFFE0E0E0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color:
                isSelected ? Colors.white : const Color(0xFF5A5A7A),
          ),
        ),
      ),
    );
  }
}

// ─── Dashboard Task Tile ──────────────────────────────────────────────────────

class _DashboardTaskTile extends StatelessWidget {
  final Task task;
  const _DashboardTaskTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status.isCompleted;
    final categoryColor = AppTheme.categoryColor(task.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Category icon
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(task.category.emoji,
                  style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 10),

          // Title + meta
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A2E),
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                    decorationColor: const Color(0xFF8E8EA0),
                  ),
                ),
                const SizedBox(height: 4),
                // Date + category chip
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 11, color: Color(0xFF8E8EA0)),
                    const SizedBox(width: 3),
                    Text(
                      DateFormat('MMM d, y').format(task.dueDate),
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF8E8EA0)),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        task.category.displayName,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: categoryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Price & Status column
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                CurrencyFormatter.format(task.expenseAmount),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6C4CE7),
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isCompleted ? 'Done' : 'Pending',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isCompleted
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFFF9800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
