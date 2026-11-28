import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/usecases/task_usecases.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase getTasks;
  final CreateTaskUseCase createTask;
  final UpdateTaskUseCase updateTask;
  final DeleteTaskUseCase deleteTask;
  final SyncPendingTasksUseCase syncPending;
  final SeedTasksUseCase seedTasks;
  final ConnectivityService connectivity;

  StreamSubscription<bool>? _connectSub;

  TaskBloc({
    required this.getTasks,
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
    required this.syncPending,
    required this.seedTasks,
    required this.connectivity,
  })  : super(TaskInitial()) {
    on<TasksStarted>(_onStarted);
    on<TaskCreated>(_onCreated);
    on<TaskUpdated>(_onUpdated);
    on<TaskDeleted>(_onDeleted);
    on<TaskStatusToggled>(_onStatusToggled);
    on<TaskSearchChanged>(_onSearchChanged);
    on<TaskFilterChanged>(_onFilterChanged);
    on<TaskSyncTriggered>(_onSyncTriggered);

    _connectSub = connectivity.onChanged.listen((isOnline) {
      if (isOnline) add(TaskSyncTriggered());
    });
  }

  Future<void> _onStarted(TasksStarted event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      await seedTasks();
      final tasks = await getTasks();
      emit(_buildLoaded(tasks, TaskStatusFilter.all, ''));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCreated(TaskCreated event, Emitter<TaskState> emit) async {
    final isOnline = await connectivity.isConnected;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newTask = Task(
      id: id,
      title: event.title,
      description: event.description,
      category: event.category,
      dueDate: event.dueDate,
      status: TaskStatus.pending,
      expenseAmount: event.expenseAmount,
      isSynced: isOnline,
      createdAt: DateTime.now(),
    );
    await createTask(newTask);
    await _refresh(emit);
  }

  Future<void> _onUpdated(TaskUpdated event, Emitter<TaskState> emit) async {
    final isOnline = await connectivity.isConnected;
    final updated = event.task.copyWith(isSynced: isOnline);
    await updateTask(updated);
    await _refresh(emit);
  }

  Future<void> _onDeleted(TaskDeleted event, Emitter<TaskState> emit) async {
    await deleteTask(event.id);
    await _refresh(emit);
  }

  Future<void> _onStatusToggled(
    TaskStatusToggled event,
    Emitter<TaskState> emit,
  ) async {
    final isOnline = await connectivity.isConnected;
    final toggled = event.task.copyWith(
      status: event.task.status.isPending
          ? TaskStatus.completed
          : TaskStatus.pending,
      isSynced: isOnline,
    );
    await updateTask(toggled);
    await _refresh(emit);
  }

  void _onSearchChanged(TaskSearchChanged event, Emitter<TaskState> emit) {
    if (state is TaskLoaded) {
      final current = state as TaskLoaded;
      emit(_buildLoaded(current.allTasks, current.filter, event.query));
    }
  }

  void _onFilterChanged(TaskFilterChanged event, Emitter<TaskState> emit) {
    if (state is TaskLoaded) {
      final current = state as TaskLoaded;
      emit(_buildLoaded(current.allTasks, event.filter, current.searchQuery));
    }
  }

  Future<void> _onSyncTriggered(
    TaskSyncTriggered event,
    Emitter<TaskState> emit,
  ) async {
    if (state is! TaskLoaded) return;
    final current = state as TaskLoaded;
    if (current.unsyncedCount == 0) return;

    emit(current.copyWith(isSyncing: true));
    try {
      await syncPending();
    } finally {
      await _refresh(emit);
    }
  }

  Future<void> _refresh(Emitter<TaskState> emit) async {
    try {
      final tasks = await getTasks();
      final current = state is TaskLoaded ? state as TaskLoaded : null;
      emit(_buildLoaded(
        tasks,
        current?.filter ?? TaskStatusFilter.all,
        current?.searchQuery ?? '',
      ));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  TaskLoaded _buildLoaded(
    List<Task> all,
    TaskStatusFilter filter,
    String query,
  ) {
    var filtered = all;

    if (filter == TaskStatusFilter.pending) {
      filtered = filtered.where((t) => t.status.isPending).toList();
    } else if (filter == TaskStatusFilter.completed) {
      filtered = filtered.where((t) => t.status.isCompleted).toList();
    }

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      filtered = filtered
          .where((t) => t.title.toLowerCase().contains(q))
          .toList();
    }

    return TaskLoaded(
      allTasks: all,
      filteredTasks: filtered,
      filter: filter,
      searchQuery: query,
    );
  }

  @override
  Future<void> close() {
    _connectSub?.cancel();
    return super.close();
  }
}
