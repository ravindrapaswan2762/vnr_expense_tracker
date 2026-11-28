import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:vnr_project/core/network/connectivity_service.dart';
import 'package:vnr_project/features/tasks/domain/entities/task.dart';
import 'package:vnr_project/features/tasks/domain/usecases/task_usecases.dart';
import 'package:vnr_project/features/tasks/presentation/bloc/task_bloc.dart';

// --- Mocks ---
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}
class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}
class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}
class MockSyncPendingTasksUseCase extends Mock
    implements SyncPendingTasksUseCase {}
class MockSeedTasksUseCase extends Mock implements SeedTasksUseCase {}
class MockConnectivityService extends Mock implements ConnectivityService {}

// Fake for registration
class FakeTask extends Fake implements Task {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeTask());
  });

  final stubTask = Task(
    id: '1',
    title: 'Buy groceries',
    category: TaskCategory.food,
    dueDate: DateTime(2025, 1, 15),
    status: TaskStatus.pending,
    expenseAmount: 500,
    isSynced: true,
    createdAt: DateTime(2025, 1, 1),
  );

  late MockGetTasksUseCase mockGet;
  late MockCreateTaskUseCase mockCreate;
  late MockUpdateTaskUseCase mockUpdate;
  late MockDeleteTaskUseCase mockDelete;
  late MockSyncPendingTasksUseCase mockSync;
  late MockSeedTasksUseCase mockSeed;
  late MockConnectivityService mockConnectivity;

  setUp(() {
    mockGet = MockGetTasksUseCase();
    mockCreate = MockCreateTaskUseCase();
    mockUpdate = MockUpdateTaskUseCase();
    mockDelete = MockDeleteTaskUseCase();
    mockSync = MockSyncPendingTasksUseCase();
    mockSeed = MockSeedTasksUseCase();
    mockConnectivity = MockConnectivityService();

    when(() => mockConnectivity.onChanged)
        .thenAnswer((_) => const Stream.empty());
    when(() => mockConnectivity.isConnected).thenAnswer((_) async => true);
    when(() => mockSeed.call()).thenAnswer((_) async {});
  });

  TaskBloc buildBloc() => TaskBloc(
        getTasks: mockGet,
        createTask: mockCreate,
        updateTask: mockUpdate,
        deleteTask: mockDelete,
        syncPending: mockSync,
        seedTasks: mockSeed,
        connectivity: mockConnectivity,
      );

  // --- Test 1: TasksStarted emits TaskLoaded with fetched tasks ---
  group('TasksStarted', () {
    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskLoaded] when tasks are fetched successfully',
      build: () {
        when(() => mockGet.call()).thenAnswer((_) async => [stubTask]);
        return buildBloc();
      },
      act: (bloc) => bloc.add(TasksStarted()),
      expect: () => [
        isA<TaskLoading>(),
        isA<TaskLoaded>().having(
          (s) => s.allTasks,
          'allTasks',
          contains(stubTask),
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskError] when fetching throws',
      build: () {
        when(() => mockSeed.call()).thenAnswer((_) async {});
        when(() => mockGet.call()).thenThrow(Exception('DB error'));
        return buildBloc();
      },
      act: (bloc) => bloc.add(TasksStarted()),
      expect: () => [
        isA<TaskLoading>(),
        isA<TaskError>(),
      ],
    );
  });

  // --- Test 2: Filter state transitions ---
  group('TaskFilterChanged', () {
    blocTest<TaskBloc, TaskState>(
      'filters to pending tasks only',
      build: () {
        final completedTask = stubTask.copyWith(
          id: '2',
          status: TaskStatus.completed,
        );
        when(() => mockGet.call())
            .thenAnswer((_) async => [stubTask, completedTask]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(TasksStarted());
        await Future.delayed(const Duration(milliseconds: 50));
        bloc.add(TaskFilterChanged(TaskStatusFilter.pending));
      },
      skip: 2,
      expect: () => [
        isA<TaskLoaded>().having(
          (s) => s.filteredTasks.every((t) => t.status.isPending),
          'all pending',
          true,
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'filters by search query',
      build: () {
        final other = stubTask.copyWith(id: '3', title: 'Office meeting');
        when(() => mockGet.call())
            .thenAnswer((_) async => [stubTask, other]);
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(TasksStarted());
        await Future.delayed(const Duration(milliseconds: 50));
        bloc.add(TaskSearchChanged('groceries'));
      },
      skip: 2,
      expect: () => [
        isA<TaskLoaded>().having(
          (s) => s.filteredTasks.length,
          'filtered count',
          1,
        ),
      ],
    );
  });

  // --- Test 3: TaskCreated offline marks isSynced false ---
  group('TaskCreated', () {
    blocTest<TaskBloc, TaskState>(
      'marks task as unsynced when offline',
      build: () {
        when(() => mockConnectivity.isConnected).thenAnswer((_) async => false);
        when(() => mockCreate.call(any())).thenAnswer((_) async => stubTask);
        when(() => mockGet.call()).thenAnswer((_) async => [stubTask]);
        return buildBloc();
      },
      seed: () => TaskLoaded(
        allTasks: [],
        filteredTasks: [],
        filter: TaskStatusFilter.all,
        searchQuery: '',
      ),
      act: (bloc) => bloc.add(TaskCreated(
        title: 'Test',
        category: TaskCategory.work,
        dueDate: DateTime(2025, 1, 20),
        expenseAmount: 100,
      )),
      verify: (bloc) {
        final captured = verify(
          () => mockCreate.call(captureAny()),
        ).captured;
        final task = captured.first as Task;
        expect(task.isSynced, isFalse);
      },
    );
  });
}
