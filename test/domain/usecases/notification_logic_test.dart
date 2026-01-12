import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/repositories/todo_repository.dart';
import 'package:ding_dong/core/services/notification_service.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late SaveTodoUseCase saveTodoUseCase;
  late MockTodoRepository mockRepository;
  late MockNotificationService mockNotificationService;

  setUpAll(() {
    registerFallbackValue(
      Todo(id: 'fake', title: 'fake', createdAt: DateTime.now()),
    );
  });

  setUp(() {
    mockRepository = MockTodoRepository();
    mockNotificationService = MockNotificationService();
    saveTodoUseCase = SaveTodoUseCase(mockRepository, mockNotificationService);
  });

  group('SaveTodoUseCase Notification Logic', () {
    final now = DateTime.now();
    final tTodo = Todo(
      id: '1',
      title: 'Task',
      createdAt: now,
      dueDate: now.add(const Duration(days: 1)),
      isCompleted: false,
    );

    test('should NOT schedule notification if task is completed', () async {
      final completedTodo = tTodo.copyWith(isCompleted: true);

      when(() => mockRepository.saveTodo(any())).thenAnswer((_) async => {});
      when(
        () => mockNotificationService.cancelNotification(any()),
      ).thenAnswer((_) async => {});

      await saveTodoUseCase(completedTodo);

      verify(() => mockRepository.saveTodo(completedTodo)).called(1);
      // Should cancel existing notification
      verify(
        () => mockNotificationService.cancelNotification(
          completedTodo.id.hashCode,
        ),
      ).called(1);
      // Should NOT schedule
      verifyNever(
        () => mockNotificationService.scheduleNotification(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          payload: any(named: 'payload'),
        ),
      );
    });

    test(
      'should schedule notification if task is NOT completed and has date',
      () async {
        when(() => mockRepository.saveTodo(any())).thenAnswer((_) async => {});
        when(
          () => mockNotificationService.scheduleNotification(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: any(named: 'scheduledDate'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => {});

        await saveTodoUseCase(tTodo);

        verify(() => mockRepository.saveTodo(tTodo)).called(1);
        verify(
          () => mockNotificationService.scheduleNotification(
            id: tTodo.id.hashCode,
            title: any(named: 'title'),
            body: tTodo.title,
            scheduledDate: tTodo.dueDate!,
            payload: tTodo.id,
          ),
        ).called(1);
      },
    );
  });
}
