import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_bloc.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_event.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_state.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';
import 'package:ding_dong/domain/usecases/complete_todo_usecase.dart';
import 'package:ding_dong/core/services/notification_service.dart';

class MockGetTodoStreamUseCase extends Mock implements GetTodoStreamUseCase {}

class MockSaveTodoUseCase extends Mock implements SaveTodoUseCase {}

class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}

class MockCompleteTodoUseCase extends Mock implements CompleteTodoUseCase {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late TodoBloc todoBloc;
  late MockGetTodoStreamUseCase mockGetTodoStream;
  late MockSaveTodoUseCase mockSaveTodoUseCase;
  late MockDeleteTodoUseCase mockDeleteTodoUseCase;
  late MockCompleteTodoUseCase mockCompleteTodoUseCase;
  late MockNotificationService mockNotificationService;

  final now = DateTime(2023, 10, 10, 10, 0);
  final tTodos = [
    Todo(
      id: '1',
      title: 'Apple',
      memo: 'buy fruit',
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    Todo(
      id: '2',
      title: 'banana',
      memo: 'Yellow',
      createdAt: now,
      dueDate: now.add(const Duration(days: 1)),
    ),
    Todo(id: '3', title: 'CAT', createdAt: now.add(const Duration(days: 1))),
  ];

  setUp(() {
    mockGetTodoStream = MockGetTodoStreamUseCase();
    mockSaveTodoUseCase = MockSaveTodoUseCase();
    mockDeleteTodoUseCase = MockDeleteTodoUseCase();
    mockCompleteTodoUseCase = MockCompleteTodoUseCase();
    mockNotificationService = MockNotificationService();

    when(
      () => mockNotificationService.updateBadgeCount(any()),
    ).thenAnswer((_) async => {});

    todoBloc = TodoBloc(
      getTodoStream: mockGetTodoStream,
      saveTodo: mockSaveTodoUseCase,
      deleteTodo: mockDeleteTodoUseCase,
      completeTodo: mockCompleteTodoUseCase,
      notificationService: mockNotificationService,
    );
  });

  group('TodoBloc Filtering & Sorting', () {
    blocTest<TodoBloc, TodoState>(
      'should filter by title case-insensitively',
      build: () {
        when(() => mockGetTodoStream()).thenAnswer((_) => Stream.value(tTodos));
        return todoBloc;
      },
      act: (bloc) async {
        bloc.add(LoadTodos());
        await Future.delayed(const Duration(milliseconds: 10));
        bloc.add(const UpdateFilter(searchQuery: 'app')); // Matches 'Apple'
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<TodoLoading>(),
        isA<TodoLoaded>()
            .having((s) => s.todos.length, 'length', 3)
            .having((s) => s.activeQuery, 'activeQuery', ''),
        isA<TodoLoaded>()
            .having((s) => s.todos.length, 'filtered length', 1)
            .having((s) => s.todos.first.title, 'title', 'Apple')
            .having((s) => s.activeQuery, 'activeQuery', 'app'),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'should filter by memo case-insensitively',
      build: () {
        when(() => mockGetTodoStream()).thenAnswer((_) => Stream.value(tTodos));
        return todoBloc;
      },
      act: (bloc) async {
        bloc.add(LoadTodos());
        await Future.delayed(const Duration(milliseconds: 10));
        bloc.add(
          const UpdateFilter(searchQuery: 'FRUIT'),
        ); // Matches 'buy fruit'
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<TodoLoading>(),
        isA<TodoLoaded>().having((s) => s.todos.length, 'length', 3),
        isA<TodoLoaded>()
            .having((s) => s.todos.length, 'filtered length', 1)
            .having((s) => s.todos.first.memo, 'memo', 'buy fruit'),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'should sort by dueDateAsc and put nulls at the end',
      build: () {
        when(() => mockGetTodoStream()).thenAnswer((_) => Stream.value(tTodos));
        return todoBloc;
      },
      act: (bloc) async {
        bloc.add(LoadTodos());
        await Future.delayed(const Duration(milliseconds: 10));
        bloc.add(const UpdateFilter(sortOption: SortOption.dueDateAsc));
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<TodoLoading>(),
        isA<TodoLoaded>()
            .having((s) => s.todos.length, 'length', 3)
            .having((s) => s.activeSort, 'activeSort', SortOption.createdDesc),
        isA<TodoLoaded>()
            .having((s) => s.todos.first.id, 'first id', '2') // Due date exists
            .having((s) => s.todos.last.dueDate, 'last dueDate', isNull)
            .having((s) => s.activeSort, 'activeSort', SortOption.dueDateAsc),
      ],
    );
  });
}
