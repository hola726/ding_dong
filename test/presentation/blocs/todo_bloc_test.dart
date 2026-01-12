import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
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
  late MockSaveTodoUseCase mockSaveTodo;
  late MockDeleteTodoUseCase mockDeleteTodo;
  late MockCompleteTodoUseCase mockCompleteTodo;
  late MockNotificationService mockNotificationService;

  setUp(() {
    mockGetTodoStream = MockGetTodoStreamUseCase();
    mockSaveTodo = MockSaveTodoUseCase();
    mockDeleteTodo = MockDeleteTodoUseCase();
    mockCompleteTodo = MockCompleteTodoUseCase();
    mockNotificationService = MockNotificationService();

    todoBloc = TodoBloc(
      getTodoStream: mockGetTodoStream,
      saveTodo: mockSaveTodo,
      deleteTodo: mockDeleteTodo,
      completeTodo: mockCompleteTodo,
      notificationService: mockNotificationService,
    );
  });

  tearDown(() {
    todoBloc.close();
  });

  final tTodo = Todo(
    id: '1',
    title: 'Test',
    isCompleted: false,
    createdAt: DateTime.now(),
  );

  group('TodoBloc Status Transitions', () {
    test('initial state should be TodoInitial', () {
      expect(todoBloc.state, isA<TodoInitial>());
    });

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoading, TodoLoaded] when LoadTodos is added',
      setUp: () {
        when(
          () => mockGetTodoStream(),
        ).thenAnswer((_) => Stream.value([tTodo]));
        when(
          () => mockNotificationService.updateBadgeCount(any()),
        ).thenAnswer((_) async => {});
      },
      build: () => todoBloc,
      act: (bloc) => bloc.add(LoadTodos()),
      expect: () => [
        isA<TodoLoading>(),
        isA<TodoLoaded>().having((s) => s.todos, 'todos', [tTodo]),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'filters todos based on search query',
      setUp: () {
        when(() => mockGetTodoStream()).thenAnswer(
          (_) =>
              Stream.value([tTodo, tTodo.copyWith(id: '2', title: 'Special')]),
        );
        when(
          () => mockNotificationService.updateBadgeCount(any()),
        ).thenAnswer((_) async => {});
      },
      build: () => todoBloc,
      act: (bloc) async {
        bloc.add(LoadTodos());
        await Future.delayed(Duration.zero);
        bloc.add(UpdateFilter(searchQuery: 'Spec'));
      },
      skip: 2, // Skip Initial Load emits
      expect: () => [
        isA<TodoLoaded>().having((s) => s.todos.length, 'length', 1),
      ],
    );
  });
}
