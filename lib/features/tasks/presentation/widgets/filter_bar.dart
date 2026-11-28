import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/task_bloc.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  static const _primary = Color(0xFF6C4CE7);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      buildWhen: (prev, curr) {
        if (prev is TaskLoaded && curr is TaskLoaded) {
          return prev.filter != curr.filter ||
              prev.allTasks.length != curr.allTasks.length ||
              prev.filteredTasks.length != curr.filteredTasks.length;
        }
        return false;
      },
      builder: (context, state) {
        final current =
            state is TaskLoaded ? state.filter : TaskStatusFilter.all;
        final allCount =
            state is TaskLoaded ? state.allTasks.length : 0;
        final pendingCount =
            state is TaskLoaded ? state.pendingCount : 0;
        final completedCount =
            state is TaskLoaded ? state.completedCount : 0;

        final counts = {
          TaskStatusFilter.all: allCount,
          TaskStatusFilter.pending: pendingCount,
          TaskStatusFilter.completed: completedCount,
        };

        // Icon per filter tab
        final icons = {
          TaskStatusFilter.all: Icons.grid_view_rounded,
          TaskStatusFilter.pending: Icons.access_time_rounded,
          TaskStatusFilter.completed: Icons.check_circle_outline_rounded,
        };

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: TaskStatusFilter.values.map((f) {
              final selected = f == current;
              final count = counts[f] ?? 0;
              final icon = icons[f]!;

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () =>
                      context.read<TaskBloc>().add(TaskFilterChanged(f)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected ? _primary : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: _primary.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              )
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              )
                            ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 15,
                          color: selected
                              ? Colors.white
                              : const Color(0xFF8E8E93),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${f.label} ($count)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? Colors.white
                                : const Color(0xFF8E8E93),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
