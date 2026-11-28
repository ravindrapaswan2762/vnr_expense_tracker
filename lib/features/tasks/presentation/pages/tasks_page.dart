import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../widgets/filter_bar.dart';
import '../widgets/task_list_item.dart';
import 'task_form_sheet.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  TaskCategory? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () => context.read<TaskBloc>().add(TaskSearchChanged(_searchCtrl.text)),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openForm({Task? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<TaskBloc>(),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: TaskFormSheet(existingTask: task),
        ),
      ),
    );
  }

  void _openFilterSheet(BuildContext context) {
    const primary = Color(0xFF6C4CE7);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6D6E8),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter by Category',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  if (_categoryFilter != null)
                    TextButton(
                      onPressed: () {
                        setState(() => _categoryFilter = null);
                        setSheetState(() {});
                        Navigator.pop(ctx);
                      },
                      child: const Text('Reset', style: TextStyle(color: primary)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All Categories'),
                    selected: _categoryFilter == null,
                    selectedColor: primary,
                    backgroundColor: const Color(0xFFF3F3FB),
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _categoryFilter == null ? primary : const Color(0xFFE2E2F0),
                      ),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: _categoryFilter == null ? FontWeight.w700 : FontWeight.w500,
                      color: _categoryFilter == null ? Colors.white : const Color(0xFF5A5A7A),
                    ),
                    onSelected: (_) {
                      setState(() => _categoryFilter = null);
                      Navigator.pop(ctx);
                    },
                  ),
                  ...TaskCategory.values.map((cat) {
                    final selected = _categoryFilter == cat;
                    return ChoiceChip(
                      label: Text('${cat.emoji} ${cat.displayName}'),
                      selected: selected,
                      selectedColor: primary,
                      backgroundColor: const Color(0xFFF3F3FB),
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: selected ? primary : const Color(0xFFE2E2F0),
                        ),
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? Colors.white : const Color(0xFF5A5A7A),
                      ),
                      onSelected: (_) {
                        setState(() => _categoryFilter = cat);
                        Navigator.pop(ctx);
                      },
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F3FB);
    const primary = Color(0xFF6C4CE7);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFFE8E0FF),
                    child: const Text('👦', style: TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 10),
                  // Greeting
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: const [
                            Text(
                              'Hello, Ravindra ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6C6C80),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text('👋', style: TextStyle(fontSize: 13)),
                          ],
                        ),
                        const Text(
                          'My Tasks',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                            height: 1.1,
                          ),
                        ),
                        const Text(
                          'Stay organized, track your expenses',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8E8E93),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Bell & Theme toggle
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.notifications_outlined,
                            color: Color(0xFF1A1A2E), size: 20),
                      ),
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '2',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Budget Banner ────────────────────────────────────
            BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                final totalSpent =
                    state is TaskLoaded ? state.totalSpent : 0.0;
                const budget = 50000.0;
                final remaining = budget - totalSpent;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C4CE7), Color(0xFF9B73F8)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        // Wallet icon
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.account_balance_wallet,
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        // Total Spent
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Total Spent',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  CurrencyFormatter.format(totalSpent),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Divider
                        Container(
                          width: 1,
                          height: 36,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        const SizedBox(width: 10),
                        // Remaining
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Remaining',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  CurrencyFormatter.format(
                                      remaining.clamp(0, budget)),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Chart icon
                        const Icon(Icons.show_chart_rounded,
                            color: Colors.white70, size: 28),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // ── Search + Filter ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFD6D6E8),
                          width: 1.2,
                        ),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                        decoration: InputDecoration(
                          hintText: 'Search tasks...',
                          hintStyle: const TextStyle(
                              color: Color(0xFF8E8EA0), fontSize: 13),
                          prefixIcon: const Icon(Icons.search,
                              color: Color(0xFF8E8EA0), size: 18),
                          filled: false,
                          fillColor: Colors.transparent,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 11),
                          suffixIcon: BlocBuilder<TaskBloc, TaskState>(
                            builder: (context, state) {
                              final hasQuery = state is TaskLoaded &&
                                  state.searchQuery.isNotEmpty;
                              return hasQuery
                                  ? IconButton(
                                      icon: const Icon(Icons.clear,
                                          size: 16,
                                          color: Color(0xFF8E8EA0)),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        context
                                            .read<TaskBloc>()
                                            .add(TaskSearchChanged(''));
                                      },
                                    )
                                  : const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _openFilterSheet(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: _categoryFilter != null
                            ? const Color(0xFFE8E0FF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _categoryFilter != null
                              ? primary
                              : const Color(0xFFD6D6E8),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.tune_rounded,
                              size: 16,
                              color: _categoryFilter != null
                                  ? primary
                                  : const Color(0xFF1A1A2E)),
                          const SizedBox(width: 5),
                          Text(
                            _categoryFilter != null
                                ? _categoryFilter!.displayName
                                : 'Filter',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _categoryFilter != null
                                  ? primary
                                  : const Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: _categoryFilter != null
                                  ? primary
                                  : const Color(0xFF1A1A2E)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Filter Bar (All / Pending / Completed) ────────────
            const FilterBar(),

            const SizedBox(height: 4),

            // ── Task list ─────────────────────────────────────────
            Expanded(
              child: BlocConsumer<TaskBloc, TaskState>(
                listener: (context, state) {
                  if (state is TaskError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message)),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is TaskLoading || state is TaskInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is TaskError) {
                    return _EmptyState(
                      icon: Icons.error_outline,
                      title: 'Something went wrong',
                      subtitle: state.message,
                      action: TextButton(
                        onPressed: () =>
                            context.read<TaskBloc>().add(TasksStarted()),
                        child: const Text('Retry'),
                      ),
                    );
                  }
                  if (state is TaskLoaded) {
                    var tasksToDisplay = state.filteredTasks;
                    if (_categoryFilter != null) {
                      tasksToDisplay = tasksToDisplay
                          .where((t) => t.category == _categoryFilter)
                          .toList();
                    }

                    if (tasksToDisplay.isEmpty) {
                      return _EmptyState(
                        icon: _categoryFilter != null
                            ? Icons.filter_alt_off_rounded
                            : state.searchQuery.isNotEmpty
                                ? Icons.search_off_rounded
                                : Icons.task_alt,
                        title: _categoryFilter != null
                            ? 'No ${_categoryFilter!.displayName} tasks'
                            : state.searchQuery.isNotEmpty
                                ? 'No results found'
                                : 'No tasks yet',
                        subtitle: _categoryFilter != null
                            ? 'No tasks match the selected category'
                            : state.searchQuery.isNotEmpty
                                ? 'Try a different search term'
                                : 'Tap + to add your first task',
                        action: _categoryFilter != null
                            ? TextButton(
                                onPressed: () => setState(() => _categoryFilter = null),
                                child: const Text('Clear Filter'),
                              )
                            : null,
                      );
                    }

                    // Separate pending and completed
                    final pending = tasksToDisplay
                        .where((t) => t.status.isPending)
                        .toList();
                    final completed = tasksToDisplay
                        .where((t) => t.status.isCompleted)
                        .toList();

                    return ListView(
                      padding: const EdgeInsets.only(bottom: 100),
                      children: [
                        // Pending section
                        if (pending.isNotEmpty) ...[
                          _SectionHeader(
                            icon: Icons.access_time_rounded,
                            iconColor: const Color(0xFFFF9500),
                            title: 'Pending Tasks',
                            count: pending.length,
                          ),
                          ...pending.map((task) => Dismissible(
                                key: ValueKey(task.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) =>
                                    _onDelete(context, task),
                                confirmDismiss: (_) =>
                                    _confirmDismiss(context),
                                background: Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete_outline,
                                      color: Colors.white, size: 28),
                                ),
                                child: TaskListItem(
                                  task: task,
                                  onTap: () => _openForm(task: task),
                                  onDelete: () =>
                                      _onDelete(context, task),
                                ),
                              )),
                        ],

                        // Completed section
                        if (completed.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _SectionHeader(
                            icon: Icons.check_circle,
                            iconColor: const Color(0xFF34C759),
                            title: 'Completed Tasks',
                            count: completed.length,
                          ),
                          ...completed.map((task) => Dismissible(
                                key: ValueKey(task.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) =>
                                    _onDelete(context, task),
                                confirmDismiss: (_) =>
                                    _confirmDismiss(context),
                                background: Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete_outline,
                                      color: Colors.white, size: 28),
                                ),
                                child: TaskListItem(
                                  task: task,
                                  onTap: () => _openForm(task: task),
                                  onDelete: () =>
                                      _onDelete(context, task),
                                ),
                              )),
                        ],
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Future<bool?> _confirmDismiss(BuildContext context) async {
    HapticFeedback.mediumImpact();
    return true;
  }

  void _onDelete(BuildContext context, Task task) {
    context.read<TaskBloc>().add(TaskDeleted(task.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            context.read<TaskBloc>().add(TaskCreated(
                  title: task.title,
                  description: task.description,
                  category: task.category,
                  dueDate: task.dueDate,
                  expenseAmount: task.expenseAmount,
                ));
          },
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final int count;

  const _SectionHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count Tasks',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6C4CE7),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: cs.outlineVariant),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
