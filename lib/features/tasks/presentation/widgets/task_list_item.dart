import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TaskListItem({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
  });

  // Icon + bg color per category
  static const _categoryIcons = {
    TaskCategory.work: Icons.laptop_mac_outlined,
    TaskCategory.travel: Icons.close, // X icon like in design
    TaskCategory.food: Icons.restaurant_outlined,
    TaskCategory.personal: Icons.person_outline,
  };

  static const _categoryBg = {
    TaskCategory.work: Color(0xFFE8F0FE),
    TaskCategory.travel: Color(0xFFFFEEEE),
    TaskCategory.food: Color(0xFFFFF3E0),
    TaskCategory.personal: Color(0xFFE8F5E9),
  };

  static const _categoryIconColor = {
    TaskCategory.work: Color(0xFF4285F4),
    TaskCategory.travel: Color(0xFFEA4335),
    TaskCategory.food: Color(0xFFFF9500),
    TaskCategory.personal: Color(0xFF34C759),
  };

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status.isCompleted;
    final isOverdue =
        DateFormatter.isOverdue(task.dueDate) && task.status.isPending;
    final isToday = DateFormatter.isToday(task.dueDate);

    // Due label
    final String dueLabel;
    final Color dueBgColor;
    final Color dueTextColor;
    if (isToday && !isCompleted) {
      dueLabel = 'Due Today';
      dueBgColor = const Color(0xFFFFEDED);
      dueTextColor = const Color(0xFFEA4335);
    } else if (isOverdue) {
      dueLabel = 'Overdue';
      dueBgColor = const Color(0xFFFFEDED);
      dueTextColor = const Color(0xFFEA4335);
    } else {
      final diff = task.dueDate.difference(DateTime.now()).inDays + 1;
      if (!isCompleted && diff <= 5 && diff > 0) {
        dueLabel = 'Due in $diff Day${diff == 1 ? '' : 's'}';
        dueBgColor = const Color(0xFFFFF8E1);
        dueTextColor = const Color(0xFFFF9500);
      } else {
        dueLabel = '';
        dueBgColor = Colors.transparent;
        dueTextColor = Colors.transparent;
      }
    }

    final catIcon = _categoryIcons[task.category] ?? Icons.label_outline;
    final catBg = _categoryBg[task.category] ?? const Color(0xFFEEEEEE);
    final catIconColor =
        _categoryIconColor[task.category] ?? const Color(0xFF888888);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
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
        border: Border(
          left: BorderSide(
            color: isCompleted
                ? const Color(0xFF34C759)
                : AppTheme.categoryColor(task.category),
            width: 4,
          ),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Category icon box
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: catBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(catIcon, color: catIconColor, size: 20),
              ),
              const SizedBox(width: 10),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isCompleted
                            ? const Color(0xFFAAAAAA)
                            : const Color(0xFF1A1A2E),
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor: const Color(0xFFAAAAAA),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    // Category • Amount
                    Row(
                      children: [
                        Text(
                          task.category.displayName,
                          style: TextStyle(
                            fontSize: 11,
                            color: isCompleted
                                ? const Color(0xFFBBBBBB)
                                : const Color(0xFF8E8E93),
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: const Color(0xFFBBBBBB),
                          ),
                        ),
                        const Text(
                          ' • ',
                          style: TextStyle(
                              fontSize: 11, color: Color(0xFF8E8E93)),
                        ),
                        Flexible(
                          child: Text(
                            CurrencyFormatter.format(task.expenseAmount),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isCompleted
                                  ? const Color(0xFFBBBBBB)
                                  : const Color(0xFF1A1A2E),
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: const Color(0xFFBBBBBB),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    // Date row + due badge with Wrap to prevent any overflow
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 3,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 11, color: Color(0xFFB0B0C0)),
                            const SizedBox(width: 3),
                            Text(
                              DateFormatter.format(task.dueDate),
                              style: TextStyle(
                                fontSize: 10,
                                color: isCompleted
                                    ? const Color(0xFFCCCCCC)
                                    : const Color(0xFF8E8E93),
                              ),
                            ),
                          ],
                        ),
                        if (dueLabel.isNotEmpty && !isCompleted)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: dueBgColor,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 10, color: dueTextColor),
                                const SizedBox(width: 3),
                                Text(
                                  dueLabel,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: dueTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              // Right side: completed badge OR checkbox + chevron
              if (isCompleted) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Completed',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF34C759),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                GestureDetector(
                  onTap: () => context
                      .read<TaskBloc>()
                      .add(TaskStatusToggled(task)),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF34C759),
                    ),
                    child: const Icon(Icons.check,
                        size: 14, color: Colors.white),
                  ),
                ),
              ] else ...[
                GestureDetector(
                  onTap: () => context
                      .read<TaskBloc>()
                      .add(TaskStatusToggled(task)),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFFCCCCCC), width: 2),
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFFCCCCCC), size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
