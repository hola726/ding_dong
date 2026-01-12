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

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late TodoBloc todoBloc;
  late MockSaveTodoUseCase mockSaveTodoUseCase;

  setUpAll(() {
    registerFallbackValue(
      Todo(id: 'fake', title: 'fake', createdAt: DateTime.now()),
    );
  });

  setUp(() {
    mockSaveTodoUseCase = MockSaveTodoUseCase();

    todoBloc = TodoBloc(
      getTodoStream: MockGetTodoStreamUseCase(),
      saveTodo: mockSaveTodoUseCase,
      deleteTodo: MockDeleteTodoUseCase(),
      completeTodo: MockCompleteTodoUseCase(),
      notificationService: MockNotificationService(),
    );
  });

  group('TodoBloc Snooze', () {
    test('should update remindAt when SnoozeTodo is added', () async {
      final now = DateTime.now();
      final tTodo = Todo(id: '1', title: 'Snooze me', createdAt: now);
      final duration = const Duration(minutes: 15);

      when(() => mockSaveTodoUseCase(any())).thenAnswer((_) async => {});

      todoBloc.add(SnoozeTodo(tTodo, duration));

      await Future.delayed(const Duration(milliseconds: 50));

      // Verify saveTodo was called with updated remindAt
      final capturedTodo =
          verify(() => mockSaveTodoUseCase(captureAny())).captured.first
              as Todo;

      expect(capturedTodo.remindAt, isNotNull);
      // RemindAt should be roughly now + 15 mins
      final expectedTime = DateTime.now().add(duration);
      expect(
        capturedTodo.remindAt!.difference(expectedTime).inSeconds.abs() < 5,
        true,
      );
    });
  });
}

class MockGetTodoStreamUseCase extends Mock implements GetTodoStreamUseCase {}

class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}

class MockCompleteTodoUseCase extends Mock implements CompleteTodoUseCase {}
