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

class MockSaveTodoUseCase extends Mock implements SaveTodoUseCase {}

class MockGetTodoStreamUseCase extends Mock implements GetTodoStreamUseCase {}

class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}

class MockCompleteTodoUseCase extends Mock implements CompleteTodoUseCase {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late TodoBloc todoBloc;
  late MockSaveTodoUseCase mockSaveTodo;

  setUpAll(() {
    registerFallbackValue(
      Todo(id: 'fake', title: 'fake', createdAt: DateTime.now()),
    );
  });

  setUp(() {
    mockSaveTodo = MockSaveTodoUseCase();
    todoBloc = TodoBloc(
      getTodoStream: MockGetTodoStreamUseCase(),
      saveTodo: mockSaveTodo,
      deleteTodo: MockDeleteTodoUseCase(),
      completeTodo: MockCompleteTodoUseCase(),
      notificationService: MockNotificationService(),
    );
  });

  group('TodoBloc Error Handling', () {
    blocTest<TodoBloc, TodoState>(
      'emits [TodoError] when SaveTodoUseCase throws',
      build: () {
        when(
          () => mockSaveTodo(any()),
        ).thenThrow(Exception('Database is full!'));
        return todoBloc;
      },
      act: (bloc) => bloc.add(
        AddTodo(Todo(id: '1', title: 'Fail', createdAt: DateTime.now())),
      ),
      expect: () => [
        isA<TodoError>().having(
          (s) => s.message,
          'message',
          contains('Database is full!'),
        ),
      ],
    );
  });
}
