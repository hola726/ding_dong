import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/entities/subtask.dart';
import 'package:ding_dong/domain/usecases/complete_todo_usecase.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';

class MockSaveTodoUseCase extends Mock implements SaveTodoUseCase {}

void main() {
  late CompleteTodoUseCase useCase;
  late MockSaveTodoUseCase mockSaveTodoUseCase;

  setUpAll(() {
    registerFallbackValue(
      Todo(
        id: 'fake',
        title: 'fake',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    );
  });

  setUp(() {
    mockSaveTodoUseCase = MockSaveTodoUseCase();
    useCase = CompleteTodoUseCase(mockSaveTodoUseCase);
  });

  final now = DateTime(2023, 10, 10, 10, 0);

  group('CompleteTodoUseCase Test', () {
    test(
      'should mark current todo as completed and NOT create next if NOT recurring',
      () async {
        final tTodo = Todo(
          id: '1',
          title: 'Task',
          isCompleted: false,
          createdAt: now,
        );

        when(() => mockSaveTodoUseCase(any())).thenAnswer((_) async => {});

        await useCase(tTodo);

        // Verify only one call to save (the completed one)
        verify(
          () => mockSaveTodoUseCase(
            any(
              that: isA<Todo>().having(
                (t) => t.isCompleted,
                'isCompleted',
                true,
              ),
            ),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockSaveTodoUseCase);
      },
    );

    test(
      'should mark current as completed AND create next recurring todo with reset subtasks',
      () async {
        final tTodo = Todo(
          id: '1',
          title: 'Recurring Task',
          isCompleted: false,
          createdAt: now,
          dueDate: now,
          recurrenceRule: 'FREQ=DAILY',
          subtasks: [Subtask(id: 's1', title: 'Sub', isCompleted: true)],
        );

        when(() => mockSaveTodoUseCase(any())).thenAnswer((_) async => {});

        await useCase(tTodo);

        // 1. Verify current todo was saved as completed
        verify(
          () => mockSaveTodoUseCase(
            any(
              that: isA<Todo>()
                  .having((t) => t.id, 'id', '1')
                  .having((t) => t.isCompleted, 'isCompleted', true),
            ),
          ),
        ).called(1);

        // 2. Verify NEW todo was created for the next day
        // nextDate for FREQ=DAILY from 2023-10-10 is 2023-10-11
        final nextCall =
            verify(
                  () => mockSaveTodoUseCase(
                    captureAny(
                      that: isA<Todo>().having((t) => t.id, 'id', isNot('1')),
                    ),
                  ),
                ).captured.first
                as Todo;

        expect(nextCall.isCompleted, isFalse);
        expect(nextCall.dueDate, now.add(const Duration(days: 1)));
        expect(nextCall.subtasks.first.isCompleted, isFalse); // Reset check
        expect(nextCall.recurrenceRule, 'FREQ=DAILY');
      },
    );
  });
}
