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

  group('Notification ID Collision Test', () {
    test(
      'distinct UUIDs with same hashCode should handle overwriting gracefully',
      () async {
        final futureDate = DateTime.now().add(const Duration(days: 1));
        final todo1 = Todo(
          id: 'id-1',
          title: 'Task 1',
          createdAt: DateTime.now(),
          dueDate: futureDate,
        );
        final todo2 = Todo(
          id: 'id-2',
          title: 'Task 2',
          createdAt: DateTime.now(),
          dueDate: futureDate,
        );

        when(() => mockRepository.saveTodo(any())).thenAnswer((_) async => {});
        when(
          () => mockNotificationService.cancelNotification(any()),
        ).thenAnswer((_) async => {});
        when(
          () => mockNotificationService.scheduleNotification(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: any(named: 'scheduledDate'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => {});

        await saveTodoUseCase(todo1);
        await saveTodoUseCase(todo2);

        verify(
          () => mockNotificationService.scheduleNotification(
            id: todo1.id.hashCode,
            title: any(named: 'title'),
            body: todo1.title,
            scheduledDate: futureDate,
            payload: todo1.id,
          ),
        ).called(1);

        verify(
          () => mockNotificationService.scheduleNotification(
            id: todo2.id.hashCode,
            title: any(named: 'title'),
            body: todo2.title,
            scheduledDate: futureDate,
            payload: todo2.id,
          ),
        ).called(1);
      },
    );
  });
}
