import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/entities/subtask.dart';
import 'package:ding_dong/domain/usecases/complete_todo_usecase.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';

class MockSaveTodoUseCase extends Mock implements SaveTodoUseCase {}

void main() {
  late CompleteTodoUseCase completeTodoUseCase;
  late MockSaveTodoUseCase mockSaveTodoUseCase;

  setUpAll(() {
    registerFallbackValue(
      Todo(id: 'fake', title: 'fake', createdAt: DateTime.now()),
    );
  });

  setUp(() {
    mockSaveTodoUseCase = MockSaveTodoUseCase();
    completeTodoUseCase = CompleteTodoUseCase(mockSaveTodoUseCase);
  });

  group('Recurrence Subtask ID Integrity Test', () {
    test(
      'should regenerate unique IDs for subtasks in the next occurrence',
      () async {
        final subtask1 = Subtask(
          id: 'sub-1',
          title: 'Subtask 1',
          isCompleted: true,
        );
        final todo = Todo(
          id: 'parent-1',
          title: 'Recurring Task',
          createdAt: DateTime.now(),
          isCompleted: false,
          recurrenceRule: 'FREQ=DAILY;COUNT=5',
          subtasks: [subtask1],
        );

        when(() => mockSaveTodoUseCase(any())).thenAnswer((_) async => {});

        await completeTodoUseCase(todo);

        // Verify saveTodo was called twice: 1 for current completion, 1 for next spawn
        final capturedTodos = verify(
          () => mockSaveTodoUseCase(captureAny()),
        ).captured;
        expect(capturedTodos.length, 2);

        final nextTodo = capturedTodos[1] as Todo;

        // Subtasks in nextTodo should have DIFFERENT IDs than subtask1
        expect(nextTodo.subtasks[0].id, isNot(equals(subtask1.id)));
        expect(nextTodo.subtasks[0].isCompleted, isFalse);
      },
    );
  });
}
