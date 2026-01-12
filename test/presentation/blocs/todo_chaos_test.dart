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
  });

  group('TodoBloc Chaos Resilience Test', () {
    final existingTodos = [
      Todo(id: '1', title: 'Existing', createdAt: DateTime.now()),
    ];

    blocTest<TodoBloc, TodoState>(
      'should preserve existing data when a SaveTodo failure occurs',
      build: () {
        when(
          () => mockGetStream(),
        ).thenAnswer((_) => Stream.value(existingTodos));
        when(
          () => mockNotify.updateBadgeCount(any()),
        ).thenAnswer((_) async => {});
        return TodoBloc(
          getTodoStream: mockGetStream,
          saveTodo: mockSave,
          deleteTodo: mockDelete,
          completeTodo: mockComplete,
          notificationService: mockNotify,
        )..add(const LoadTodos());
      },
      act: (bloc) async {
        await Future.delayed(const Duration(milliseconds: 50));
        when(() => mockSave(any())).thenThrow(Exception("Disk Full"));
        bloc.add(
          AddTodo(Todo(id: '2', title: 'New', createdAt: DateTime.now())),
        );
      },
      expect: () => [
        isA<TodoLoading>(),
        isA<TodoLoaded>(),
        isA<TodoLoaded>(),
        isA<TodoError>().having((e) => e.todos?.length, 'preserve data', 1),
      ],
    );
  });
}
