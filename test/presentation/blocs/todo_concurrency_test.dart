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

class MockGetStream extends Mock implements GetTodoStreamUseCase {}

class MockSave extends Mock implements SaveTodoUseCase {}

class MockDelete extends Mock implements DeleteTodoUseCase {}

class MockComplete extends Mock implements CompleteTodoUseCase {}

class MockNotify extends Mock implements NotificationService {}

void main() {
  late MockGetStream mockGetStream;
  late MockSave mockSave;
  late MockDelete mockDelete;
  late MockComplete mockComplete;
  late MockNotify mockNotify;

  setUpAll(() {
    registerFallbackValue(Todo(id: '1', title: '1', createdAt: DateTime.now()));
  });

  setUp(() {
    mockGetStream = MockGetStream();
    mockSave = MockSave();
    mockDelete = MockDelete();
    mockComplete = MockComplete();
    mockNotify = MockNotify();

    when(() => mockGetStream()).thenAnswer((_) => Stream.value([]));
    when(() => mockNotify.updateBadgeCount(any())).thenAnswer((_) async => {});
  });

  group('TodoBloc Concurrency & Sequential Test', () {
    blocTest<TodoBloc, TodoState>(
      'should process UpdateTodo sequentially and avoid race conditions',
      build: () => TodoBloc(
        getTodoStream: mockGetStream,
        saveTodo: mockSave,
        deleteTodo: mockDelete,
        completeTodo: mockComplete,
        notificationService: mockNotify,
      ),
      act: (bloc) async {
        final todo = Todo(
          id: '1',
          title: 'Test',
          createdAt: DateTime.now(),
          recurrenceRule: 'FREQ=DAILY',
        );

        when(() => mockComplete(any())).thenAnswer((_) async {
          await Future.delayed(const Duration(milliseconds: 100));
        });

        bloc.add(UpdateTodo(todo.copyWith(isCompleted: true)));
        bloc.add(UpdateTodo(todo.copyWith(isCompleted: true)));
        bloc.add(UpdateTodo(todo.copyWith(isCompleted: true)));
      },
      wait: const Duration(milliseconds: 500),
      verify: (bloc) {
        verify(() => mockComplete(any())).called(3);
      },
    );
  });
}
