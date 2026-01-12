import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/repositories/todo_repository.dart';
import 'package:ding_dong/core/services/notification_service.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

class MockNotificationService extends Mock implements NotificationService {}

class _FakeTodo extends Fake implements Todo {}

void main() {
  late SaveTodoUseCase useCase;
  late MockTodoRepository mockRepository;
  late MockNotificationService mockNotificationService;

  setUpAll(() {
    registerFallbackValue(_FakeTodo());
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    mockRepository = MockTodoRepository();
    mockNotificationService = MockNotificationService();
    useCase = SaveTodoUseCase(mockRepository, mockNotificationService);
  });

  final todo = Todo(
    id: '1',
    title: 'Test Todo',
    isCompleted: false,
    createdAt: DateTime.now(),
    dueDate: DateTime.now().add(const Duration(hours: 1)),
  );

  test('should save todo to repository and schedule notification', () async {
    // arrange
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

    // act
    await useCase(todo);

    // assert
    verify(() => mockRepository.saveTodo(todo)).called(1);
    verify(
      () => mockNotificationService.scheduleNotification(
        id: todo.id.hashCode,
        title: any(named: 'title'),
        body: todo.title,
        scheduledDate: todo.dueDate!,
        payload: todo.id,
      ),
    ).called(1);
  });

  test('should cancel notification if todo is completed', () async {
    // arrange
    final completedTodo = todo.copyWith(isCompleted: true);
    when(() => mockRepository.saveTodo(any())).thenAnswer((_) async => {});
    when(
      () => mockNotificationService.cancelNotification(any()),
    ).thenAnswer((_) async => {});

    // act
    await useCase(completedTodo);

    // assert
    verify(() => mockRepository.saveTodo(completedTodo)).called(1);
    verify(
      () => mockNotificationService.cancelNotification(todo.id.hashCode),
    ).called(1);
    verifyNever(
      () => mockNotificationService.scheduleNotification(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledDate: any(named: 'scheduledDate'),
      ),
    );
  });
}
