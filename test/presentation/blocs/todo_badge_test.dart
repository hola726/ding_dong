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
  late MockNotificationService mockNotificationService;
  late MockGetTodoStreamUseCase mockGetTodoStream;

  setUp(() {
    mockGetTodoStream = MockGetTodoStreamUseCase();
    mockNotificationService = MockNotificationService();

    when(
      () => mockNotificationService.updateBadgeCount(any()),
    ).thenAnswer((_) async => {});

    todoBloc = TodoBloc(
      getTodoStream: mockGetTodoStream,
      saveTodo: MockSaveTodoUseCase(),
      deleteTodo: MockDeleteTodoUseCase(),
      completeTodo: MockCompleteTodoUseCase(),
      notificationService: mockNotificationService,
    );
  });

  group('TodoBloc Badge Count', () {
    test('should update badge count with overdue mi-completed todos', () async {
      final now = DateTime.now();
      final tTodos = [
        Todo(
          id: '1',
          title: 'Overdue',
          isCompleted: false,
          dueDate: now.subtract(const Duration(hours: 1)),
          createdAt: now,
        ),
        Todo(
          id: '2',
          title: 'Future',
          isCompleted: false,
          dueDate: now.add(const Duration(hours: 1)),
          createdAt: now,
        ),
        Todo(
          id: '3',
          title: 'Completed Overdue',
          isCompleted: true,
          dueDate: now.subtract(const Duration(hours: 1)),
          createdAt: now,
        ),
        Todo(id: '4', title: 'No Due Date', isCompleted: false, createdAt: now),
      ];

      when(() => mockGetTodoStream()).thenAnswer((_) => Stream.value(tTodos));

      todoBloc.add(LoadTodos());

      // Wait for stream event to be processed
      await Future.delayed(const Duration(milliseconds: 50));

      // Overdue & Not completed is only id: '1' -> count = 1
      verify(() => mockNotificationService.updateBadgeCount(1)).called(1);
    });
  });
}
