import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_bloc.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_event.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_state.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';
import 'package:ding_dong/domain/usecases/complete_todo_usecase.dart';
import 'package:ding_dong/core/services/notification_service.dart';

class MockGetTodoStreamUseCase extends Mock implements GetTodoStreamUseCase {}

class MockSaveTodoUseCase extends Mock implements SaveTodoUseCase {}

class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}

class MockCompleteTodoUseCase extends Mock implements CompleteTodoUseCase {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late MockGetTodoStreamUseCase mockGetTodoStream;
  late MockSaveTodoUseCase mockSaveTodo;
  late MockDeleteTodoUseCase mockDeleteTodo;
  late MockCompleteTodoUseCase mockCompleteTodo;
  late MockNotificationService mockNotificationService;

  setUpAll(() {
    registerFallbackValue(const UpdateFilter());
  });

  setUp(() {
    mockGetTodoStream = MockGetTodoStreamUseCase();
    mockSaveTodo = MockSaveTodoUseCase();
    mockDeleteTodo = MockDeleteTodoUseCase();
    mockCompleteTodo = MockCompleteTodoUseCase();
    mockNotificationService = MockNotificationService();

    when(() => mockGetTodoStream()).thenAnswer((_) => const Stream.empty());
    when(
      () => mockNotificationService.updateBadgeCount(any()),
    ).thenAnswer((_) async => {});
  });

  group('TodoBloc Search Debounce Test', () {
    blocTest<TodoBloc, TodoState>(
      'should debounce search queries and only emit once for rapid inputs',
      build: () => TodoBloc(
        getTodoStream: mockGetTodoStream,
        saveTodo: mockSaveTodo,
        deleteTodo: mockDeleteTodo,
        completeTodo: mockCompleteTodo,
        notificationService: mockNotificationService,
      ),
      act: (bloc) async {
        bloc.add(const UpdateFilter(searchQuery: 'a'));
        bloc.add(const UpdateFilter(searchQuery: 'ab'));
        bloc.add(const UpdateFilter(searchQuery: 'abc'));
        // Wait for debounce period (300ms)
        await Future.delayed(const Duration(milliseconds: 500));
      },
      expect: () => [
        isA<TodoLoaded>().having((s) => s.activeQuery, 'activeQuery', 'abc'),
      ],
    );
  });
}
